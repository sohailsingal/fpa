{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with escrow_total as (
select      date_day
            ,sum(total_balance) as total_balance
            ,sum(total_interest) as total_interest
            ,sum(total_haircut) as total_haircut
from        --{{ ref('mrt__fpa__banking_escrow_interest') }}
            teams_prd.fpa_mart.mrt__fpa__banking_escrow_interest
group by    date_day
)

,mmf_total as (
select      date_day
            ,sum(balance_eod) as total_balance
            ,sum(gross_interest) as total_interest
            ,sum(net_fees) as total_net_fees
from        --{{ ref('mrt__fpa__banking_mmf_interest') }}
            teams_prd.fpa_mart.mrt__fpa__banking_mmf_interest
group by    date_day
)

,customer_interest_total as (
select      accrued_at as date
            ,sum(-amount) as customer_interest
from        --{{ ref('mrt__interest__accrual') }}
            teams_prd.interest_marts.mrt__interest__accrual
where       active = true
group by    date
)

select      cal.date_day
            -- Escrow
            ,coalesce(et.total_balance, 0) as cash_escrow
            ,coalesce(et.total_interest, 0) as interest_escrow
            ,coalesce(et.total_haircut, 0) as fees_escrow
            -- Money Market Funds
            ,coalesce(mmf.total_balance, 0) as cash_mmf
            ,coalesce(mmf.total_interest, 0) as interest_mmf
            ,coalesce(mmf.total_net_fees, 0) as fees_mmf
            -- Total (absolute amounts)
            ,cash_escrow + cash_mmf as total_cash_balance
            ,interest_escrow + interest_mmf as total_gross_interest
            ,fees_escrow + fees_mmf as total_fees
            ,total_gross_interest + total_fees as total_net_interest
            ,coalesce(cit.customer_interest, 0) as customer_interest
            ,total_net_interest + customer_interest as net_interest_margin
            -- Total (annualized interest rate)
            ,total_gross_interest * 360 / nullif(total_cash_balance, 0) as total_gross_interest_rate
            ,total_fees * 360 / nullif(total_cash_balance, 0) as total_fees_rate
            ,total_net_interest * 360 / nullif(total_cash_balance, 0) as total_net_interest_rate
            ,customer_interest * 360 / nullif(total_cash_balance, 0) as total_customer_interest_rate
            ,net_interest_margin * 360 / nullif(total_cash_balance, 0) as total_net_interest_margin_rate
            --,{{ dbt_utils.generate_surrogate_key(['cal.date_day']) }} AS dbt_surrogate_key
from        --{{ ref('dim_calendar_dates') }}
            teams_prd.core_mart.dim_calendar_dates
            cal
            left join escrow_total et
                on cal.date_day = et.date_day
            left join mmf_total mmf
                on cal.date_day = mmf.date_day
            left join customer_interest_total cit
                on cal.date_day = cit.date
