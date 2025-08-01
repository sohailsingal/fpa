{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

select
            *
from        {{ ref('escrow_interest_tiers') }}
