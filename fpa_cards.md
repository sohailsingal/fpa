{%  docs card_model %}
Model of the card (Metal, Virtual or Plastic)
{%  enddocs %}

{%  docs card_name %}
Name of the card used by Cards team
{%  enddocs %}

{%  docs card_asset_id %}
Card asset ID used in Cards team tables
{%  enddocs %}

{%  docs sb_amount_headline %}
Nominal saveback (SB) amount if there were no restrictions (i.e. equal to 1% of POS Volume)
{%  enddocs %}

{%  docs  sb_amount_activated %}
'SB amount for transactions where SB had been activated'
{%  enddocs %}

{%  docs  sb_amount_eligible_sp %}
'SB amount for transactions where SB had been activated and user had an eligible savingsplan'
{%  enddocs %}

{%  docs  sb_amount_eligible_tx %}
'SB amount for transactions where SB had been activated, user had an eligible savingsplan, and transaction was eligible'
{%  enddocs %}

{%  docs sb_amount_below_cap %}
'SB amount below monthly cap for transactions where SB had been activated, user had an eligible savingsplan, and transaction was eligible'
{%  enddocs %}

{%  docs sb_amount_invested %}
'SB amount that was invested. Differs from amount_below_cap due to execution errors or savingsplan changes. Data for current month is an estimate'
{%  enddocs %}
