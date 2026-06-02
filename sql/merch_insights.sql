-- ============================================================
-- USWNT Fan Analytics | Merchandise Insights
-- Description: Analyzes merch revenue across product categories,
--              players, purchase channels, and fan segments
-- ============================================================


-- Merch numbers across all transactions
SELECT
    COUNT(*) AS total_transactions,
    COUNT(DISTINCT fan_id) AS unique_buyers,
    SUM(quantity) AS total_units_sold,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(AVG(total_revenue), 2) AS avg_transaction_value,
    ROUND(AVG(unit_price), 2) AS avg_unit_price
FROM merch_transactions;



-- Best and worst performing product categories
SELECT
    item_category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_revenue), 2)  AS total_revenue,
    ROUND(AVG(unit_price), 2) AS avg_unit_price,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1)  AS pct_of_transactions
FROM merch_transactions
GROUP BY item_category
ORDER BY total_revenue DESC;



-- Which player jerseys are selling the most
SELECT
    player_name,
    item_category,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(AVG(unit_price), 2) AS avg_unit_price
FROM merch_transactions
WHERE player_name IS NOT NULL
GROUP BY player_name, item_category
ORDER BY total_revenue DESC;



-- Total merch revenue per player for all item types
SELECT
    player_name,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_revenue), 2) AS total_revenue
FROM merch_transactions
WHERE player_name IS NOT NULL
GROUP BY player_name
ORDER BY total_revenue DESC;



-- Online store vs match day stand vs team store performance
SELECT
    purchase_channel,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS units_sold,
    ROUND(SUM(total_revenue), 2) AS total_revenue,
    ROUND(AVG(unit_price), 2) AS avg_unit_price,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_transactions
FROM merch_transactions
GROUP BY purchase_channel
ORDER BY total_revenue DESC;



-- How much of merch revenue comes from match day impulse buys
SELECT
    CASE WHEN match_day_purchase = 1 THEN 'Match Day' ELSE 'Non Match Day' END AS purchase_timing,
    COUNT(*) AS total_transactions,
    SUM(quantity)  AS units_sold,
    ROUND(SUM(total_revenue), 2)  AS total_revenue,
    ROUND(AVG(unit_price), 2)  AS avg_unit_price,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_transactions
FROM merch_transactions
GROUP BY match_day_purchase;



-- Which segments are spending the most on merch
SELECT
    f.fan_segment,
    COUNT(DISTINCT m.fan_id) AS unique_buyers,
    COUNT(*) AS total_transactions,
    SUM(m.quantity) AS units_sold,
    ROUND(SUM(m.total_revenue), 2) AS total_revenue,
    ROUND(SUM(m.total_revenue) / COUNT(DISTINCT m.fan_id), 2) AS revenue_per_fan
FROM merch_transactions m
JOIN fan_profiles f ON m.fan_id = f.fan_id
GROUP BY f.fan_segment
ORDER BY total_revenue DESC;



-- Do fans actually buy their favorite player's jersey?
SELECT
    f.preferred_player,
    m.player_name AS jersey_purchased,
    COUNT(*) AS total_transactions,
    CASE WHEN f.preferred_player = m.player_name
        THEN 'Bought Favorite'
        ELSE 'Bought Other'
    END AS purchase_alignment
FROM merch_transactions m
JOIN fan_profiles f ON m.fan_id = f.fan_id
WHERE m.player_name IS NOT NULL
AND f.preferred_player IS NOT NULL
GROUP BY f.preferred_player, m.player_name
ORDER BY f.preferred_player, total_transactions DESC;



-- What different age groups are buying
SELECT
    f.age_group,
    m.item_category,
    COUNT(*)  AS total_transactions,
    ROUND(SUM(m.total_revenue), 2)  AS total_revenue,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY f.age_group), 1) AS pct_within_age_group
FROM merch_transactions m
JOIN fan_profiles f ON m.fan_id = f.fan_id
GROUP BY f.age_group, m.item_category
ORDER BY f.age_group, total_revenue DESC;



-- Individual fans by total merch spend
SELECT
    f.fan_id,
    f.first_name || ' ' || f.last_name AS fan_name,
    f.fan_segment,
    f.state_name,
    COUNT(*) AS total_transactions,
    SUM(m.quantity) AS units_purchased,
    ROUND(SUM(m.total_revenue), 2) AS total_spend
FROM merch_transactions m
JOIN fan_profiles f ON m.fan_id = f.fan_id
GROUP BY f.fan_id
ORDER BY total_spend DESC
LIMIT 10;