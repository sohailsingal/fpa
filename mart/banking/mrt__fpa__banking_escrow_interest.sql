{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with escrow_tier_collapsed as (
select      date_day
            ,escrow_partner
            ,max(upper_bound) as interest_cap
            ,sum(tier_balance) as interest_earning_balance
            ,sum(interest) as total_interest
            ,sum(haircut) as total_haircut
            ,sum(net_interest) as total_net_interest
            ,total_interest * 360 / nullif(interest_earning_balance, 0) as interest_rate_on_interest_earning_balance
            ,total_haircut * 360 / nullif(interest_earning_balance, 0) as haircut_rate_on_interest_earning_balance
            ,total_net_interest * 360 / nullif(interest_earning_balance, 0) as net_interest_rate_on_interest_earning_balance
from        {{ ref('trf__fpa__banking_escrow_interest_tiers') }}
group by    date_day
            ,escrow_partner
--order by date_day desc, escrow_partner asc
)

select      etc.date_day
            ,etc.escrow_partner
            ,eb.balance_eod as total_balance
            ,etc.interest_cap
            ,etc.interest_earning_balance
            ,etc.total_interest
            ,etc.total_haircut
            ,etc.total_net_interest
            ,etc.interest_rate_on_interest_earning_balance
            ,etc.haircut_rate_on_interest_earning_balance
            ,etc.net_interest_rate_on_interest_earning_balance
            ,greatest(total_balance - etc.interest_cap, 0) as balance_above_cap
            ,etc.total_interest * 360 / nullif(total_balance, 0) as interest_rate_on_total_balance
            ,etc.total_haircut * 360 / nullif(total_balance, 0) as haircut_rate_on_total_balance
            ,etc.total_net_interest * 360 / nullif(total_balance, 0) as net_interest_rate_on_total_balance
            ,{{ dbt_utils.generate_surrogate_key(['etc.date_day', 'etc.escrow_partner']) }} AS dbt_surrogate_key
from        escrow_tier_collapsed etc
join        {{ ref('trf__fpa__banking_escrow_balances') }} eb
                on etc.date_day = eb.date_day
                and etc.escrow_partner = eb.escrow_partner
