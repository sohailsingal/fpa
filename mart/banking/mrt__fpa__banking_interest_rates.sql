
{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with ecbdf_daily as (
select
            date_day
            ,'ECBDF' as interest_rate_name
            ,ecb.rate_360 as interest_rate
from        --{{ ref('dim_calendar_dates') }}
            teams_prd.core_mart.dim_calendar_dates
            join --{{ ref('ecbdf') }}
                teams_prd.finance_seed.ecbdf
                ecb
                on date_day >= ecb.start_date
                and (date_day <= ecb.end_date or ecb.end_date is null)
)

select      *
            ,{{ dbt_utils.generate_surrogate_key(['date_day', 'interest_rate_name']) }} AS dbt_surrogate_key
from        ecbdf_daily -- Using this structure so additional interest rates can be added (via union) later on
