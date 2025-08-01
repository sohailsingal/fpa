{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

select      d.date_day
            ,eit.escrow_partner
            ,count(*) over (partition by d.date_day, eit.escrow_partner order by eit.interest_tier_max asc) as tier_num
            ,coalesce(lag(interest_tier_max) over (partition by d.date_day, eit.escrow_partner order by eit.interest_tier_max asc), 0) as lower_bound
            ,eit.interest_tier_max as upper_bound
            ,upper_bound - lower_bound as tier_size
            ,greatest(0,least(tier_size, eb.balance_eod - lower_bound)) as tier_balance
            ,eit.interest_rate_name as interest_rate_name
            ,ird.interest_rate
            ,ird.interest_rate / 360 * tier_balance as interest
            ,eit.interest_discount as haircut_rate
            ,-haircut_rate / 360 * tier_balance as haircut
            ,interest + haircut as net_interest
            ,net_interest * 360 / nullif(tier_balance,0) as net_interest_rate
from        {{ ref('dim_calendar_dates') }}
            --teams_prd.core_mart.dim_calendar_dates
            d
            join {{ ref('stg__fpa__banking_escrow_interest_tiers') }}
                --teams_prd.fpa_staging.stg__fpa__banking_escrow_interest_tiers
                eit
                on d.date_day between eit.start_date and coalesce(eit.end_date, '2099-12-31')
            join {{ ref('trf__fpa__banking_escrow_balances') }}
                --teams_prd.fpa_transform.trf__fpa__banking_escrow_balances
                eb
                on eit.escrow_partner = eb.escrow_partner
                and d.date_day = eb.date_day
            join {{ ref('mrt__fpa__banking_interest_rates') }}
                --teams_prd.fpa_mart.mrt__fpa__banking_interest_rates
                ird
                on d.date_day = ird.date_day
                and eit.interest_rate_name = ird.interest_rate_name
