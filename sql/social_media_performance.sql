-- ============================================================
-- USWNT Fan Analytics | Social Media Performance
-- Description: Analyzes social engagement across platforms,
--              post types, and competition stages
-- ============================================================


-- Social numbers across all platforms and posts

SELECT
    COUNT(*) AS total_posts,
    SUM(impressions) AS total_impressions,
    SUM(reach)  AS total_reach,
    SUM(engagements) AS total_engagements,
    SUM(likes) AS total_likes,
    SUM(comments) AS total_comments,
    SUM(shares) AS total_shares,
    SUM(link_clicks)  AS total_link_clicks,
    ROUND(AVG(engagement_rate) * 100, 2) AS avg_engagement_rate_pct
FROM social_media;



-- Which platforms are driving the most engagement
SELECT
    platform,
    COUNT(*) AS total_posts,
    SUM(impressions) AS total_impressions,
    SUM(reach) AS total_reach,
    SUM(engagements) AS total_engagements,
    SUM(link_clicks) AS total_link_clicks,
    ROUND(AVG(engagement_rate) * 100, 2) AS avg_engagement_rate_pct,
    ROUND(SUM(engagements) * 1.0 / SUM(impressions) * 100, 2) AS overall_engagement_rate_pct
FROM social_media
GROUP BY platform
ORDER BY total_engagements DESC;



-- Which content types resonate most with fans
SELECT
    post_type,
    COUNT(*) AS total_posts,
    SUM(impressions)  AS total_impressions,
    SUM(engagements) AS total_engagements,
    SUM(link_clicks) AS total_link_clicks,
    ROUND(AVG(engagement_rate) * 100, 2) AS avg_engagement_rate_pct
FROM social_media
GROUP BY post_type
ORDER BY avg_engagement_rate_pct DESC;



-- Best performing content type on each platform
SELECT
    platform,
    post_type,
    COUNT(*) AS total_posts,
    SUM(engagements) AS total_engagements,
    ROUND(AVG(engagement_rate) * 100, 2) AS avg_engagement_rate_pct
FROM social_media
GROUP BY platform, post_type
ORDER BY platform, avg_engagement_rate_pct DESC;



-- Does content perform better during World Cup vs Olympics vs Friendlies
SELECT
    competition,
    COUNT(*) AS total_posts,
    SUM(impressions) AS total_impressions,
    SUM(engagements) AS total_engagements,
    SUM(link_clicks) AS total_link_clicks,
    ROUND(AVG(engagement_rate) * 100, 2) AS avg_engagement_rate_pct
FROM social_media
GROUP BY competition
ORDER BY avg_engagement_rate_pct DESC;



-- Which individual matches drove the most social interaction
SELECT
    m.opponent,
    m.competition,
    m.result,
    m.score,
    COUNT(*) AS total_posts,
    SUM(s.impressions)  AS total_impressions,
    SUM(s.engagements)  AS total_engagements,
    SUM(s.link_clicks) AS total_link_clicks,
    ROUND(AVG(s.engagement_rate) * 100, 2)  AS avg_engagement_rate_pct
FROM social_media s
JOIN match_reference m ON s.match_id = m.match_id
GROUP BY m.match_id
ORDER BY total_engagements DESC;



-- How fans are engaging by interaction type
SELECT
    platform,
    SUM(likes) AS total_likes,
    SUM(comments)  AS total_comments,
    SUM(shares) AS total_shares,
    ROUND(SUM(likes) * 100.0 / SUM(engagements), 1) AS pct_likes,
    ROUND(SUM(comments) * 100.0 / SUM(engagements), 1) AS pct_comments,
    ROUND(SUM(shares) * 100.0 / SUM(engagements), 1) AS pct_shares
FROM social_media
GROUP BY platform
ORDER BY total_likes DESC;



-- Highest engagement rate posts across all platforms
SELECT
    s.post_id,
    m.opponent,
    m.competition,
    s.platform,
    s.post_type,
    s.impressions,
    s.engagements,
    s.link_clicks,
    ROUND(s.engagement_rate * 100, 2) AS engagement_rate_pct
FROM social_media s
JOIN match_reference m ON s.match_id = m.match_id
ORDER BY engagement_rate_pct DESC
LIMIT 10;



-- Which platform and post type combinations are actually driving traffic
SELECT
    platform,
    post_type,
    SUM(link_clicks)  AS total_link_clicks,
    SUM(impressions) AS total_impressions,
    ROUND(SUM(link_clicks) * 100.0 / SUM(impressions), 2) AS click_through_rate_pct
FROM social_media
GROUP BY platform, post_type
ORDER BY click_through_rate_pct DESC
LIMIT 15;



-- Do match results affect social engagement
SELECT
    m.result,
    COUNT(DISTINCT m.match_id) AS total_matches,
    COUNT(*) AS total_posts,
    SUM(s.impressions) AS total_impressions,
    SUM(s.engagements)  AS total_engagements,
    ROUND(AVG(s.engagement_rate) * 100, 2) AS avg_engagement_rate_pct,
    ROUND(AVG(s.reach), 0) AS avg_reach_per_post
FROM social_media s
JOIN match_reference m ON s.match_id = m.match_id
GROUP BY m.result
ORDER BY avg_engagement_rate_pct DESC;