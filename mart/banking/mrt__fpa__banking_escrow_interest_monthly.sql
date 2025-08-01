{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

select
            date_trunc("month", date_day) as calendar_month
            ,escrow_partner
            ,avg(total_balance) as average_cash_balance
            ,sum(total_interest) as interest_received
            ,sum(total_haircut) as haircut_paid
            ,interest_received + haircut_paid as net_interest_received
            ,least(datediff("day", calendar_month, dateadd("month", 1, calendar_month)), current_date() - calendar_month) as days_in_month
            ,interest_received * (360 / days_in_month) / nullif(average_cash_balance, 0) as interest_rate_received
            ,haircut_paid * (360 / days_in_month) / nullif(average_cash_balance, 0) as haircut_rate_paid
            ,net_interest_received * (360 / days_in_month) / nullif(average_cash_balance, 0) as net_interest_rate_received
            --,{{ dbt_utils.generate_surrogate_key(['calendar_month', 'escrow_partner']) }} AS dbt_surrogate_key
from        teams_prd.fpa_mart.mrt__fpa__banking_escrow_interest
            --{{ ref('mrt__fpa__banking_escrow_interest') }}
group by    calendar_month
            ,escrow_partner
order by    calendar_month desc
