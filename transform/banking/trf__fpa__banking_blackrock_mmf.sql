{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with first_day_by_fund as (
select      money_market_fund
            ,min(date_day) as first_day
from        --{{ ref('stg__fpa__banking_blackrock_mmf') }}
            teams_prd.fpa_staging.stg__fpa__banking_blackrock_mmf
group by    money_market_fund
)

,grid as (
select      cal.date_day
            ,fd.*
from        --{{ ref('dim_calendar_dates') }}
            teams_prd.core_mart.dim_calendar_dates
            cal
            join first_day_by_fund fd
              on cal.date_day >= fd.first_day
)

,br_daily as (
select      *
            ,daily_accrual * 365 / cash_balance as daily_yield_365
from        --{{ ref('stg__fpa__banking_blackrock_mmf') }}
            teams_prd.fpa_staging.stg__fpa__banking_blackrock_mmf
)

,last_rates as (
select      date_day
            ,money_market_fund
            ,daily_yield_365
from        br_daily
qualify     row_number() over (partition by money_market_fund order by date_day desc) = 1
)

select      g.date_day
            ,g.money_market_fund
            ,br.cash_balance as cash_balance_ext
            ,br.daily_accrual as daily_accrual_ext
            ,coalesce(br.daily_yield_365, lr.daily_yield_365) as net_yield_365
from        grid g
            left join br_daily br
                on g.money_market_fund = br.money_market_fund
                and g.date_day = br.date_day
            join last_rates lr
                on g.money_market_fund = lr.money_market_fund 
