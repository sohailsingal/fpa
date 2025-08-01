{{ config(
    snowflake_warehouse = env_var('WAREHOUSE_L', 'FINANCE__PIPELINES__L')
) }}

with weeks as (
select      date_day as week_start_date
            ,least(last_day(week_start_date, 'week'), current_date()-1) as week_end_date
from        {{ ref('dim_calendar_dates') }}
--from        teams_prd.core_mart.dim_calendar_dates
where       date_day = date_trunc("week", date_day)
            and date_day >= '2024-01-01'
)

,cohorts as (
select      auth_account_id,
            date_trunc('week',processed_ts::date) as cohort_day
from        {{ ref('mrt_curr__customer') }}
--from        teams_prd.core_mart.mrt_curr__customer
where       cohort_day >= '2024-01-01'
)

,cash_assets as (
select      auth_account_id
            ,week_start_date
            ,volume as cash_assets
from        weeks
            join {{ ref('mrt_curr__auc') }} c
            --join teams_prd.core_mart.mrt_curr__auc c
                on weeks.week_end_date = c.calendar_date
                and c.instrument_type = 'CASH'
)

,interest_activity as (
select      enrollment.auth_account_id as auth_account_id,
            w.week_start_date
FROM        {{ ref('mrt__interest__accrual') }} accrual
--from        teams_prd.interest_marts.mrt__interest__accrual accrual
            left join {{ ref('mrt__interest__account') }} account
            --left join teams_prd.interest_marts.mrt__interest__account account
                on accrual.account_id = account.id
            left join {{ ref('mrt__interest__enrollment') }} enrollment
            --LEFT JOIN teams_prd.interest_marts.mrt__interest__enrollment enrollment
                on account.subledger_name = enrollment.subledger_name
            join weeks w
                on w.week_end_date = accrual.accrued_at
where       active = 'true'
group by    all
)

select      w.week_start_date
            ,c.cohort_day as cohort
            ,datediff('day', cohort, w.week_start_date)/7 as week_num_relative
            ,iff(ia.auth_account_id is not null, true, false) as interest_active
            ,count(c.auth_account_id) as cohort_size
            ,sum(cash_assets) as total_cash
            ,{{ dbt_utils.generate_surrogate_key(['w.week_start_date', 'cohort', 'interest_active']) }} AS dbt_surrogate_key
from        weeks w
            join cohorts c
                on w.week_start_date >= c.cohort_day
            left join cash_assets ca
                on c.auth_account_id = ca.auth_account_id
                and w.week_start_date = ca.week_start_date
            left join interest_activity ia
                on c.auth_account_id = ia.auth_account_id
                and w.week_start_date = ia.week_start_date
group by    w.week_start_date
            ,cohort
            ,interest_active
