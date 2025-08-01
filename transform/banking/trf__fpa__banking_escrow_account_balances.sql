
select
            c.date_day
            ,gl.accountname as gl_accountname
            ,gl.description
            ,pba.escrow_partner
            ,pba.account_type
            ,pba.escrow_sub_type
            ,sum(iff(business_process_group = 'PAYIN', case when side='debit' then amount else -amount end, 0)) as payin_amount
            ,sum(iff(business_process_group = 'PAYOUT', case when side='debit' then amount else -amount end, 0)) as payout_amount
            ,sum(iff(business_process_group = 'ESCROW_SWEEPER', case when side='debit' then amount else -amount end, 0)) as net_sweeper_amount
            ,sum(iff(business_process_group not in ('PAYIN', 'PAYOUT', 'ESCROW_SWEEPER'), case when side='debit' then amount else -amount end, 0)) as other_amount
            ,sum(coalesce(case when side='debit' then amount else -amount end, 0)) as net_balance_change
            ,sum(net_balance_change)  over (partition by gl.accountname, gl.description order by date_day asc) AS balance_eod
from        --{{ ref('dim_calendar_dates') }}
            teams_prd.core_mart.dim_calendar_dates
            c
            cross join --{{ ref('stg__curr_cdc__booking__generalledgeraccount') }}
                teams_prd.ledger_platform_staging.stg__curr_cdc__booking__generalledgeraccount
                gl
            join -- {{ ref('stg__fpa__banking_partner_bank_accounts') }}
                teams_prd.fpa_staging.stg__fpa__banking_partner_bank_accounts
                pba
                on gl.accountname = pba.gl_accountname
            left join --{{ ref('mrt__curr__booking__posting') }}
                TEAMS_PRD.LEDGER_PLATFORM_MARTS.MRT__CURR__BOOKING__POSTING
                cb
                on cb.glaccount_id = gl.id
                and c.date_day = cb.postingset_created_ts::date

where       pba.account_type = 'ESCROW' -- Only including escrow accounts
group by    date_day
            ,gl.accountname
            ,gl.description
            ,escrow_partner
            ,account_type
            ,escrow_sub_type

order by    date_day desc
            ,account_type
            ,gl.accountname
            ,description

limit 100
