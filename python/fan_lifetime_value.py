import pandas as pd
import sqlite3
import os

# Setup
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_FILE = os.path.join(BASE_DIR, 'data', 'uswnt_fans.db')
OUTPUT_FILE = os.path.join(BASE_DIR, 'data', 'fan_lifetime_value.csv')

conn = sqlite3.connect(DB_FILE)


# Pull ticket spend per fan
ticket_spend = pd.read_sql_query("""
    SELECT
        fan_id,
        COUNT(DISTINCT match_id)    AS matches_attended,
        SUM(quantity)               AS total_tickets,
        ROUND(SUM(total_price), 2)  AS ticket_spend
    FROM ticket_transactions
    GROUP BY fan_id
""", conn)

# Pull merch spend per fan
merch_spend = pd.read_sql_query("""
    SELECT
        fan_id,
        COUNT(*)                    AS merch_transactions,
        SUM(quantity)               AS total_items,
        ROUND(SUM(total_revenue), 2) AS merch_spend
    FROM merch_transactions
    GROUP BY fan_id
""", conn)

# Pull fan profile info
profiles = pd.read_sql_query("""
    SELECT
        fan_id,
        first_name || ' ' || last_name AS fan_name,
        age,
        age_group,
        fan_segment,
        state_name,
        season_ticket_holder,
        nps_score,
        nps_category,
        email_opt_in,
        sms_opt_in,
        preferred_player,
        acquisition_channel
    FROM fan_profiles
""", conn)

conn.close()

# Merge all together
flv = profiles.merge(ticket_spend, on='fan_id', how='left')
flv = flv.merge(merch_spend, on='fan_id', how='left')

# Fill fans with no purchases with zero
flv[['matches_attended', 'total_tickets', 'ticket_spend',
     'merch_transactions', 'total_items', 'merch_spend']] = \
    flv[['matches_attended', 'total_tickets', 'ticket_spend',
         'merch_transactions', 'total_items', 'merch_spend']].fillna(0)

# Calculate lifetime value
flv['total_lifetime_value'] = flv['ticket_spend'] + flv['merch_spend']

# Assign value tiers
def assign_tier(ltv):
    if ltv >= 1000:
        return 'Platinum'
    elif ltv >= 500:
        return 'Gold'
    elif ltv >= 200:
        return 'Silver'
    elif ltv > 0:
        return 'Bronze'
    else:
        return 'Unengaged'

flv['value_tier'] = flv['total_lifetime_value'].apply(assign_tier)

# Engagement score (0-100)
# Weighted score based on spend, attendance, NPS, and opt-ins
flv['engagement_score'] = (
    (flv['total_lifetime_value'].clip(0, 2000) / 2000 * 50) +  # 50pts for spend
    (flv['matches_attended'].clip(0, 10) / 10 * 20) +           # 20pts for attendance
    (flv['nps_score'] / 10 * 20) +                              # 20pts for NPS
    (flv['email_opt_in'].astype(int) * 5) +                     # 5pts for email opt-in
    (flv['sms_opt_in'].astype(int) * 5)                         # 5pts for SMS opt-in
).round(1)

# Summary by value tier
print("=== Fan Lifetime Value Summary ===\n")
tier_summary = flv.groupby('value_tier').agg(
    total_fans=('fan_id', 'count'),
    avg_ltv=('total_lifetime_value', 'mean'),
    total_revenue=('total_lifetime_value', 'sum'),
    avg_matches=('matches_attended', 'mean'),
    avg_nps=('nps_score', 'mean')
).round(2).reset_index()
tier_summary = tier_summary.sort_values('avg_ltv', ascending=False)
print(tier_summary.to_string(index=False))

# Summary by fan segment
print("\n=== Average LTV by Fan Segment ===\n")
segment_summary = flv.groupby('fan_segment').agg(
    total_fans=('fan_id', 'count'),
    avg_ltv=('total_lifetime_value', 'mean'),
    avg_ticket_spend=('ticket_spend', 'mean'),
    avg_merch_spend=('merch_spend', 'mean'),
    avg_engagement_score=('engagement_score', 'mean')
).round(2).reset_index()
segment_summary = segment_summary.sort_values('avg_ltv', ascending=False)
print(segment_summary.to_string(index=False))

# Top 10 highest value fans
print("\n=== Top 10 Highest Value Fans ===\n")
top_fans = flv.nlargest(10, 'total_lifetime_value')[[
    'fan_id', 'fan_name', 'fan_segment', 'state_name',
    'ticket_spend', 'merch_spend', 'total_lifetime_value',
    'value_tier', 'engagement_score'
]]
print(top_fans.to_string(index=False))

# Export to CSV
flv.to_csv(OUTPUT_FILE, index=False)
print(f"\nFull LTV dataset exported to: {OUTPUT_FILE}")
print(f"Total fans scored: {len(flv):,}")