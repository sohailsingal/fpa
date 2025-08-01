{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with raw_data as (
select      _filename_date
            ,value:money_market_fund :: text as money_market_fund
            ,value:start_date :: date as start_date
            ,nullif(value:end_date::string, '') :: date as end_date             -- Cell will be empty for fee tiers that have no end date
            ,nullif(value:fee_tier_max::string, '') :: float as fee_tier_max    -- Cell will be empty for fee tiers that have no cap
            ,value:ter_365 :: float as ter_365
            ,value:rebate_365 :: float as rebate_365
            ,value:fee_365 :: float as fee_365
FROM        {{ source('fpa_table_seeds', 'mmf_fees')}}
)

,latest_file as (
select      max(_filename_date) as max_filename_date
from        raw_data
)

select      money_market_fund
            ,start_date
            ,end_date
            ,fee_tier_max
            ,ter_365
            ,rebate_365
            ,fee_365
from        raw_data
where       _filename_date = (select max_filename_date from latest_file)
