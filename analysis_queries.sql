-- ============================================================
-- Sales Dataset Insights & Dashboard — SQL Queries
-- ============================================================

-- 1. Monthly revenue vs target (with variance)
SELECT
    s.year, s.month,
    ROUND(SUM(s.net_revenue), 2)                          AS actual_revenue,
    t.revenue_target,
    ROUND(SUM(s.net_revenue) - t.revenue_target, 2)       AS variance,
    ROUND(100.0 * SUM(s.net_revenue) / t.revenue_target, 1) AS achievement_pct
FROM sales_data s
JOIN monthly_targets t ON s.year = t.year AND s.month = t.month
GROUP BY s.year, s.month, t.revenue_target
ORDER BY s.year, s.month;


-- 2. Top products by revenue and margin (large dataset aggregation)
SELECT
    category,
    sub_category,
    COUNT(order_id)                                        AS total_orders,
    SUM(quantity)                                          AS units_sold,
    ROUND(SUM(net_revenue), 2)                             AS total_revenue,
    ROUND(AVG(gross_margin_pct), 2)                        AS avg_margin_pct,
    ROUND(SUM(gross_profit), 2)                            AS total_profit
FROM sales_data
WHERE return_flag = 0
GROUP BY category, sub_category
ORDER BY total_revenue DESC
LIMIT 20;


-- 3. YoY revenue growth by category
WITH yearly AS (
    SELECT category, year,
           ROUND(SUM(net_revenue), 2) AS revenue
    FROM sales_data
    GROUP BY category, year
),
with_prev AS (
    SELECT *,
        LAG(revenue) OVER (PARTITION BY category ORDER BY year) AS prev_revenue
    FROM yearly
)
SELECT
    category, year, revenue, prev_revenue,
    ROUND(100.0 * (revenue - prev_revenue) / NULLIF(prev_revenue, 0), 2) AS yoy_growth_pct
FROM with_prev
WHERE prev_revenue IS NOT NULL
ORDER BY year, yoy_growth_pct DESC;


-- 4. Regional performance scorecard
SELECT
    region,
    COUNT(DISTINCT sales_rep_id)                           AS sales_reps,
    COUNT(order_id)                                        AS total_orders,
    ROUND(SUM(net_revenue), 2)                             AS total_revenue,
    ROUND(AVG(net_revenue), 2)                             AS avg_order_value,
    ROUND(AVG(gross_margin_pct), 2)                        AS avg_margin_pct,
    ROUND(100.0 * SUM(return_flag) / COUNT(order_id), 2)   AS return_rate_pct
FROM sales_data
GROUP BY region
ORDER BY total_revenue DESC;


-- 5. Sales rep performance ranking (window function)
SELECT
    sales_rep_id,
    COUNT(order_id)                                        AS total_orders,
    ROUND(SUM(net_revenue), 2)                             AS total_revenue,
    ROUND(AVG(gross_margin_pct), 2)                        AS avg_margin_pct,
    RANK() OVER (ORDER BY SUM(net_revenue) DESC)           AS revenue_rank,
    NTILE(4) OVER (ORDER BY SUM(net_revenue) DESC)         AS performance_quartile
FROM sales_data
GROUP BY sales_rep_id
ORDER BY revenue_rank;


-- 6. Discount impact on revenue and margin
SELECT
    discount_pct,
    COUNT(order_id)                                        AS orders,
    ROUND(AVG(net_revenue), 2)                             AS avg_order_value,
    ROUND(AVG(gross_margin_pct), 2)                        AS avg_margin_pct,
    ROUND(SUM(net_revenue), 2)                             AS total_revenue,
    ROUND(100.0 * SUM(return_flag) / COUNT(order_id), 2)   AS return_rate_pct
FROM sales_data
GROUP BY discount_pct
ORDER BY discount_pct;


-- 7. Channel efficiency analysis
SELECT
    channel,
    customer_type,
    COUNT(order_id)                                        AS orders,
    ROUND(SUM(net_revenue), 2)                             AS total_revenue,
    ROUND(AVG(net_revenue), 2)                             AS avg_order_value,
    ROUND(AVG(gross_margin_pct), 2)                        AS avg_margin_pct
FROM sales_data
GROUP BY channel, customer_type
ORDER BY channel, total_revenue DESC;


-- 8. Running revenue cumulative (YTD tracker)
SELECT
    order_date,
    ROUND(SUM(net_revenue), 2)                             AS daily_revenue,
    ROUND(SUM(SUM(net_revenue)) OVER (
        PARTITION BY year
        ORDER BY order_date
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ), 2)                                                  AS ytd_revenue
FROM sales_data
GROUP BY order_date, year
ORDER BY order_date;


-- 9. Process inefficiency: high-discount + high-return orders (loss leaders)
SELECT
    category, sub_category, channel,
    COUNT(order_id)                                        AS orders,
    ROUND(AVG(discount_pct), 1)                            AS avg_discount_pct,
    ROUND(100.0*SUM(return_flag)/COUNT(order_id), 2)       AS return_rate_pct,
    ROUND(SUM(gross_profit), 2)                            AS total_profit,
    ROUND(AVG(gross_margin_pct), 2)                        AS avg_margin_pct
FROM sales_data
WHERE discount_pct >= 20
GROUP BY category, sub_category, channel
HAVING COUNT(order_id) > 5
ORDER BY avg_margin_pct ASC
LIMIT 15;
