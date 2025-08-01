{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with pbb_updates_manual as (
select      auth_account_id
            ,modified_at::date as update_day
from        {{ ref('stg_curr__interest_plus__customer_funds_allocation_audit') }}
            --teams_prd.interest_plus_staging.stg_curr__interest_plus__customer_funds_allocation_audit
where       modified_at::date >= '2024-12-16'
            and modified_by != 'teleport_admin'
),
-- removing accounts that have been deleted from interest plus
latest_operations as (
select
    auth_account_id,
    operation,
    row_number() over (partition by auth_account_id order by modified_at desc) as rn
from      --  {{ ref('stg_curr__interest_plus__customer_funds_allocation_audit') }}
            teams_prd.interest_plus_staging.stg_curr__interest_plus__customer_funds_allocation_audit
),
deleted_accounts as (
select
    auth_account_id
from        latest_operations
where       rn = 1
and operation = 'DELETE'
),
customer_cal as (
    select
    c.date_day::date as calendar_date,
    a.auth_account_id,
    a.jurisdiction,
    a.processed_ts::date as day_onboarded_cohort
from
    teams_prd.core_mart.dim_calendar_dates c
cross join
    teams_prd.asset_hub.pbl_curr__customer a
where
    a.processed_ts is not null
    limit 10
)

select      dtx.calendar_date as date_day
            ,dtx.auth_account_id
            ,dtx.jurisdiction
            ,ado.cao_account_number
            ,coalesce(tr_balance_eod + jpm_balance_eod + hsbc_balance_eod + citi_balance_eod + solaris_balance_eod + deutschebank_balance_eod, 0) as bank_balance
            ,coalesce(mmf_balance_eod, 0) as mmf_balance
            ,bank_balance + mmf_balance as cash_balance
            ,pbb.escrow_threshold as pbb_cap
            ,pm.update_day as pbb_update_day        -- Counts only manual updates that are part of the current pbb update cycle
            ,pbb_update_day is not null as pbb_has_been_updated
            ,case
                when pbb_has_been_updated   then 1
                when pbb_cap <= 10000       then 1
                when pbb_cap <= 20000       then 0.75
                when pbb_cap < 50000        then 0.5
                else                        1
            end as pbb_cap_update_factor
            ,pbb_cap_update_factor != 1 as user_to_be_updated
            ,ceil(greatest(pbb_cap * pbb_cap_update_factor, 1000) / 1000) * 1000 as pbb_cap_adj
            ,greatest(0, bank_balance - pbb_cap_adj) as mmf_shift_expected
from        customer_cal
            -- {{ ref('mrt_snp__company_metrics__daily_transactions') }}
            TEAMS_PRD.COMPANY_METRICS_MART.MRT_SNP__COMPANY_METRICS__DAILY_TRANSACTIONS 
            dtx
            join --{{ ref('mrt__curr__banking__funnel_iban_adoption') }}
                teams_prd.banking_mart.mrt__curr__banking__funnel_iban_adoption
                ado            -- Only include users with TR IBAN
                on dtx.auth_account_id = ado.auth_account_id
                and ado.cbo_activated_at::date <= dtx.calendar_date
            left join --{{ ref('stg_curr__interest_plus__customer_funds_allocation_audit') }}
                teams_prd.interest_plus_staging.stg_curr__interest_plus__customer_funds_allocation_audit
                pbb
                on dtx.auth_account_id = pbb.auth_account_id
                and dtx.calendar_date >= pbb.modified_at::date
            left join pbb_updates_manual pm
                on dtx.auth_account_id = pm.auth_account_id
                and dtx.calendar_date >= pm.update_day
            left join --{{ ref('mrt__snp__booking__customer_balances') }}
                teams_PRD.LEDGER_PLATFORM_MARTS.MRT__SNP__BOOKING__CUSTOMER_BALANCES
                bal
                on dtx.auth_account_id = bal.auth_account_id
                and dtx.calendar_date = bal.calendar_date
            left join deleted_accounts da
                on dtx.auth_account_id = da.auth_account_id
where       day_onboarded_cohort < '2024-12-01'
            and date_day >= '2024-12-15'
            and da.auth_account_id IS NULL
qualify     row_number() over (partition by dtx.calendar_date, dtx.auth_account_id order by pbb.modified_at desc) = 1
