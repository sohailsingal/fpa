{%  docs interest_rate_name %}
Name of the applicable interest rate
{%  enddocs %}

{%  docs interest_rate %}
Numeric value of the applicable annualized interest rate for a given time period. See column name ending for # of days used.
{%  enddocs %}

{%  docs haircut_rate %}
Annualized haircut rate for a given time period. See column name ending for # of days used.
{%  enddocs %}

{%  docs net_interest_rate %}
Annualized net interest rate received. See column name ending for # of days used.
{%  enddocs %}

{%  docs escrow_short_name %}
Unique identifier of escrow partner without spaces
{%  enddocs %}

{%  docs escrow_clean_name %}
Clean name of escrow partner to be used in outputs
{%  enddocs %}

{%  docs fund_provider %}
Name of the MMF issuer
{%  enddocs %}

{%  docs money_market_fund %}
Security ID of the relevant money market fund
{%  enddocs %}

{%  docs escrow_interest_cap %}
Maximum cash balance TR is allowed to hold in the interst bearing accounts at a given escrow partner. Escrow partners will not pay out interest to TR (or apply haircuts) for any excess balances (i.e., balances above the interest cap)
{%  enddocs %}

{%  docs escrow_account_type %}
Type of account at escrow partner (INTEREST = interest bearing account that counts towards interest cap, BUFFER = special account used for inpayment purposes and is not interest bearing/does not count towards interest cap)
{%  enddocs %}

{%  docs escrow_sub_type %}
Sub-type of interest bearing accounts at escrow partners (CORE = Main account, TRANSIT = Account for funds in transit, MISPOSTING = Account for faulty postings). Will be NULL for escrow partner accounts that are not ACCOUNT_TYPE = INTEREST (e.g., BUFFER accounts)
{%  enddocs %}

{%  docs incoming_amount %}
Absolute amount of incoming cash flows in EUR during the given period
{%  enddocs %}

{%  docs outgoing_amount %}
Absolute amount of outgoing cash flows in EUR during the given period
{%  enddocs %}

{%  docs payin_amount_escrow %}
Total amount of paid in cash coming into the given escrow partner/escrow partner account during the given period
{%  enddocs %}

{%  docs payout_amount_escrow %}
Total amount of paid out cash leaving the given escrow partner/escrow partner account during the given period
{%  enddocs %}

{%  docs net_sweeper_amount %}
Net amount of cash swept to/from a given escrow partner/escrow partner account during the given period
{%  enddocs %}

{%  docs other_amount_escrow %}
Net amount of all other cash flows affecting the given escrow partner/escrow partner account during the given time period
{%  enddocs %}

{%  docs balance_change %}
Net inflows/outflows in EUR during the given period (i.e., incoming amount less outgoing amount)
{%  enddocs %}

{%  docs cash_balance_eod %}
EOD cash balance on the day in question
{%  enddocs %}

{%  docs average_total_cash_balance %}
Average total EOD cash balance during the given period
{%  enddocs %}

{%  docs interest_earning_balance %}
Cash balance that is within relevant interest cap and thus earns interest (less any applicable escrow partner haircuts)
{%  enddocs %}

{%  docs balance_above_cap %}
Cash balance in excess of the relevant interest cap. TR does not receive interest on these balances.
{%  enddocs %}

{%  docs total_gross_interest %}
Absolute amount of interest received in the given period in EUR. Gross amount, i.e., before applicable escrow partner haircuts or MMF fees/rebates
{%  enddocs %}

{%  docs total_haircut %}
Absolute amount of interest haircut paid in the given period in EUR
{%  enddocs %}

{%  docs mmf_fund_expenses %}
TER paid to MMF fund providers
{%  enddocs %}

{%  docs mmf_rebates %}
Rebate received by TR from fund providers
{%  enddocs %}

{%  docs mmf_other_fees %}
Other direct fees paid to MMF fund providers
{%  enddocs %}

{%  docs net_mmf_fees %}
Absolute amount of net MMF fees less rebates paid in the given period in EUR
{%  enddocs %}

{%  docs net_interest %}
Absolute amount of net interest (i.e., gross interest less applicable escrow partner haircts and/or MMF fees and rebates) received in the given period in EUR
{%  enddocs %}

{%  docs interest_rate_on_interest_earning_balance %}
Annual interest rate TR receives on interest earning cash balances (i.e., balances within interest cap)
{%  enddocs %}

{%  docs interest_rate_on_total_balance %}
Annual interest rate TR receives on total cash balance. Will be lowered by any excess escrow cash balances (i.e., balances above interest cap)
{%  enddocs %}

{%  docs haircut_rate_on_interest_earning_balance %}
Annualized haircut rate TR pays on interest earning cash balances (i.e., balances within interest cap)
{%  enddocs %}

{%  docs haircut_rate_on_total_balance %}
Annual haircut rate TR pays on total cash balances. Will be lowered by any excess escrow cash balances (i.e., balances above interest cap)
{%  enddocs %}

{%  docs net_interest_rate_on_interest_earning_balance %}
Annual net interest rate (interest less applicable escrow partner haircuts) TR receives on interest earning cash balances (i.e., balances within interest cap)
{%  enddocs %}

{%  docs net_interest_rate_on_total_balance %}
Annual net interest rate (interest less applicable escrow partner haircuts) TR receives on total cash balances. Differences to net interest rate earned on interest earning balance is due to excess cash balances
{%  enddocs %}

{%  docs length_of_month_in_days %}
Number of days in the month in question. For the current month, this will be the number of days in this month so far (as of yesterday).
{%  enddocs %}

{%  docs escrow_tier_num %}
Number of the relevant escrow tier for the given escrow partner on the day in question. Each escrow partner will have at least 1 tier on any given day. The upper bound of a given tier is the lower bound of the next higher tier (e.g., the upper bound of tier 1 is the lower bound of tier 2). The upper bound of the highest tier for the given escrow partner on the day in question is the escrow partner's interest cap
{%  enddocs %}

{%  docs escrow_tier_lower_bound %}
Lower bound of the tier in question. Will be 0 for Tier 1.
{%  enddocs %}

{%  docs escrow_tier_upper_bound %}
Upper bound of the tier in question. The upper bound of the highest tier for the given escrow partner on the day in question is the escrow partner's interest cap
{%  enddocs %}

{%  docs escrow_tier_size %}
Differnce between the tier's upper and lower bounds
{%  enddocs %}

{%  docs escrow_tier_balance %}
Actual cash balance applicable to the given tier (i.e., balance used to calculate the tier's interest and haircut amounts). Is the lower of (1) the escrow partner's total cash balance less the tier's lower bound and (2) the tier size
{%  enddocs %}

{%  docs total_cash_escrow %}
Total EOD cash held in all interest bearing escrow accounts
{%  enddocs %}

{%  docs total_interest_escrow %}
Total gross interest received in escrow accounts for the given time period
{%  enddocs %}

{%  docs total_fees_escrow %}
Total escrow haircuts paid in the given time period
{%  enddocs %}

{%  docs total_cash_mmf %}
Total EOD cash held in all MMFs
{%  enddocs %}

{%  docs total_interest_mmf %}
Total gross interest received in MMFs for the given time period
{%  enddocs %}

{%  docs total_fees_mmf %}
Total net MMF fees paid in the given time period
{%  enddocs %}

{%  docs total_cash %}
Total cash held in interest bearing escrow accounts and money market funds
{%  enddocs %}

{%  docs total_fees %}
Total net fees paid to escrow partners and money market funds
{%  enddocs %}

{%  docs total_net_interest %}
Total net interest received from escrow partners (gross interest less haircuts) and money market funds (gross interest less various fees, reflecing rebates)
{%  enddocs %}

{%  docs total_customer_interest %}
Total interest paid out by TR to customers
{%  enddocs %}

{%  docs net_interest_margin %}
TR net interest earnings, i.e. total net interest less customer interest paid out
{%  enddocs %}

{%  docs total_gross_interest_rate %}
Annualized gross interest rate received. See column name ending for # of days used.
{%  enddocs %}

{%  docs mmf_ter %}
Annualized fund expense rate paid. See column name ending for # of days used.
{%  enddocs %}

{%  docs mmf_rebate_rate %}
Annualized rate of MMF rebates received. See column name ending for # of days used.
{%  enddocs %}

{%  docs mmf_other_fees_rate %}
Annualized rate of other MMF fees paid. See column name ending for # of days used.
{%  enddocs %}

{%  docs total_fees_rate %}
Annualized total net fees rate. See column name ending for # of days used.
{%  enddocs %}

{%  docs total_net_interest_rate %}
Annualized total net interest rate received. See column name ending for # of days used.
{%  enddocs %}

{%  docs total_customer_interest_rate %}
Annualized total customer interest rate. See column name ending for # of days used.
{%  enddocs %}

{%  docs total_net_interest_margin_rate %}
Annualized total net interest margin rate. See column name ending for # of days used.
{%  enddocs %}

{%  docs mmf_buy_amount %}
Total buy amount for the given money market fund or fund provider in the given time period
{%  enddocs %}

{%  docs mmf_sell_amount %}
Total sell amount for the given money market fund or fund provider in the given time period
{%  enddocs %}

{%  docs mmf_cash_balance_ext %}
EOD cash balance as reported by the MMF provider
{%  enddocs %}

{%  docs mmf_blackrock_daily_accrual_ext %}
Daily net interest accrual as reported by Blackrock. Net interest here is gross interest less TER. This rate does NOT yet include the impact of rebates or other fees
{%  enddocs %}

{%  docs mmf_blackrock_net_yield %}
Net yield earned in the given time period. Net yield here refers to the net interest accrual, i.e. gross interest less TER and does NOT include the impact of rebates or other fees
{%  enddocs %}

{%  docs interest_active %}
Indicates whether the user/group in question has interest activated in the period in question.
{%  enddocs %}

{%  docs total_user_cash %}
Total cash of the user/group in question
{%  enddocs %}

{%  docs user_interest_rate %}
Headline TR interest rate earned by the user on his eligible cash balance. Will be a blended rate when the user earns different rates (e.g., in case of promotions)
{%  enddocs %}

{%  docs pre_accrual_cash_balance %}
Interest earning cash balance before that day's interest accrual has been added
{%  enddocs %}

{%  docs accrual_amount %}
Interest accrued in the given time period
{%  enddocs %}

{%  docs week_num_relative %}
Number of weeks between the cohort week and the week in question. Will be 0 when cohort week and week in question are the same
{%  enddocs %}

{%  docs gl_accountname %}
Name of the account in the general ledger
{%  enddocs %}

{%  docs gl_description %}
Short description of the account
{%  enddocs %}

{%  docs mmf_fee_tier_max %}
Upper cash balance limit of the fee tier. Will be NULL for a MMF's highest tier
{%  enddocs %}
