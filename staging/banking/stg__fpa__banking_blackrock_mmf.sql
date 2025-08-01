{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with raw_data as (
select      _filename_date
            ,value:date_day :: date as date_day
            ,value:security_id :: text as money_market_fund
            ,value:settled_cash_balance :: float as cash_balance
            ,value:daily_accrual :: float as daily_accrual
FROM        {{ source('fpa_table_seeds', 'blackrock_mmf')}}
)

,latest_file as (
select      max(_filename_date) as max_filename_date
from        raw_data
)

select      date_day
            ,money_market_fund
            ,cash_balance
            ,daily_accrual
from        raw_data
where       _filename_date = (select max_filename_date from latest_file)
