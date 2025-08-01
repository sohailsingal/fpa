{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with outgoing_transfers as (
select      sepa_created_at
            ,auth_account_id
            ,'OUTGOING' as direction
            ,outgoing_transfer_type as outgoing_type
            ,tp_method
            ,sepa_instant_transfer_id
            ,tp_state
            ,-amount as amount
            ,is_reference_account -- not working properly yet (as of 10-Dec-24)
            ,booking_created_at
from        {{ ref('mrt__curr__banking__funnel_consumer_outgoing_transfers') }}
            --teams_prd.banking_mart.mrt__curr__banking__funnel_consumer_outgoing_transfers
)

,incoming_transfers as (
select      sepa_created_at
            ,auth_account_id
            ,case
                when tp_method = 'SEPA_DIRECT_DEBIT_TRANSFER' then 'OUTGOING'
                else 'INCOMING'
            end as direction
            ,case
                when tp_method = 'SEPA_DIRECT_DEBIT_TRANSFER' then 'DIRECT_DEBIT'
            end as outgoing_type
            ,tp_method
            ,sepa_instant_transfer_id
            ,tp_state
            ,tp_amount as amount
            ,is_reference_account -- not working properly yet (as of 10-Dec-24)
            ,booking_created_at
from        {{ ref('mrt__curr__banking__funnel_consumer_incoming_transfers') }}
            --teams_prd.banking_mart.mrt__curr__banking__funnel_consumer_incoming_transfers
)

select * from outgoing_transfers
union all
select * from incoming_transfers
