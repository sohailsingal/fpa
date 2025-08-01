{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

select          acc.accrued_at as date_day
                ,cus.jurisdiction
                ,date_trunc("month", cus.processed_ts)::date as cohort_month
                ,case
                    when acc.annual_interest_rate = 2 then '2'
                    when acc.annual_interest_rate = 2.50 then '2.50'
                    when acc.annual_interest_rate = 2.75 then '2.75'
                    when acc.annual_interest_rate = 3 then '3'
                    when acc.annual_interest_rate = 3.25 then '3.25'
                    when acc.annual_interest_rate = 3.50 then '3.50'
                    when acc.annual_interest_rate = 3.75 then '3.75'
                    when acc.annual_interest_rate = 4 then '4'
                    else 'OTHER'
                end as interest_rate_name
                ,sum(acc.pre_accrual_balance) as pre_accrual_balance
                ,sum(acc.amount) as accrual_amount
from            --{{ ref('mrt__interest__accrual') }}
                teams_prd.interest_marts.mrt__interest__accrual
                acc
                join --{{ ref('mrt__interest__account') }}
                    teams_prd.interest_marts.mrt__interest__account
                    account on acc.account_id = account.id
                join --{{ ref('mrt__interest__enrollment') }}
                    teams_prd.interest_marts.mrt__interest__enrollment
                    enr using(subledger_name)
                join --{{ ref('mrt_curr__customer') }}
                    teams_prd.core_mart.mrt_curr__customer
                    cus on enr.auth_account_id = cus.auth_account_id
where           acc.active = true
group by        date_day
                ,interest_rate_name
                ,cus.jurisdiction
                ,cohort_month
