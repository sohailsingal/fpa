{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

select      date_day
            ,escrow_partner
            ,sum(payin_amount) as payin_amount
            ,sum(payout_amount) as payout_amount
            ,sum(net_sweeper_amount) as net_sweeper_amount
            ,sum(other_amount) as other_amount
            ,sum(net_balance_change) as net_balance_change
            ,sum(balance_eod) as balance_eod
from       TEAMS_PRD.FPA_TRANSFORM.TRF__FPA__BANKING_ESCROW_ACCOUNT_BALANCES 
group by    date_day
            ,escrow_partner
order by    date_day desc, escrow_partner asc

----


