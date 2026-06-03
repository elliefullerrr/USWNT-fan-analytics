import pandas as pd
import sqlite3
import matplotlib.pyplot as plt
import matplotlib.patches as mpatches
import os

# Setup
BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DB_FILE = os.path.join(BASE_DIR, 'data', 'uswnt_fans.db')
OUTPUT_DIR = os.path.join(BASE_DIR, 'python', 'charts')
os.makedirs(OUTPUT_DIR, exist_ok=True)

NAVY = '#003087'
RED = '#BF0D3E'

conn = sqlite3.connect(DB_FILE)

# Overall funnel
overall = pd.read_sql_query("""
    SELECT
        COUNT(*)                                                AS sent,
        SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END)            AS opened,
        SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END)           AS clicked,
        SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END)         AS converted
    FROM email_campaigns
""", conn)

# Funnel by campaign type
by_campaign = pd.read_sql_query("""
    SELECT
        campaign_name,
        COUNT(*)                                                AS sent,
        ROUND(SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)     AS open_rate,
        ROUND(SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)    AS click_rate,
        ROUND(SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)  AS conversion_rate
    FROM email_campaigns
    GROUP BY campaign_name
    ORDER BY conversion_rate DESC
""", conn)

# Funnel by fan segment
by_segment = pd.read_sql_query("""
    SELECT
        f.fan_segment,
        COUNT(*)                                                AS sent,
        ROUND(SUM(CASE WHEN e.opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)    AS open_rate,
        ROUND(SUM(CASE WHEN e.clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)   AS click_rate,
        ROUND(SUM(CASE WHEN e.converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate
    FROM email_campaigns e
    JOIN fan_profiles f ON e.fan_id = f.fan_id
    GROUP BY f.fan_segment
    ORDER BY conversion_rate DESC
""", conn)

conn.close()

# Chart 1: Overall funnel waterfall
stages = ['Sent', 'Opened', 'Clicked', 'Converted']
values = [
    int(overall['sent'].iloc[0]),
    int(overall['opened'].iloc[0]),
    int(overall['clicked'].iloc[0]),
    int(overall['converted'].iloc[0])
]
pct_of_sent = [100.0] + [round(v / values[0] * 100, 1) for v in values[1:]]

fig, ax = plt.subplots(figsize=(10, 6))
colors = [NAVY, '#1a5276', '#922b21', RED]
bars = ax.bar(stages, values, color=colors, width=0.5)

for bar, val, pct in zip(bars, values, pct_of_sent):
    ax.text(bar.get_x() + bar.get_width() / 2, bar.get_height() + 200,
            f'{val:,}\n({pct}%)', ha='center', va='bottom', fontsize=10, fontweight='bold')

ax.set_title('Email Campaign Funnel — Overall', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_ylabel('Number of Fans', fontsize=10)
ax.yaxis.set_major_formatter(plt.FuncFormatter(lambda x, _: f'{x:,.0f}'))
ax.set_ylim(0, values[0] * 1.15)
fig.tight_layout()
path = os.path.join(OUTPUT_DIR, '11_email_funnel_overall.png')
fig.savefig(path, dpi=150, bbox_inches='tight')
plt.close(fig)
print("Saved: 11_email_funnel_overall.png")

# Chart 2: Conversion rate by campaign type
fig, ax = plt.subplots(figsize=(10, 6))
bars = ax.barh(by_campaign['campaign_name'], by_campaign['conversion_rate'], color=NAVY)
ax.bar_label(bars, padding=4, fmt='%.1f%%', fontsize=9)
ax.set_title('Email Conversion Rate by Campaign Type', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_xlabel('Conversion Rate (%)', fontsize=10)
ax.invert_yaxis()
fig.tight_layout()
path = os.path.join(OUTPUT_DIR, '12_email_conversion_by_campaign.png')
fig.savefig(path, dpi=150, bbox_inches='tight')
plt.close(fig)
print("Saved: 12_email_conversion_by_campaign.png")

# Chart 3: Open, click, convert rates by fan segment
fig, ax = plt.subplots(figsize=(11, 6))
x = range(len(by_segment))
width = 0.25

ax.bar([i - width for i in x], by_segment['open_rate'], width, label='Open Rate', color=NAVY)
ax.bar([i for i in x], by_segment['click_rate'], width, label='Click Rate', color='#1a5276')
ax.bar([i + width for i in x], by_segment['conversion_rate'], width, label='Conversion Rate', color=RED)

ax.set_xticks(list(x))
ax.set_xticklabels(by_segment['fan_segment'], rotation=15, ha='right', fontsize=9)
ax.set_title('Email Funnel Rates by Fan Segment', fontsize=14, fontweight='bold', color=NAVY, pad=12)
ax.set_ylabel('Rate (%)', fontsize=10)
ax.legend()
fig.tight_layout()
path = os.path.join(OUTPUT_DIR, '13_email_funnel_by_segment.png')
fig.savefig(path, dpi=150, bbox_inches='tight')
plt.close(fig)
print("Saved: 13_email_funnel_by_segment.png")

print("\nAll email funnel charts saved to python/charts/")