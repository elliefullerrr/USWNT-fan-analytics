-- ============================================================
-- USWNT Fan Analytics | Ticket Revenue Analysis
-- Description: Analyzes ticket revenue across matches,
--              segments, purchase behavior, and channels
-- ============================================================


-- Ticket revenue across all matches
SELECT
    COUNT(DISTINCT fan_id) AS unique_fans,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS total_tickets_sold,
    ROUND(SUM(total_price), 2)  AS total_revenue,
    ROUND(AVG(total_price), 2)  AS avg_transaction_value,
    ROUND(AVG(unit_price), 2) AS avg_ticket_price
FROM ticket_transactions;


-- Ticketing revenue by month
SELECT
    m.match_id,
    m.date,
    m.opponent,
    m.competition,
    m.venue,
    m.result,
    m.attendance,
    COUNT(DISTINCT t.fan_id)  AS unique_buyers,
    SUM(t.quantity)  AS tickets_sold,
    ROUND(SUM(t.total_price), 2) AS total_revenue,
    ROUND(AVG(t.unit_price), 2) AS avg_ticket_price
FROM ticket_transactions t
JOIN match_reference m ON t.match_id = m.match_id
GROUP BY m.match_id
ORDER BY total_revenue DESC;


-- Ticketing revenue by competition type
SELECT
    m.competition,
    COUNT(DISTINCT m.match_id) AS total_matches,
    COUNT(DISTINCT t.fan_id) AS unique_buyers,
    SUM(t.quantity) AS tickets_sold,
    ROUND(SUM(t.total_price), 2) AS total_revenue,
    ROUND(AVG(t.unit_price), 2) AS avg_ticket_price,
    ROUND(SUM(t.total_price) / COUNT(DISTINCT m.match_id), 2) AS avg_revenue_per_match
FROM ticket_transactions t
JOIN match_reference m ON t.match_id = m.match_id
GROUP BY m.competition
ORDER BY total_revenue DESC;


-- Ticket revenue by ticket type
SELECT
    ticket_type,
    COUNT(*)  AS total_transactions,
    SUM(quantity) AS tickets_sold,
    ROUND(SUM(total_price), 2) AS total_revenue,
    ROUND(AVG(unit_price), 2) AS avg_unit_price,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_transactions
FROM ticket_transactions
GROUP BY ticket_type
ORDER BY total_revenue DESC;


-- Ticket revenue by fan segment
SELECT
    f.fan_segment,
    COUNT(DISTINCT t.fan_id) AS unique_buyers,
    COUNT(*) AS total_transactions,
    SUM(t.quantity) AS tickets_sold,
    ROUND(SUM(t.total_price), 2) AS total_revenue,
    ROUND(AVG(t.total_price), 2) AS avg_transaction_value,
    ROUND(SUM(t.total_price) / COUNT(DISTINCT t.fan_id), 2) AS revenue_per_fan
FROM ticket_transactions t
JOIN fan_profiles f ON t.fan_id = f.fan_id
GROUP BY f.fan_segment
ORDER BY total_revenue DESC;


-- Ticket revenue by purchase channel
SELECT
    purchase_channel,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS tickets_sold,
    ROUND(SUM(total_price), 2) AS total_revenue,
    ROUND(AVG(unit_price), 2) AS avg_ticket_price,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 1) AS pct_of_transactions
FROM ticket_transactions
GROUP BY purchase_channel
ORDER BY total_revenue DESC;


-- How far in advance tickets are bought
SELECT
    CASE
        WHEN days_before_match = 0         THEN 'Day of Match'
        WHEN days_before_match BETWEEN 1 AND 7   THEN '1-7 Days Before'
        WHEN days_before_match BETWEEN 8 AND 14  THEN '8-14 Days Before'
        WHEN days_before_match BETWEEN 15 AND 30 THEN '15-30 Days Before'
        WHEN days_before_match BETWEEN 31 AND 60 THEN '31-60 Days Before'
    END AS purchase_window,
    COUNT(*) AS total_transactions,
    SUM(quantity) AS tickets_sold,
    ROUND(SUM(total_price), 2) AS total_revenue,
    ROUND(AVG(unit_price), 2) AS avg_ticket_price
FROM ticket_transactions
GROUP BY purchase_window
ORDER BY MIN(days_before_match);


-- Individual fans by total ticket spend (top 10)
SELECT
    f.fan_id,
    f.first_name || ' ' || f.last_name AS fan_name,
    f.fan_segment,
    f.state_name,
    COUNT(DISTINCT t.match_id) AS matches_attended,
    SUM(t.quantity) AS total_tickets,
    ROUND(SUM(t.total_price), 2) AS total_spend
FROM ticket_transactions t
JOIN fan_profiles f ON t.fan_id = f.fan_id
GROUP BY f.fan_id
ORDER BY total_spend DESC
LIMIT 10;


-- Ticket purchasing behavior between season ticket holder and non-holder
SELECT
    CASE WHEN f.season_ticket_holder = 1
        THEN 'Season Ticket Holder'
        ELSE 'Non-Holder'
    END AS fan_type,
    COUNT(DISTINCT t.fan_id) AS unique_buyers,
    COUNT(*) AS total_transactions,
    SUM(t.quantity) AS tickets_sold,
    ROUND(SUM(t.total_price), 2) AS total_revenue,
    ROUND(AVG(t.total_price), 2) AS avg_transaction_value,
    ROUND(SUM(t.total_price) / COUNT(DISTINCT t.fan_id), 2) AS revenue_per_fan
FROM ticket_transactions t
JOIN fan_profiles f ON t.fan_id = f.fan_id
GROUP BY f.season_ticket_holder;



-- Revenue by state (top 10)
SELECT
    f.state_name,
    COUNT(DISTINCT t.fan_id) AS unique_buyers,
    SUM(t.quantity) AS tickets_sold,
    ROUND(SUM(t.total_price), 2) AS total_revenue,
    ROUND(AVG(t.unit_price), 2) AS avg_ticket_price
FROM ticket_transactions t
JOIN fan_profiles f ON t.fan_id = f.fan_id
GROUP BY f.state_name
ORDER BY total_revenue DESC
LIMIT 10;


-- Compares attendance to ticket revenue per match
SELECT
    m.opponent,
    m.competition,
    m.result,
    m.attendance AS reported_attendance,
    SUM(t.quantity) AS tickets_sold_in_dataset,
    ROUND(SUM(t.total_price), 2) AS total_revenue,
    ROUND(SUM(t.total_price) / m.attendance, 2) AS revenue_per_attendee
FROM ticket_transactions t
JOIN match_reference m ON t.match_id = m.match_id
GROUP BY m.match_id
ORDER BY total_revenue DESC;