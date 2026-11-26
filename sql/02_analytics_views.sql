-- 1. Executive KPI Summary
CREATE OR REPLACE VIEW blinkit_dw.vw_kpi_summary AS
SELECT
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(AVG(sales), 2) AS avg_sales_per_item,
    COUNT(*) AS total_items_sold,
    ROUND(AVG(rating), 2) AS avg_rating
FROM blinkit_dw.fact_sales;

-- 2. Sales & Rating by Outlet Tier and Type
CREATE OR REPLACE VIEW blinkit_dw.vw_sales_by_outlet AS
SELECT
    o.outlet_identifier,
    o.outlet_location_type,
    o.outlet_size,
    o.outlet_type,
    o.outlet_establishment_year,
    COUNT(f.sales_id) AS item_count,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(AVG(f.sales), 2) AS avg_sales,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM blinkit_dw.fact_sales f
JOIN blinkit_dw.dim_outlet o ON f.outlet_identifier = o.outlet_identifier
GROUP BY
    o.outlet_identifier,
    o.outlet_location_type,
    o.outlet_size,
    o.outlet_type,
    o.outlet_establishment_year;

-- 3. Product Category & Fat Content Performance
CREATE OR REPLACE VIEW blinkit_dw.vw_category_performance AS
SELECT
    i.item_type,
    i.item_fat_content,
    COUNT(f.sales_id) AS item_count,
    ROUND(SUM(f.sales), 2) AS total_sales,
    ROUND(AVG(f.sales), 2) AS avg_sales,
    ROUND(AVG(f.item_visibility), 4) AS avg_visibility,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM blinkit_dw.fact_sales f
JOIN blinkit_dw.dim_item i ON f.item_identifier = i.item_identifier
GROUP BY i.item_type, i.item_fat_content;