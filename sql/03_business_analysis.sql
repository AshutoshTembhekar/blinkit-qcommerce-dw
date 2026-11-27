-- ============================================================================
-- 03_business_analysis.sql
-- Advanced Q-Commerce Business Queries (CTEs, Window Functions, Pareto Analysis)
-- ============================================================================

-- 1. Category Revenue Ranking & Cumulative Pareto (80/20) Contribution
WITH category_sales AS (
    SELECT 
        i.item_type,
        COUNT(f.sales_id) AS total_transactions,
        ROUND(SUM(f.sales)::numeric, 2) AS category_revenue,
        ROUND(AVG(f.rating)::numeric, 2) AS avg_rating
    FROM fact_sales f
    JOIN dim_item i ON f.item_identifier = i.item_identifier
    GROUP BY i.item_type
)
SELECT 
    RANK() OVER (ORDER BY category_revenue DESC) AS revenue_rank,
    item_type,
    total_transactions,
    category_revenue,
    ROUND((category_revenue / SUM(category_revenue) OVER ()) * 100, 2) AS pct_share,
    ROUND((SUM(category_revenue) OVER (ORDER BY category_revenue DESC) / SUM(category_revenue) OVER ()) * 100, 2) AS cumulative_pct,
    avg_rating
FROM category_sales
ORDER BY revenue_rank;

-- 2. Top 3 Performing Categories Within Each Outlet Location Tier
WITH tier_category_perf AS (
    SELECT 
        o.outlet_location_type AS tier,
        i.item_type,
        ROUND(SUM(f.sales)::numeric, 2) AS total_sales,
        DENSE_RANK() OVER (
            PARTITION BY o.outlet_location_type 
            ORDER BY SUM(f.sales) DESC
        ) AS tier_rank
    FROM fact_sales f
    JOIN dim_outlet o ON f.outlet_identifier = o.outlet_identifier
    JOIN dim_item i ON f.item_identifier = i.item_identifier
    GROUP BY o.outlet_location_type, i.item_type
)
SELECT 
    tier,
    tier_rank,
    item_type,
    total_sales
FROM tier_category_perf
WHERE tier_rank <= 3
ORDER BY tier, tier_rank;

-- 3. Outlet Format Efficiency vs. Platform Benchmark
SELECT 
    o.outlet_type,
    COUNT(DISTINCT o.outlet_identifier) AS store_count,
    COUNT(f.sales_id) AS total_items_sold,
    ROUND(SUM(f.sales)::numeric, 2) AS total_revenue,
    ROUND(AVG(f.sales)::numeric, 2) AS avg_basket_item_value,
    ROUND((AVG(f.sales) - AVG(AVG(f.sales)) OVER ())::numeric, 2) AS variance_vs_platform_avg,
    ROUND(AVG(f.rating)::numeric, 2) AS avg_customer_rating
FROM fact_sales f
JOIN dim_outlet o ON f.outlet_identifier = o.outlet_identifier
GROUP BY o.outlet_type
ORDER BY total_revenue DESC;