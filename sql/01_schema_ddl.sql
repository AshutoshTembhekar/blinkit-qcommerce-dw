-- Create dedicated schema for the Data Warehouse
CREATE SCHEMA IF NOT EXISTS blinkit_dw;

-- Drop existing tables in dependency order for idempotent re-runs
DROP TABLE IF EXISTS blinkit_dw.fact_sales CASCADE;
DROP TABLE IF EXISTS blinkit_dw.dim_item CASCADE;
DROP TABLE IF EXISTS blinkit_dw.dim_outlet CASCADE;

-- 1. Dimension: Outlets
CREATE TABLE blinkit_dw.dim_outlet (
    outlet_identifier          VARCHAR(20) PRIMARY KEY,
    outlet_establishment_year  INT NOT NULL,
    outlet_location_type       VARCHAR(20) NOT NULL,
    outlet_size                VARCHAR(20) NOT NULL,
    outlet_type                VARCHAR(50) NOT NULL
);

-- 2. Dimension: Items (Products)
CREATE TABLE blinkit_dw.dim_item (
    item_identifier   VARCHAR(20) PRIMARY KEY,
    item_type         VARCHAR(50) NOT NULL,
    item_fat_content  VARCHAR(20) NOT NULL,
    item_weight       NUMERIC(8, 3)
);

-- 3. Fact: Sales Transactions
CREATE TABLE blinkit_dw.fact_sales (
    sales_id           SERIAL PRIMARY KEY,
    item_identifier    VARCHAR(20) NOT NULL REFERENCES blinkit_dw.dim_item(item_identifier),
    outlet_identifier  VARCHAR(20) NOT NULL REFERENCES blinkit_dw.dim_outlet(outlet_identifier),
    item_visibility    NUMERIC(10, 6) NOT NULL,
    sales              NUMERIC(12, 4) NOT NULL,
    rating             NUMERIC(3, 1) NOT NULL
);

-- Performance indexes for Power BI joins & filtering
CREATE INDEX idx_fact_sales_item ON blinkit_dw.fact_sales(item_identifier);
CREATE INDEX idx_fact_sales_outlet ON blinkit_dw.fact_sales(outlet_identifier);
CREATE INDEX idx_dim_outlet_tier ON blinkit_dw.dim_outlet(outlet_location_type);
CREATE INDEX idx_dim_item_type ON blinkit_dw.dim_item(item_type);