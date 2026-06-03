import pandas as pd
import sqlite3
import matplotlib.pyplot as plt
import matplotlib.ticker as mticker
import seaborn as sns
import os

# Setup
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_FILE = os.path.join(BASE_DIR, 'data', 'uswnt_fans.db')
OUTPUT_DIR = os.path.join(BASE_DIR, 'python', 'charts')
os.makedirs(OUTPUT_DIR, exist_ok=True)

conn = sqlite3.connect(DB_FILE)

# USWNT brand colors
NAVY = '#003087'
RED = '#BF0D3E'
WHITE = '#FFFFFF'
LIGHT = '#F0F4FF'

sns.set_theme(style='whitegrid', font='Arial')

def save(fig, filename):
    path = os.path.join(OUTPUT_DIR, filename)
    fig.savefig(path, dpi=150, bbox_inches='tight')
    plt.close(fig)
    print(f"Saved: {filename}")

# 1. Fan segment distribution
df = pd.read_sql_query("""
    SELECT fan_segment, COUNT(*) AS total
    FROM fan_profiles
    GROUP BY fan_segment
    ORDER BY total DESC
""", conn)

fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.barh(df['fan_segment'], df['total'], color=NAVY)
ax.bar_label(bars, padding=4, fmt='%d', fontsize=9)
ax.set_title('Fanbase by Segment', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Number of Fans', fontsize=10)
ax.invert_yaxis()
fig.tight_layout()
save(fig, '01_fan_segment_distribution.png')

# 2. Age group distribution
df = pd.read_sql_query("""
    SELECT age_group, COUNT(*) AS total
    FROM fan_profiles
    GROUP BY age_group
    ORDER BY age_group
""", conn)

fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.bar(df['age_group'], df['total'], color=RED)
ax.bar_label(bars, padding=4, fmt='%d', fontsize=9)
ax.set_title('Fanbase by Age Group', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Age Group', fontsize=10)
ax.set_ylabel('Number of Fans', fontsize=10)
fig.tight_layout()
save(fig, '02_age_group_distribution.png')

# 3. Ticket revenue by match
df = pd.read_sql_query("""
    SELECT
        m.opponent || ' (' || m.competition || ')' AS match_label,
        ROUND(SUM(t.total_price), 2) AS total_revenue
    FROM ticket_transactions t
    JOIN match_reference m ON t.match_id = m.match_id
    GROUP BY m.match_id
    ORDER BY total_revenue DESC
""", conn)

fig, ax = plt.subplots(figsize=(11, 6))
bars = ax.barh(df['match_label'], df['total_revenue'], color=NAVY)
ax.bar_label(bars, padding=4, fmt='$%.0f', fontsize=8)
ax.set_title('Ticket Revenue by Match', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Total Revenue ($)', fontsize=10)
ax.xaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'${x:,.0f}'))
ax.invert_yaxis()
fig.tight_layout()
save(fig, '03_ticket_revenue_by_match.png')

# 4. Revenue by fan segment
df = pd.read_sql_query("""
    SELECT
        f.fan_segment,
        ROUND(SUM(t.total_price), 2) AS ticket_revenue,
        ROUND(SUM(m.total_revenue), 2) AS merch_revenue
    FROM fan_profiles f
    LEFT JOIN ticket_transactions t ON f.fan_id = t.fan_id
    LEFT JOIN merch_transactions m ON f.fan_id = m.fan_id
    GROUP BY f.fan_segment
    ORDER BY ticket_revenue DESC
""", conn)

fig, ax = plt.subplots(figsize=(10, 6))
x = range(len(df))
width = 0.4
ax.bar([i - width/2 for i in x], df['ticket_revenue'], width, label='Ticket Revenue', color=NAVY)
ax.bar([i + width/2 for i in x], df['merch_revenue'], width, label='Merch Revenue', color=RED)
ax.set_xticks(list(x))
ax.set_xticklabels(df['fan_segment'], rotation=15, ha='right', fontsize=9)
ax.set_title('Ticket vs Merch Revenue by Fan Segment', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_ylabel('Total Revenue ($)', fontsize=10)
ax.yaxis.set_major_formatter(mticker.FuncFormatter(lambda x, _: f'${x:,.0f}'))
ax.legend()
fig.tight_layout()
save(fig, '04_revenue_by_fan_segment.png')

# 5. NPS distribution
df = pd.read_sql_query("""
    SELECT nps_score, COUNT(*) AS total
    FROM fan_profiles
    GROUP BY nps_score
    ORDER BY nps_score
""", conn)

colors = [RED if s <= 6 else '#FFA500' if s <= 8 else '#2ECC71' for s in df['nps_score']]
fig, ax = plt.subplots(figsize=(10, 5))
bars = ax.bar(df['nps_score'], df['total'], color=colors)
ax.bar_label(bars, padding=3, fmt='%d', fontsize=8)
ax.set_title('NPS Score Distribution', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('NPS Score', fontsize=10)
ax.set_ylabel('Number of Fans', fontsize=10)
ax.set_xticks(df['nps_score'])
from matplotlib.patches import Patch
legend = [Patch(color=RED, label='Detractor (0-6)'),
          Patch(color='#FFA500', label='Passive (7-8)'),
          Patch(color='#2ECC71', label='Promoter (9-10)')]
ax.legend(handles=legend)
fig.tight_layout()
save(fig, '05_nps_distribution.png')

# 6. Top 10 states by fan count
df = pd.read_sql_query("""
    SELECT state_name, COUNT(*) AS total
    FROM fan_profiles
    GROUP BY state_name
    ORDER BY total DESC
    LIMIT 10
""", conn)

fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.barh(df['state_name'], df['total'], color=NAVY)
ax.bar_label(bars, padding=4, fmt='%d', fontsize=9)
ax.set_title('Top 10 States by Fan Count', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Number of Fans', fontsize=10)
ax.invert_yaxis()
fig.tight_layout()
save(fig, '06_top_states_by_fan_count.png')

# 7. Top player jersey sales
df = pd.read_sql_query("""
    SELECT player_name, SUM(quantity) AS units_sold
    FROM merch_transactions
    WHERE player_name IS NOT NULL
    GROUP BY player_name
    ORDER BY units_sold DESC
""", conn)

fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.barh(df['player_name'], df['units_sold'], color=RED)
ax.bar_label(bars, padding=4, fmt='%d', fontsize=9)
ax.set_title('Jersey & Merch Sales by Player', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Units Sold', fontsize=10)
ax.invert_yaxis()
fig.tight_layout()
save(fig, '07_player_merch_sales.png')

# 8. Social engagement by platform
df = pd.read_sql_query("""
    SELECT platform, ROUND(AVG(engagement_rate) * 100, 2) AS avg_engagement_rate
    FROM social_media
    GROUP BY platform
    ORDER BY avg_engagement_rate DESC
""", conn)

fig, ax = plt.subplots(figsize=(8, 5))
bars = ax.bar(df['platform'], df['avg_engagement_rate'], color=NAVY)
ax.bar_label(bars, padding=4, fmt='%.2f%%', fontsize=9)
ax.set_title('Average Engagement Rate by Platform', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Platform', fontsize=10)
ax.set_ylabel('Avg Engagement Rate (%)', fontsize=10)
fig.tight_layout()
save(fig, '08_social_engagement_by_platform.png')

# 9. Purchase lead time
df = pd.read_sql_query("""
    SELECT
        CASE
            WHEN days_before_match = 0                THEN '0 - Day of Match'
            WHEN days_before_match BETWEEN 1 AND 7    THEN '1 - 1-7 Days Before'
            WHEN days_before_match BETWEEN 8 AND 14   THEN '2 - 8-14 Days Before'
            WHEN days_before_match BETWEEN 15 AND 30  THEN '3 - 15-30 Days Before'
            WHEN days_before_match BETWEEN 31 AND 60  THEN '4 - 31-60 Days Before'
        END AS purchase_window,
        COUNT(*) AS total_transactions
    FROM ticket_transactions
    GROUP BY purchase_window
    ORDER BY purchase_window
""", conn)

fig, ax = plt.subplots(figsize=(9, 5))
labels = [l.split(' - ')[1] for l in df['purchase_window']]
bars = ax.bar(labels, df['total_transactions'], color=RED)
ax.bar_label(bars, padding=4, fmt='%d', fontsize=9)
ax.set_title('Ticket Purchase Lead Time', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Purchase Window', fontsize=10)
ax.set_ylabel('Number of Transactions', fontsize=10)
fig.tight_layout()
save(fig, '09_ticket_purchase_lead_time.png')

# 10. Acquisition channel by fan count
df = pd.read_sql_query("""
    SELECT acquisition_channel, COUNT(*) AS total
    FROM fan_profiles
    GROUP BY acquisition_channel
    ORDER BY total DESC
""", conn)

fig, ax = plt.subplots(figsize=(9, 5))
bars = ax.barh(df['acquisition_channel'], df['total'], color=NAVY)
ax.bar_label(bars, padding=4, fmt='%d', fontsize=9)
ax.set_title('Fan Acquisition by Channel', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Number of Fans', fontsize=10)
ax.invert_yaxis()
fig.tight_layout()
save(fig, '10_acquisition_channel.png')

conn.close()
print("\nAll charts saved to python/charts/")