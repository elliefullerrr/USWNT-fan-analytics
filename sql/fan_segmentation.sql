-- ============================================================
-- USWNT Fan Analytics | Fan Segmentation Analysis
-- Description: Breaks down the fanbase by demographics,
--              segment, NPS, and engagement preferences
-- ============================================================


-- Total fanbase
SELECT
    COUNT(*) AS total_fans,
    ROUND(AVG(age), 1) AS avg_age,
    SUM(CASE WHEN season_ticket_holder = 1 THEN 1 ELSE 0 END) AS season_ticket_holders,
    ROUND(AVG(nps_score), 2) AS avg_nps,
    SUM(CASE WHEN email_opt_in = 1 THEN 1 ELSE 0 END)  AS email_opted_in,
    SUM(CASE WHEN sms_opt_in = 1 THEN 1 ELSE 0 END)    AS sms_opted_in
FROM fan_profiles;


-- Fans by segment
SELECT
    fan_segment,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_fanbase,
    ROUND(AVG(age), 1) AS avg_age,
    ROUND(AVG(nps_score), 2) AS avg_nps,
    SUM(CASE WHEN season_ticket_holder = 1 THEN 1 ELSE 0 END)  AS season_ticket_holders,
    SUM(CASE WHEN email_opt_in = 1 THEN 1 ELSE 0 END) AS email_opted_in
FROM fan_profiles
GROUP BY fan_segment
ORDER BY total_fans DESC;


-- Fans by age
SELECT
    age_group,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_fanbase,
    ROUND(AVG(nps_score), 2) AS avg_nps,
    SUM(CASE WHEN season_ticket_holder = 1 THEN 1 ELSE 0 END)  AS season_ticket_holders
FROM fan_profiles
GROUP BY age_group
ORDER BY age_group;


-- Fans by gender
SELECT
    gender,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_fanbase,
    ROUND(AVG(nps_score), 2) AS avg_nps
FROM fan_profiles
GROUP BY gender
ORDER BY total_fans DESC;


-- Fan count by state (top 10)
SELECT
    state_name,
    COUNT(*)  AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)  AS pct_of_fanbase,
    SUM(CASE WHEN season_ticket_holder = 1 THEN 1 ELSE 0 END) AS season_ticket_holders,
    ROUND(AVG(nps_score), 2) AS avg_nps
FROM fan_profiles
GROUP BY state_name
ORDER BY total_fans DESC
LIMIT 10;


-- Promoters, Passives, and Detractors across the fanbase
SELECT
    nps_category,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_fanbase,
    ROUND(AVG(age), 1) AS avg_age, fan_segment
FROM fan_profiles
GROUP BY nps_category, fan_segment
ORDER BY nps_category, total_fans DESC;


-- Which channels are bringing in the most fans and highest NPS
SELECT
    acquisition_channel,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)  AS pct_of_fanbase,
    ROUND(AVG(nps_score), 2) AS avg_nps,
    SUM(CASE WHEN season_ticket_holder = 1 THEN 1 ELSE 0 END) AS season_ticket_holders
FROM fan_profiles
GROUP BY acquisition_channel
ORDER BY total_fans DESC;


-- Where each fan segment spends their time online
SELECT
    fan_segment,
    primary_social_platform,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY fan_segment), 1) AS pct_within_segment
FROM fan_profiles
WHERE primary_social_platform != 'None'
GROUP BY fan_segment, primary_social_platform
ORDER BY fan_segment, total_fans DESC;


-- Fan favorite players broken down by segment
SELECT
    fan_segment,
    preferred_player,
    COUNT(*) AS total_fans,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY fan_segment), 1) AS pct_within_segment
FROM fan_profiles
WHERE preferred_player IS NOT NULL
GROUP BY fan_segment, preferred_player
ORDER BY fan_segment, total_fans DESC;


-- Characteristics of season ticket holders vs non-holders
SELECT
    CASE WHEN season_ticket_holder = 1 THEN 'Season Ticket Holder' ELSE 'Non-Holder' END AS fan_type,
    COUNT(*) AS total_fans,
    ROUND(AVG(age), 1) AS avg_age,
    ROUND(AVG(nps_score), 2) AS avg_nps,
    SUM(CASE WHEN email_opt_in = 1 THEN 1 ELSE 0 END) AS email_opted_in,
    SUM(CASE WHEN sms_opt_in = 1 THEN 1 ELSE 0 END) AS sms_opted_in
FROM fan_profiles
GROUP BY season_ticket_holder;