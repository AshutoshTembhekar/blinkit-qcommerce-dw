# ⚡ Retail Sales Data Warehouse & Executive Dashboard

**PostgreSQL · Python · SQL · Power BI · DAX · Chart.js**

[![CI](https://github.com/AshutoshTembhekar/blinkit-qcommerce-dw/actions/workflows/ci.yml/badge.svg)](https://github.com/AshutoshTembhekar/blinkit-qcommerce-dw/actions)
[🌐 **Live Dashboard**](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html)

[![Executive Sales Dashboard preview: KPI cards, sales by fat content and category, outlet-type performance](docs/images/dashboard_preview.png)](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html)

*Click the preview to open the live, interactive dashboard.*

An end-to-end analytics project: a raw CSV of grocery retail sales is cleaned with Python, loaded into a **PostgreSQL star schema**, analysed with **CTEs and window functions**, and reported through **Power BI** and a standalone **web dashboard**.

> **Dataset:** Blinkit Grocery sales data (8,523 rows, 1,559 products, 10 outlets), obtained from <!-- TODO: add the exact source, e.g. the Kaggle dataset URL --> [source link]. It is a static snapshot with no order timestamps, so the analysis is about **product and outlet mix, not time trends**.

---

## 🔑 Headline Findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **Revenue is concentrated in a few categories** | Fruits & Vegetables (~$178K) and Snack Foods (~$175K) make up ~30% of sales; the top 4 categories (adding Household and Frozen Foods) make up 50.6% |
| 2 | **One outlet format drives most sales** | Supermarket Type 1 contributes ~$787.5K, or 65.5% of $1.20M total |
| 3 | **Type 1's lead comes from volume, not higher sales per record** | Average sales per record is almost identical across formats (Supermarket Type 1 $141.21, Grocery Store $140.29, Supermarket Type 2 $141.68), but Type 1 holds 5,577 of 8,523 records (65.4%) |
| 4 | **Ratings barely vary by outlet format** | Average rating is 3.97 / 5, with formats within 3.95–3.99 |

<!-- TODO: the dashboard screenshot shows Avg Rating 3.96 but this README says 3.97. Check AVG(rating) in SQL and make the dashboard, README and Power BI agree. -->

| KPI | Value |
|---|---:|
| Total sales | $1,201,681.48 |
| Average sales per record | $140.99 |
| Records / unique SKUs / outlets | 8,523 / 1,559 / 10 |
| Standardised product categories | 16 |

---

## 💡 Recommendations

1. **Start the assortment and shelf-space review with the top 4 categories.** They produce 50.6% of sales, so small availability gains there matter most.
2. **Judge outlet formats by sales per outlet, not total sales.** Type 1's 65.5% share reflects its outlet count as much as its productivity (see Query B).
3. **Review long-tail categories (Seafood, Breakfast, Starchy Foods) before delisting.** Their combined share is small, but outlet-level demand data is needed first.
4. **Compare the Low Fat / Regular mix across Tier 1–3 outlets** (Low Fat accounts for 64.6% of sales overall) to guide assortment by location.

*Scope: these come from descriptive sales patterns. Margins, costs and operational outcomes are not in the data.*

---

## 🏗️ Architecture

```mermaid
flowchart LR
    A["Raw CSV<br/>8,523 rows"] --> B["Python ETL<br/>clean · standardise"]
    B --> C[("PostgreSQL<br/>blinkit_dw")]
    C --> D["SQL views"]
    C --> E["Power BI model + DAX"]
    D --> F["Web dashboard<br/>Chart.js"]
```

**Pipeline:** ingest with Pandas → clean and standardise → build dimension and fact tables → load with SQLAlchemy → create SQL views → report → validate with Pytest.

<!-- TODO: state how the web dashboard gets its numbers (e.g. exported from the SQL views to JSON by a script, or hardcoded). A static GitHub Pages page cannot query PostgreSQL directly. -->
**Dashboard data flow:** the dashboard is a static page. Its figures are [exported from the SQL views / embedded at build time].

### Star schema

```mermaid
erDiagram
    DIM_ITEM ||--o{ FACT_SALES : describes
    DIM_OUTLET ||--o{ FACT_SALES : records

    DIM_ITEM {
        varchar item_identifier PK
        varchar item_type
        varchar item_fat_content
        numeric item_weight
    }
    DIM_OUTLET {
        varchar outlet_identifier PK
        varchar outlet_location_type
        varchar outlet_size
        varchar outlet_type
        int outlet_establishment_year
    }
    FACT_SALES {
        serial sales_id PK
        varchar item_identifier FK
        varchar outlet_identifier FK
        numeric item_visibility
        numeric sales
        numeric rating
    }
```

**Grain:** one row in `fact_sales` = one product's sales record at one outlet (8,523 rows).

<details>
<summary>Data dictionary</summary>

| Table | Column | Type | Description |
|---|---|---|---|
| `fact_sales` | `sales_id` | SERIAL | Unique record ID |
| `fact_sales` | `item_identifier` | VARCHAR(20) | Product reference |
| `fact_sales` | `outlet_identifier` | VARCHAR(20) | Outlet reference |
| `fact_sales` | `item_visibility` | NUMERIC | Share of display area given to the product |
| `fact_sales` | `sales` | NUMERIC(10,2) | Recorded sales value |
| `fact_sales` | `rating` | NUMERIC(3,2) | Customer rating |
| `dim_item` | `item_type` | VARCHAR(50) | Standardised product category |
| `dim_item` | `item_fat_content` | VARCHAR(20) | `Low Fat` or `Regular` |
| `dim_item` | `item_weight` | NUMERIC | Product weight (NULL if missing) |
| `dim_outlet` | `outlet_location_type` | VARCHAR(20) | Location tier (1–3) |
| `dim_outlet` | `outlet_size` | VARCHAR(20) | Size class |
| `dim_outlet` | `outlet_type` | VARCHAR(50) | Outlet format |
| `dim_outlet` | `outlet_establishment_year` | INT | Year established |

</details>

---

## 🔍 Analytical SQL

**Query A: Category revenue, share and cumulative (Pareto) contribution**

```sql
WITH category_sales AS (
    SELECT i.item_type,
           COUNT(f.sales_id)                 AS total_transactions,
           ROUND(SUM(f.sales)::numeric, 2)   AS category_revenue,
           ROUND(AVG(f.rating)::numeric, 2)  AS avg_rating
    FROM fact_sales f
    JOIN dim_item i ON f.item_identifier = i.item_identifier
    GROUP BY i.item_type
)
SELECT RANK() OVER (ORDER BY category_revenue DESC) AS revenue_rank,
       item_type,
       total_transactions,
       category_revenue,
       ROUND(category_revenue / SUM(category_revenue) OVER () * 100, 2) AS pct_share,
       ROUND(SUM(category_revenue) OVER (
                 ORDER BY category_revenue DESC
                 ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(category_revenue) OVER () * 100, 2)                 AS cumulative_pct,
       avg_rating
FROM category_sales
ORDER BY revenue_rank;
```

**Query B: Sales per outlet by format (normalises for outlet count)**

```sql
SELECT o.outlet_type,
       COUNT(DISTINCT o.outlet_identifier)                       AS outlets,
       ROUND(SUM(f.sales)::numeric, 2)                           AS total_sales,
       ROUND(SUM(f.sales)::numeric
             / COUNT(DISTINCT o.outlet_identifier), 2)           AS sales_per_outlet
FROM fact_sales f
JOIN dim_outlet o ON f.outlet_identifier = o.outlet_identifier
GROUP BY o.outlet_type
ORDER BY sales_per_outlet DESC;
```

**Query C: Does shelf visibility relate to sales?**

```sql
SELECT ROUND(CORR(item_visibility, sales)::numeric, 3) AS corr_visibility_sales
FROM fact_sales
WHERE item_visibility > 0;   -- zeros are treated as missing values
```

<!-- TODO: run B and C, then paste the results as small tables here and update Headline Finding #3 -->

**Reusable views:** `vw_kpi_summary` · `vw_category_performance` · `vw_sales_by_outlet`

---

## 🧮 Power BI & DAX

The Power BI model reads from the PostgreSQL warehouse. Key measures:

```dax
Total Sales   = SUM('fact_sales'[sales])
Avg Sales     = AVERAGE('fact_sales'[sales])
No of Items   = COUNTROWS('fact_sales')
Avg Rating    = AVERAGE('fact_sales'[rating])

-- ALLSELECTED keeps the denominator aligned with the user's slicers
-- and works when the visual is split by columns from dimension tables.
% of Total Sales =
DIVIDE(
    [Total Sales],
    CALCULATE([Total Sales], ALLSELECTED()),
    0
)
```

<!-- TODO: rename the Power BI tables from 'blinkit_dw fact_sales' to 'fact_sales' etc. so the measures above match your .pbix -->

---

## 📈 Interactive Dashboard

**[Launch the dashboard](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html)** (HTML5, Tailwind CSS, Chart.js)

- KPI cards: Total Sales, Average Sales, Records, Average Rating
- Sales by fat content, category, outlet format and establishment year
- Filters for location tier, outlet size and category; dark mode and reset

---

## ⚠️ Data Quality, Assumptions & Limitations

- **Standardised labels:** `LF`, `low fat` → `Low Fat`; `reg` → `Regular` (covered by `test_fat_content_standardization`).
- **Missing weight:** about 17% of rows have no `item_weight`. These stay `NULL` rather than being imputed, since weight is not used in the core sales metrics.
- **No timestamps:** there are no order dates, so trends, seasonality and forecasting are out of scope. Establishment year is an outlet attribute, not a transaction date.
- **Descriptive, not causal:** the findings show patterns in this dataset; they do not prove why differences exist.

<!-- TODO: verify these three and document the result here before publishing:
  1. Do non-food categories (Household, Health & Hygiene) carry Low Fat / Regular labels? If so, add a "Non-Edible" class, and recompute the 64.6% Low Fat share on food items only.
  2. item_visibility contains zeros that look like missing values: how are they handled?
  3. outlet_size has missing values in the raw data: how are they handled? -->

---

## 🧪 Automated Testing

Pytest checks record counts, SKU cardinality, null constraints, KPI bounds and fat-content standardisation. GitHub Actions runs the suite on every push.

---

## 📁 Repository Structure

```mermaid
flowchart TD
    A["blinkit-qcommerce-dw/"]
 
    A --> B[".github/workflows/"]
    B --> B1["ci.yml"]
 
    A --> C["data/raw/"]
    C --> C1["blinkit_data.csv"]
 
    A --> D["docs/"]
    D --> D1["blinkit_dashboard.html"]
    D --> D2["blinkit_dashboard.pbix"]
    D --> D3["images/dashboard_preview.png"]
 
    A --> E["scripts/"]
    E --> E1["init_db.py"]
    E --> E2["load_blinkit_dw.py"]
    E --> E3["create_views.py"]
 
    A --> F["sql/"]
    F --> F1["01_schema_ddl.sql"]
    F --> F2["02_analytics_views.sql"]
    F --> F3["03_business_analysis.sql"]
 
    A --> G["tests/"]
    G --> G1["test_data_quality.py"]
 
    A --> H["requirements.txt"]
    A --> I["docker-compose.yml"]
    A --> J[".gitignore"]
    A --> K["README.md"]
```

---

## 🚀 Quickstart

**Prerequisites:** Python 3.9+, Git, and PostgreSQL (local install, or Docker below). Power BI Desktop is optional, for the `.pbix`.

```bash
git clone https://github.com/AshutoshTembhekar/blinkit-qcommerce-dw.git
cd blinkit-qcommerce-dw
pip install -r requirements.txt
```

**Start PostgreSQL** (skip if you already run it locally):

```bash
docker compose up -d
```

**Set the database password** (must match your PostgreSQL user):

```bash
# macOS / Linux
export PGPASSWORD="your_password"

# Windows PowerShell
$env:PGPASSWORD = "your_password"
```

**Run the pipeline** (use `py` instead of `python` on Windows):

```bash
python scripts/init_db.py          # 1. create the database
python scripts/load_blinkit_dw.py  # 2. clean and load the warehouse
python scripts/create_views.py     # 3. create SQL views
python -m pytest -v                # 4. run data-quality tests
```

Then open `docs/blinkit_dashboard.pbix` in Power BI Desktop, or use the live dashboard above.

---

## 🔮 Possible Extensions

- Add a date dimension if timestamped data becomes available
- Add inventory and stock-availability data for operational analysis
- Incremental ETL with scheduled refresh
- Automated data-quality reports

---

## 👤 Author

**Ashutosh Tembhekar**: Data Analytics Portfolio

Building analytical data pipelines, relational warehouses and decision-ready BI.

[GitHub](https://github.com/AshutoshTembhekar) | [LinkedIn](https://www.linkedin.com/in/ashutoshtembhekar/)