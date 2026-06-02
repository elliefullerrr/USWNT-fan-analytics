-- ============================================================
-- USWNT Fan Analytics | Email Campaign Performance
-- Description: Analyzes email engagement across campaigns,
--              device types, and fan segments
-- ============================================================


-- Email metrics across all campaigns
SELECT
    COUNT(*) AS total_emails_sent,
    SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END) AS total_opens,
    SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) AS total_clicks,
    SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) AS total_conversions,
    SUM(CASE WHEN unsubscribed = 1 THEN 1 ELSE 0 END) AS total_unsubscribes,
    ROUND(SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS open_rate_pct,
    ROUND(SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS click_rate_pct,
    ROUND(SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate_pct,
    ROUND(SUM(CASE WHEN unsubscribed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS unsubscribe_rate_pct
FROM email_campaigns;


-- Which campaigns are actually getting fans to open and click
SELECT
    campaign_name,
    COUNT(*) AS total_sent,
    ROUND(SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)  AS open_rate_pct,
    ROUND(SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS click_rate_pct,
    ROUND(SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate_pct,
    ROUND(SUM(CASE WHEN unsubscribed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS unsubscribe_rate_pct
FROM email_campaigns
GROUP BY campaign_name
ORDER BY conversion_rate_pct DESC;


-- How each fan segment responds to email outreach
SELECT
    f.fan_segment,
    COUNT(*) AS total_sent,
    ROUND(SUM(CASE WHEN e.opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS open_rate_pct,
    ROUND(SUM(CASE WHEN e.clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS click_rate_pct,
    ROUND(SUM(CASE WHEN e.converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate_pct,
    ROUND(SUM(CASE WHEN e.unsubscribed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS unsubscribe_rate_pct
FROM email_campaigns e
JOIN fan_profiles f ON e.fan_id = f.fan_id
GROUP BY f.fan_segment
ORDER BY conversion_rate_pct DESC;


-- Mobile vs desktop vs tablet engagement
SELECT
    device_type,
    COUNT(*) AS total_sent,
    ROUND(SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS open_rate_pct,
    ROUND(SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)  AS click_rate_pct,
    ROUND(SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate_pct,
    ROUND(SUM(CASE WHEN unsubscribed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS unsubscribe_rate_pct
FROM email_campaigns
GROUP BY device_type
ORDER BY conversion_rate_pct DESC;


-- Which matches drove the best email engagement when promoted
SELECT
    m.opponent,
    m.competition,
    m.result,
    COUNT(*)  AS total_sent,
    ROUND(SUM(CASE WHEN e.opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS open_rate_pct,
    ROUND(SUM(CASE WHEN e.clicked = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS click_rate_pct,
    ROUND(SUM(CASE WHEN e.converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate_pct
FROM email_campaigns e
JOIN match_reference m ON e.match_id = m.match_id
GROUP BY m.match_id
ORDER BY conversion_rate_pct DESC;



-- Step by step drop-off from send to conversion
SELECT
    COUNT(*) AS sent,
    SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END)  AS opened,
    SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) AS clicked,
    SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) AS converted,
    ROUND(SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1)                                                                   AS send_to_open_pct,
    ROUND(SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END) * 100.0 / NULLIF(SUM(CASE WHEN opened = 1 THEN 1 ELSE 0 END), 0), 1)                    AS open_to_click_pct,
    ROUND(SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) * 100.0 / NULLIF(SUM(CASE WHEN clicked = 1 THEN 1 ELSE 0 END), 0), 1)                 AS click_to_convert_pct
FROM email_campaigns;



-- Which campaign and device pairing converts best
SELECT
    campaign_name,
    device_type,
    COUNT(*) AS total_sent,
    ROUND(SUM(CASE WHEN converted = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS conversion_rate_pct
FROM email_campaigns
GROUP BY campaign_name, device_type
ORDER BY conversion_rate_pct DESC
LIMIT 10;



-- Segments most at risk of opting out
SELECT
    f.fan_segment,
    COUNT(*)  AS total_sent,
    SUM(CASE WHEN e.unsubscribed = 1 THEN 1 ELSE 0 END) AS total_unsubscribes,
    ROUND(SUM(CASE WHEN e.unsubscribed = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 1) AS unsubscribe_rate_pct
FROM email_campaigns e
JOIN fan_profiles f ON e.fan_id = f.fan_id
GROUP BY f.fan_segment
ORDER BY unsubscribe_rate_pct DESC;