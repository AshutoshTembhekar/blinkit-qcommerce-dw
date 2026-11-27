# ⚡ Blinkit Q-Commerce Data Warehouse & Executive Analytics (`blinkit-qcommerce-dw`)

![CI](https://github.com/AshutoshTembhekar/blinkit-qcommerce-dw/actions/workflows/ci.yml/badge.svg)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Star%20Schema-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%26%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-ETL%20Pipeline-D71F00?style=for-the-badge)

> 🌐 **Live Interactive Web Dashboard:** [Launch Blinkit Executive Dashboard](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html) *(Enable GitHub Pages on `/docs` to activate)*

---

## 🎯 Executive Narrative: Why This Project Exists

Quick-Commerce (Q-Commerce) operates on razor-thin margins and 10-minute delivery SLAs. At that speed, **flat CSV reporting breaks down**—category managers, dark-store operators, and regional leads cannot rely on ad-hoc spreadsheets to answer critical unit-economics questions:

* *Which product categories drive disproportionate gross merchandise value (GMV) versus shelf-space clutter?*
* *How do Tier 1, Tier 2, and Tier 3 dark stores differ in basket value, SKU mix, and customer satisfaction?*
* *Are health-conscious ("Low Fat") SKUs outperforming legacy ("Regular") staples across different outlet footprints?*

**`blinkit-qcommerce-dw`** solves this by re-architecting raw retail transaction logs (**8,523 line items** across **1,559 unique SKUs** and **10 outlets**) into an end-to-end **PostgreSQL Star Schema Data Warehouse**, powered by an automated **Python ETL pipeline**, audited by a **`pytest` CI suite**, and surfaced through **dual Business Intelligence layers**: a live **Power BI Desktop** semantic model and a standalone **Blinkit-branded Web Executive Dashboard**.

---

## 🏗️ System Architecture

```mermaid
flowchart LR
    A[("Raw CSV Data\n(blinkit_data.csv)\n8,523 Records")] --> B["Python ETL Pipeline\n(Pandas + SQLAlchemy)"]
    
    subgraph ETL["Automated Ingestion & Cleaning"]
        B --> B1["Standardize Fat Content\n& Null Handling"]
        B1 --> B2["Normalize into\nDimensions & Facts"]
    end

    B2 --> C[("PostgreSQL Warehouse\n(blinkit_dw)")]

    subgraph DW["Star Schema & SQL Layer"]
        C --> D1["dim_outlet\n(10 Outlets)"]
        C --> D2["dim_item\n(1,559 SKUs)"]
        C --> F1["fact_sales\n(8,523 Rows)"]
        D1 -->|1:N| F1
        D2 -->|1:N| F1
        F1 --> V1["Analytical Views & Window Queries\n(02_analytics_views.sql,\n03_business_analysis.sql)"]
    end

    C --> PBI["Power BI Desktop\n(Star Schema + DAX)"]
    V1 --> WEB["Interactive Web Dashboard\n(HTML5 / Tailwind / Chart.js)"]
```

---

## 📊 Key Business Findings & Strategic Recommendations

| Metric | Value | Analytical Takeaway |
| :--- | :---: | :--- |
| **Total Gross Sales** | **$1.20M** (`$1,201,681.48`) | Concentrated heavily in daily essentials and impulse categories. |
| **Average Sales / Item** | **$140.99** | Consistent unit pricing across Tier 1–3 locations, proving demand volume—not price inflation—drives outlet revenue. |
| **Total Line Items** | **8,523** (`1,559` Unique SKUs) | High SKU reuse across outlet formats enables centralized procurement. |
| **Average Customer Rating** | **3.97 / 5.00** | Stable service quality across all 4 outlet formats (`3.95` to `3.99`). |
| **Top Revenue Categories** | **Fruits & Veg ($178K)**, **Snacks ($175K)** | Top 2 categories alone account for nearly **30%** of total platform GMV. |
| **Health vs. Regular Mix** | **64.6% Low Fat** vs. **35.4% Regular** | Clear consumer preference toward low-fat variants across both urban and emerging tiers. |
| **Dominant Outlet Format** | **Supermarket Type 1 ($787.5K)** | Generates **65.5%** of total revenue across `5,577` recorded transactions. |

### Prioritized Dark-Store Recommendations
1. **Prioritize Forward-Zone Pick Slots for Top 4 Categories:** Fruits & Vegetables, Snack Foods, Household, and Frozen Foods generate **50.6% ($608.1K)** of total GMV. Positioning these SKUs closest to packing stations directly reduces dark-store pick times.
2. **Expand Low-Fat Assortment in Tier 2 & Tier 3 Hubs:** With **64.6%** of revenue coming from Low Fat variants at identical average basket values (`~$141`), regional procurement should weight replenishment ratios 2:1 toward Low Fat SKUs.
3. **Rationalize Long-Tail SKUs in Small-Footprint Stores:** Bottom categories (Seafood, Breakfast, Starchy Foods) contribute less than **4%** combined revenue—ideal candidates for centralized hub fulfillment rather than local micro-store shelf allocation.

---

## 🗄️ Data Warehouse Design, Grain & Data Dictionary

### Modeling Decisions & Fact Grain
* **Fact Table Grain:** One row in `fact_sales` represents **one SKU-level transaction record at a specific outlet** (`8,523` total rows).
* **Why Star Schema over a Flat Table?** Separating slowly changing outlet metadata (`dim_outlet`) and product metadata (`dim_item`) from high-volume transaction facts (`fact_sales`) eliminates update anomalies, enforces foreign-key integrity, and enables clean single-direction `1:*` filter propagation in Power BI.

### Data Dictionary

| Table | Column | Type | Description & Business Rule |
| :--- | :--- | :--- | :--- |
| **`fact_sales`** | `sales_id` (PK) | `SERIAL` | Surrogate primary key uniquely identifying each transaction row. |
| **`fact_sales`** | `item_identifier` (FK) | `VARCHAR(20)` | Foreign key referencing `dim_item(item_identifier)`. |
| **`fact_sales`** | `outlet_identifier` (FK) | `VARCHAR(20)` | Foreign key referencing `dim_outlet(outlet_identifier)`. |
| **`fact_sales`** | `item_visibility` | `NUMERIC` | Percentage of total display area allocated to the SKU in that store. |
| **`fact_sales`** | `sales` | `NUMERIC(10,2)` | Gross sales value (`$`) recorded for the item transaction. |
| **`fact_sales`** | `rating` | `NUMERIC(3,2)` | Customer satisfaction score (`1.0` to `5.0` scale). |
| **`dim_item`** | `item_identifier` (PK) | `VARCHAR(20)` | Unique product SKU code (`1,559` distinct products). |
| **`dim_item`** | `item_type` | `VARCHAR(50)` | Product category (`16` standardized categories). |
| **`dim_item`** | `item_fat_content` | `VARCHAR(20)` | Standardized during ETL from `LF`/`low fat`/`reg` into `Low Fat` or `Regular`. |
| **`dim_item`** | `item_weight` | `NUMERIC` | Unit weight of the SKU (`NULL` preserved where missing in source logs). |
| **`dim_outlet`** | `outlet_identifier` (PK) | `VARCHAR(20)` | Unique dark-store / outlet identifier (`10` distinct locations). |
| **`dim_outlet`** | `outlet_location_type` | `VARCHAR(20)` | City tier classification (`Tier 1`, `Tier 2`, `Tier 3`). |
| **`dim_outlet`** | `outlet_size` | `VARCHAR(20)` | Store footprint (`Small`, `Medium`, `High`). |
| **`dim_outlet`** | `outlet_type` | `VARCHAR(50)` | Store format (`Supermarket Type1/2/3`, `Grocery Store`). |
| **`dim_outlet`** | `outlet_establishment_year` | `INT` | Year the outlet began operations (`2011`–`2022`). |

---

## 🔍 Advanced Analytical SQL (`sql/03_business_analysis.sql`)

Beyond basic KPI aggregations, the SQL layer includes CTE and Window Function queries for category concentration and tier benchmarking:

```sql
-- Cumulative Pareto (80/20) Revenue Contribution by Category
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
```

---

## 🧮 Semantic Layer (DAX Measures)

Core KPIs in Power BI are engineered as dynamic DAX measures on `fact_sales` rather than static calculated columns:

```dax
Total Sales = SUM('blinkit_dw fact_sales'[sales])

Avg Sales = AVERAGE('blinkit_dw fact_sales'[sales])

No of Items = COUNTROWS('blinkit_dw fact_sales')

Avg Rating = AVERAGE('blinkit_dw fact_sales'[rating])

% of Total Sales = 
DIVIDE(
    [Total Sales],
    CALCULATE([Total Sales], ALL('blinkit_dw fact_sales')),
    0
)
```

---

## ⚠️ Assumptions, Data Hygiene & Limitations

* **Fat Content Normalization:** Raw source logs contained inconsistent casing and abbreviations (`LF`, `low fat`, `reg`). These are deterministically mapped to `Low Fat` and `Regular` during ETL and verified via `pytest` (`test_fat_content_standardization`).
* **Missing `item_weight` Values:** Approximately `17%` of raw rows lack `item_weight`. Rather than imputing synthetic weights that could distort SKU-level physical specifications, `NULL` values are preserved in `dim_item` because weight is non-blocking for GMV, basket size, and rating analysis.
* **Static Snapshot Scope:** The dataset represents a cross-sectional snapshot of `8,523` transactions without daily order timestamps, limiting time-series seasonality analysis to outlet establishment cohorts (`2011`–`2022`).

---

## 📁 Repository Directory Structure

| Path | Component | Description |
| :--- | :--- | :--- |
| `data/raw/blinkit_data.csv` | Raw Dataset | Source Q-commerce retail dataset (`8,523` rows). |
| `sql/01_schema_ddl.sql` | Warehouse DDL | PostgreSQL Star Schema table definitions and constraints. |
| `sql/02_analytics_views.sql` | SQL Views | Pre-aggregated executive views (`vw_kpi_summary`, `vw_category_performance`, `vw_sales_by_outlet`). |
| `sql/03_business_analysis.sql` | Analytical SQL | CTE and Window Function queries (Pareto 80/20, Tier Top-3 rankings, Outlet variance). |
| `scripts/init_db.py` | DB Bootstrap | Idempotent Python script that initializes the `blinkit_dw` database. |
| `scripts/load_blinkit_dw.py` | ETL Pipeline | Cleans raw CSV data, splits into dimensions/facts, and bulk-loads PostgreSQL via SQLAlchemy. |
| `scripts/create_views.py` | View Runner | Executes `02_analytics_views.sql` against `blinkit_dw`. |
| `tests/test_data_quality.py` | Automated Tests | `pytest` suite auditing row counts, SKU cardinality, null constraints, and KPI bounds. |
| `.github/workflows/ci.yml` | CI Pipeline | GitHub Actions workflow running `pytest` verification on every push. |
| `docs/blinkit_dashboard.pbix` | Power BI Report | Interactive Power BI Desktop workbook connected directly to PostgreSQL. |
| `docs/blinkit_dashboard.html` | Web Dashboard | Standalone Blinkit-branded HTML5/Chart.js executive dashboard with Dark/Light mode. |

---

## 🚀 Quickstart: Reproducing the Pipeline Locally

### 1. Install Dependencies
```powershell
py -m pip install pandas sqlalchemy psycopg2-binary pytest
```

### 2. Configure Environment, Run ETL & Verify Data Quality
```powershell
$env:PGPASSWORD = 'YOUR_POSTGRES_PASSWORD'

# 1. Initialize the blinkit_dw database
py scripts\init_db.py

# 2. Run DDL, clean data, and load Star Schema tables
py scripts\load_blinkit_dw.py

# 3. Deploy analytical SQL views
py scripts\create_views.py

# 4. Run automated data quality audit
py -m pytest -v
```

---

## 👤 Author

**Ashutosh Tembhekar**  
*Data Analytics & Forward Deployed Engineering Portfolio*  
Focused on building end-to-end data pipelines, relational data warehouses, and decision-ready BI systems.