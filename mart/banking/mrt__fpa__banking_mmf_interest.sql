{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

--  This table brings all data from different mmf providers/sources into a standardized format
--  Once there are multiple MMF providers, their data needs to be aligned here

with all_funds as (
select      money_market_fund
from        teams_prd.fpa_staging.stg__fpa__banking_money_market_funds
)

,balances as (
select      cal.date_day
            ,f.money_market_fund
            ,sum(coalesce(iff(direction = 'BUY', amount, 0), 0)) as buy_amount
            ,sum(coalesce(iff(direction = 'SELL', -amount, 0), 0)) as sell_amount
            ,sum(buy_amount + sell_amount) over (partition by f.money_market_fund order by date_day asc) as balance_eod
from        {{ ref('dim_calendar_dates') }}
            --teams_prd.core_mart.dim_calendar_dates
            cal
            cross join all_funds f
            left join {{ ref('stg_curr__interest_plus__orders') }}
                --teams_prd.interest_plus_staging.stg_curr__interest_plus__order
                mmf_orders
                on cal.date_day = mmf_orders.created_ts::date
                and f.money_market_fund = mmf_orders.money_market_fund
group by    cal.date_day
            ,f.money_market_fund
)

-- Funds from Blackrock Cache Matrix ---------------------------------------------------------------------------------------------------
-- NOTE: 21-May is cut off in the below; this is not included in Blackrock data but there were buys according to internal data!

--/*
,daily_fee_tiers as (
select      cal.date_day
            ,f.*
            ,count(*) over (partition by date_day, money_market_fund order by fee_tier_max asc) as tier_num
            ,coalesce(lag(fee_tier_max) over (partition by date_day, money_market_fund order by fee_tier_max asc), 0) as lower_bound
from        teams_prd.core_mart.dim_calendar_dates cal
            join {{ ref('stg__fpa__banking_mmf_fees') }}
                --teams_prd.fpa_staging.stg__fpa__banking_mmf_fees
                f on cal.date_day >= f.start_date
                and cal.date_day <= ifnull(f.end_date, '2099-12-31')
)

--,bcm_funds as (
select      b.date_day
            ,mmf.fund_provider
            ,b.money_market_fund
            ,b.buy_amount
            ,b.sell_amount
            ,b.balance_eod
            ,(br.net_yield_365 + fees.ter_365)  / 365 * b.balance_eod as gross_interest
            ,-fees.ter_365                      / 365 * b.balance_eod as fund_expenses
            ,fees.rebate_365                    / 365 * b.balance_eod as rebate
            ,-fees.fee_365                      / 365 * b.balance_eod as other_fees
            ,fund_expenses + rebate + other_fees as net_fees
            ,gross_interest + net_fees as net_interest
            ---- Calcs below should be moved to end when other data sources are added
            ,gross_interest * 365 / nullif(b.balance_eod, 0) as gross_interest_rate_365
            ,fund_expenses * 365 / nullif(b.balance_eod, 0) as ter_365
            ,rebate * 365 / nullif(b.balance_eod, 0) as rebate_rate_365
            ,other_fees * 365 / nullif(b.balance_eod, 0) as other_fees_rate_365
            ,net_fees * 365 / nullif(b.balance_eod, 0) as net_fee_rate_365
            ,net_interest * 365 / nullif(b.balance_eod, 0) as net_interest_rate_365
            ,{{ dbt_utils.generate_surrogate_key(['b.date_day', 'b.money_market_fund']) }} AS dbt_surrogate_key
from        balances b
            join {{ ref('stg__fpa__banking_money_market_funds') }}
                --teams_prd.fpa_staging.stg__fpa__banking_money_market_funds 
                mmf on b.money_market_fund = mmf.money_market_fund
            join {{ ref('trf__fpa__banking_blackrock_mmf') }}
                --teams_prd.fpa_transform.trf__fpa__banking_blackrock_mmf
                br
                on b.date_day = br.date_day
                and b.money_market_fund = br.money_market_fund
            join daily_fee_tiers fees
                on b.date_day = fees.date_day
                and b.money_market_fund = fees.money_market_fund
                and b.balance_eod >= fees.lower_bound
                and b.balance_eod <= ifnull(fees.fee_tier_max, 999999999999)
