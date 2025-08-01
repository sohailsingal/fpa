{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with raw_data as (
select      _filename_date
            ,value:fund_provider :: text as fund_provider
            ,value:money_market_fund :: text as money_market_fund
            ,value:fund_name :: text as fund_name
FROM        {{ source('fpa_table_seeds', 'money_market_funds')}}
)

,latest_file as (
select      max(_filename_date) as max_filename_date
from        raw_data
)

select      fund_provider
            ,money_market_fund
            ,fund_name
from        raw_data
where       _filename_date = (select max_filename_date from latest_file)
