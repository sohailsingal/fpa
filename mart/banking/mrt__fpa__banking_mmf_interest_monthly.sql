{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

select      date_trunc("month", date_day) as calendar_month
            ,fund_provider
            ,money_market_fund
            ,avg(balance_eod) as average_balance
            ,sum(gross_interest) as interest_total
            ,sum(net_fees) as net_fees_total
            ,interest_total + net_fees_total as net_interest_total
            ,least(datediff("day", calendar_month, dateadd("month", 1, calendar_month)), current_date() - calendar_month) as days_in_month
            ,interest_total * (365 / days_in_month) / nullif(average_balance, 0) as interest_rate
            ,net_fees_total * (365 / days_in_month) / nullif(average_balance, 0) as net_fee_rate
            ,net_interest_total * (365 / days_in_month) / nullif(average_balance, 0) as net_interest_rate
            --,{{ dbt_utils.generate_surrogate_key(['calendar_month', 'money_market_fund']) }} AS dbt_surrogate_key
from        --{{ ref('mrt__fpa__banking_mmf_interest') }}
            teams_prd.fpa_mart.mrt__fpa__banking_mmf_interest
group by    calendar_month
            ,fund_provider
            ,money_market_fund
