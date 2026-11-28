# âš¡ Blinkit Q-Commerce Data Warehouse & Executive Analytics

> **End-to-End Analytics Project | PostgreSQL Â· Python Â· SQL Â· Power BI Â· DAX**

> ðŸŒ **Live Interactive Dashboard:** [Launch Blinkit Executive Dashboard](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html)

---

## ðŸŽ¯ Project Overview

Quick-commerce businesses operate across multiple product categories, outlet formats, and geographic tiers. Understanding sales performance across these dimensions requires more than basic spreadsheet reporting.

This project transforms raw Blinkit retail transaction data into a structured **PostgreSQL Star Schema Data Warehouse**, using a Python-based ETL pipeline and SQL analytical layer. The resulting warehouse supports business analysis through Power BI and a standalone interactive web dashboard.

The project focuses on answering practical business questions:

- Which product categories contribute the most to total sales?
- How does sales performance vary across outlet formats and location tiers?
- What differences exist between Low Fat and Regular product sales?
- How do product mix, average sales, and customer ratings vary across outlets?
- Which categories contribute disproportionately to overall revenue?

### Project Scope

| Component | Implementation |
|---|---|
| Source Data | Blinkit retail transaction dataset |
| Data Processing | Python, Pandas |
| ETL & Database Connectivity | SQLAlchemy |
| Data Warehouse | PostgreSQL |
| Data Modeling | Star Schema |
| Analytical SQL | CTEs, Window Functions, Views |
| BI & Reporting | Power BI, DAX |
| Interactive Dashboard | HTML5, Tailwind CSS, Chart.js |
| Data Quality | Pytest, GitHub Actions |

### Dataset Snapshot

| Metric | Value |
|---|---:|
| Total Records | 8,523 |
| Unique SKUs | 1,559 |
| Outlets | 10 |
| Standardized Product Categories | 16 |
| Warehouse Database | `blinkit_dw` |

---

## ðŸ—ï¸ System Architecture

The project follows a structured data pipeline, from raw CSV ingestion to analytical reporting.

```mermaid
flowchart TD
    A["Raw Blinkit CSV<br/>8,523 Records"] --> B["Python ETL Pipeline"]

    subgraph ETL["Data Processing"]
        B --> C["Data Cleaning"]
        C --> D["Standardization"]
        D --> E["Dimension and Fact Extraction"]
    end

    E --> F[("PostgreSQL Data Warehouse<br/>blinkit_dw")]

    subgraph DW["Star Schema"]
        F --> G["dim_item"]
        F --> H["dim_outlet"]
        F --> I["fact_sales"]

        G --> I
        H --> I
    end

    I --> J["Analytical SQL Views"]
    J --> K["Business Analysis Queries"]

    F --> L["Power BI Semantic Model"]
    J --> M["Interactive Web Dashboard"]
```

### Pipeline Workflow

1. **Ingestion:** Read the raw CSV dataset using Pandas.
2. **Cleaning:** Handle missing values and inconsistent categorical labels.
3. **Transformation:** Standardize product attributes and prepare dimension and fact datasets.
4. **Loading:** Load the transformed datasets into PostgreSQL using SQLAlchemy.
5. **Analysis:** Create reusable SQL views and analytical queries.
6. **Reporting:** Connect the warehouse to Power BI and the standalone web dashboard.
7. **Validation:** Run automated data-quality tests using Pytest.

---

## ðŸ“Š Key Business Findings

The analysis reveals several patterns in the available sales data.

| Metric | Result | Interpretation |
|---|---:|---|
| Total Gross Sales | $1,201,681.48 | Total recorded sales across the dataset |
| Average Sales per Record | $140.99 | Mean sales value at the SKU-level transaction-record grain |
| Total Records | 8,523 | Number of recorded sales line items |
| Unique SKUs | 1,559 | Distinct products represented |
| Average Customer Rating | 3.97 / 5 | Overall average recorded rating |
| Fruits & Vegetables Sales | ~$178K | One of the highest-revenue categories |
| Snack Foods Sales | ~$175K | Another leading revenue category |
| Low Fat Sales Share | 64.6% | Share of recorded sales attributed to Low Fat products |
| Regular Sales Share | 35.4% | Share of recorded sales attributed to Regular products |
| Supermarket Type 1 Sales | ~$787.5K | Largest sales contribution among outlet formats |

### Category Performance

Fruits & Vegetables and Snack Foods are among the leading categories by total sales.

Together, the two categories contribute approximately 30% of recorded sales, highlighting the concentration of revenue within a relatively small number of product categories.

### Outlet Performance

Supermarket Type 1 contributes approximately $787.5K, representing around 65.5% of total recorded sales.

This makes it the largest outlet format in the dataset by sales contribution. However, sales totals should also be considered alongside outlet counts and other operational factors before drawing conclusions about individual outlet productivity.

### Product Fat Content

Low Fat products account for approximately 64.6% of recorded sales, compared with 35.4% for Regular products.

This describes the sales mix in the available dataset. It should not be interpreted as proof of consumer preference across the broader market.

### Customer Ratings

The overall average recorded customer rating is approximately 3.97 out of 5.

Average ratings across outlet formats fall within a relatively narrow range of approximately 3.95â€“3.99.

These figures indicate similar average ratings within this dataset, rather than independently establishing service quality.

---

## ðŸ’¡ Business Recommendations

The following recommendations are analytical opportunities suggested by the observed sales patterns. They are not measured operational outcomes.

### 1. Review Category-Level Inventory Allocation

Fruits & Vegetables, Snack Foods, Household, and Frozen Foods collectively contribute approximately 50.6% of recorded sales.

These categories could be prioritized for further inventory and shelf-space analysis. Actual allocation decisions should also account for stock availability, replenishment frequency, product margins, and storage requirements.

### 2. Evaluate Product Mix Across Outlet Tiers

Low Fat products represent a larger share of recorded sales than Regular products.

Comparing this mix across Tier 1, Tier 2, and Tier 3 outlets could help identify differences in product demand and support more informed assortment planning.

### 3. Investigate Long-Tail Category Performance

Seafood, Breakfast, and Starchy Foods contribute a relatively small combined share of total sales.

Rather than immediately removing these categories, outlet-level demand, product availability, and customer requirements should be evaluated before making assortment decisions.

### 4. Benchmark Outlet Formats

Supermarket Type 1 contributes the largest share of total sales.

Further comparisons using sales per outlet, average sales per record, product mix, and customer ratings can help distinguish differences in scale from differences in performance.

---

## ðŸ—„ï¸ Data Warehouse Design

The warehouse follows a relational Star Schema, separating descriptive product and outlet attributes from transactional sales records.

### Fact Table Grain

One row in `fact_sales` represents one SKU-level sales record associated with a particular outlet.

The fact table contains 8,523 records.

### Star Schema Structure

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

### Why Star Schema?

Separating dimension attributes from transactional facts provides several benefits:

- Reduces unnecessary duplication of descriptive attributes.
- Establishes primary-key and foreign-key relationships.
- Supports structured analytical queries.
- Simplifies Power BI relationships and filter propagation.
- Makes the warehouse easier to extend with additional analytical dimensions.

### Data Dictionary

| Table | Column | Data Type | Description |
|---|---|---|---|
| `fact_sales` | `sales_id` | SERIAL | Unique sales-record identifier |
| `fact_sales` | `item_identifier` | VARCHAR(20) | Product reference |
| `fact_sales` | `outlet_identifier` | VARCHAR(20) | Outlet reference |
| `fact_sales` | `item_visibility` | NUMERIC | Product visibility measure |
| `fact_sales` | `sales` | NUMERIC(10,2) | Recorded sales value |
| `fact_sales` | `rating` | NUMERIC(3,2) | Customer rating |
| `dim_item` | `item_identifier` | VARCHAR(20) | Unique product identifier |
| `dim_item` | `item_type` | VARCHAR(50) | Standardized product category |
| `dim_item` | `item_fat_content` | VARCHAR(20) | Standardized fat-content classification |
| `dim_item` | `item_weight` | NUMERIC | Product weight |
| `dim_outlet` | `outlet_identifier` | VARCHAR(20) | Unique outlet identifier |
| `dim_outlet` | `outlet_location_type` | VARCHAR(20) | Outlet location tier |
| `dim_outlet` | `outlet_size` | VARCHAR(20) | Outlet size classification |
| `dim_outlet` | `outlet_type` | VARCHAR(50) | Outlet format |
| `dim_outlet` | `outlet_establishment_year` | INT | Outlet establishment year |

---

## ðŸ” Analytical SQL

The SQL layer extends beyond basic aggregation by using Common Table Expressions (CTEs), joins, and window functions.

### Example: Category Revenue Contribution and Pareto Analysis

The following query calculates category-level revenue, transaction counts, average ratings, revenue rankings, and cumulative revenue contribution.

```sql
WITH category_sales AS (
    SELECT
        i.item_type,
        COUNT(f.sales_id) AS total_transactions,
        ROUND(SUM(f.sales)::numeric, 2) AS category_revenue,
        ROUND(AVG(f.rating)::numeric, 2) AS avg_rating
    FROM fact_sales f
    JOIN dim_item i
        ON f.item_identifier = i.item_identifier
    GROUP BY i.item_type
)

SELECT
    RANK() OVER (
        ORDER BY category_revenue DESC
    ) AS revenue_rank,

    item_type,
    total_transactions,
    category_revenue,

    ROUND(
        category_revenue /
        SUM(category_revenue) OVER () * 100,
        2
    ) AS pct_share,

    ROUND(
        SUM(category_revenue) OVER (
            ORDER BY category_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) /
        SUM(category_revenue) OVER () * 100,
        2
    ) AS cumulative_pct,

    avg_rating

FROM category_sales
ORDER BY revenue_rank;
```

### Analytical SQL Concepts

| SQL Concept | Application |
|---|---|
| INNER JOIN | Combine fact and dimension tables |
| GROUP BY | Aggregate sales by category and outlet |
| Common Table Expressions | Organize multi-stage analytical queries |
| RANK() | Rank categories by revenue |
| SUM() OVER() | Calculate total and cumulative contributions |
| AVG() | Calculate average ratings and sales values |
| Analytical Views | Provide reusable KPI and performance summaries |

### SQL Views

The project includes reusable analytical views:

- `vw_kpi_summary`
- `vw_category_performance`
- `vw_sales_by_outlet`

These views provide structured outputs for executive reporting and dashboard consumption.

---

## ðŸ§® Power BI Semantic Layer & DAX

The Power BI model uses the PostgreSQL warehouse as its data source.

Core business metrics are implemented as DAX measures, allowing calculations to respond to report filters and slicers.

### Key DAX Measures

**1. Total Sales**

```dax
Total Sales =
SUM('blinkit_dw fact_sales'[sales])
```

**2. Average Sales per Record**

```dax
Avg Sales =
AVERAGE('blinkit_dw fact_sales'[sales])
```

**3. Number of Sales Records**

```dax
No of Items =
COUNTROWS('blinkit_dw fact_sales')
```

**4. Average Customer Rating**

```dax
Avg Rating =
AVERAGE('blinkit_dw fact_sales'[rating])
```

**5. Percentage of Total Sales**

```dax
% of Total Sales =
DIVIDE(
    [Total Sales],
    CALCULATE(
        [Total Sales],
        ALL('blinkit_dw fact_sales')
    ),
    0
)
```

These measures support dynamic reporting across product categories, outlet formats, and location tiers.

---

## ðŸ“ˆ Interactive Executive Dashboard

The project includes a standalone web dashboard designed to make the analytical outputs accessible through an interactive interface.

### Dashboard Features

- Executive KPI cards for Total Sales, Average Sales, Number of Records, and Average Rating.
- Sales distribution by product fat content.
- Category-level sales comparisons.
- Sales analysis by outlet establishment year.
- Outlet-format performance comparison.
- Outlet location tier filtering.
- Outlet size filtering.
- Product category filtering.
- Dark Mode and filter reset controls.

### Technology

| Technology | Purpose |
|---|---|
| HTML5 | Dashboard structure |
| Tailwind CSS | Styling and responsive layout |
| JavaScript | Dashboard interactions |
| Chart.js | Data visualization |

### Live Dashboard

**[Launch Blinkit Executive Dashboard](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html)**

---

## âš ï¸ Data Hygiene, Assumptions & Limitations

Understanding the limitations of the source data is important when interpreting analytical findings.

### 1. Fat Content Standardization

The source data contains inconsistent categorical values, including:

- `LF`
- `low fat`
- `reg`

These are standardized during ETL into:

- `Low Fat`
- `Regular`

The transformation is covered by the automated data-quality test `test_fat_content_standardization`.

### 2. Missing Product Weight

Approximately 17% of raw records contain missing `item_weight` values.

Rather than introducing synthetic product weights, missing values are preserved as `NULL` in the dimension table.

This avoids unsupported imputation for a descriptive product attribute that is not required for the project's primary sales aggregations.

### 3. Static Dataset Snapshot

The dataset contains 8,523 sales records but does not provide daily order timestamps.

Consequently:

- Daily and monthly sales trends cannot be reliably reconstructed.
- Seasonality cannot be established.
- Time-series forecasting is outside the scope of this analysis.
- Outlet establishment year is available as an outlet attribute, not as a transaction date.

### 4. Descriptive, Not Causal

The analysis identifies associations and patterns in the available dataset.

It does not establish that product characteristics, outlet formats, or location tiers independently cause differences in sales or customer ratings.

### 5. Scope of Business Recommendations

Recommendations are derived from descriptive sales patterns. Operational outcomes such as reduced picking time, improved margins, lower inventory costs, or increased customer retention have not been measured in this project.

---

## ðŸ§ª Data Quality & Automated Testing

The repository includes automated tests using Pytest.

The tests are intended to validate key data-quality expectations, including:

- Expected sales-record counts.
- SKU cardinality.
- Null-value constraints.
- KPI value bounds.
- Fat-content standardization.

A GitHub Actions workflow is included to run the test suite on repository updates.

---

## ðŸ“ Repository Structure

The repository is organized into dedicated directories for data, ETL scripts, SQL analysis, automated testing, dashboards, and CI workflows.

```mermaid
flowchart TD
    A["blinkit-qcommerce-dw/"]

    A --> B[".github/"]
    B --> B1["workflows/"]
    B1 --> B2["ci.yml"]

    A --> C["data/"]
    C --> C1["raw/"]
    C1 --> C2["blinkit_data.csv"]

    A --> D["docs/"]
    D --> D1["blinkit_dashboard.pbix"]
    D --> D2["blinkit_dashboard.html"]
    D --> D3["index.html"]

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

    A --> H[".gitignore"]
    A --> I["README.md"]
```

### Key Files

| File | Description |
|---|---|
| `scripts/init_db.py` | Initializes the PostgreSQL database |
| `scripts/load_blinkit_dw.py` | Cleans, transforms, and loads warehouse tables |
| `scripts/create_views.py` | Deploys analytical SQL views |
| `sql/01_schema_ddl.sql` | Defines the warehouse schema and constraints |
| `sql/02_analytics_views.sql` | Defines reusable analytical views |
| `sql/03_business_analysis.sql` | Contains analytical SQL queries |
| `tests/test_data_quality.py` | Automated data-quality tests |
| `.github/workflows/ci.yml` | GitHub Actions CI workflow |
| `docs/blinkit_dashboard.pbix` | Power BI report |
| `docs/blinkit_dashboard.html` | Standalone interactive web dashboard |
| `docs/index.html` | GitHub Pages entry point for the live web dashboard |
---

## ðŸš€ Quickstart: Run the Project Locally

### Prerequisites

- Python 3.9 or later.
- PostgreSQL installed and running.
- Git.
- Power BI Desktop (optional, for the `.pbix` report).

### 1. Clone the Repository

```bash
git clone https://github.com/AshutoshTembhekar/blinkit-qcommerce-dw.git

cd blinkit-qcommerce-dw
```

### 2. Install Python Dependencies

```bash
py -m pip install pandas sqlalchemy psycopg2-binary pytest
```

### 3. Configure PostgreSQL

Create or configure your PostgreSQL user and password.

Set the password environment variable in PowerShell:

```powershell
$env:PGPASSWORD = "YOUR_POSTGRES_PASSWORD"
```

Ensure the database connection settings expected by the Python scripts match your local PostgreSQL configuration.

### 4. Initialize the Database

```powershell
py scripts\init_db.py
```

### 5. Run the ETL Pipeline

```powershell
py scripts\load_blinkit_dw.py
```

This step prepares the dimension and fact datasets and loads them into PostgreSQL.

### 6. Create Analytical SQL Views

```powershell
py scripts\create_views.py
```

### 7. Run Data Quality Tests

```powershell
py -m pytest -v
```

### 8. Explore the Dashboards

- Open `docs/blinkit_dashboard.pbix` using Power BI Desktop.
- Visit the [Live Blinkit Executive Dashboard](https://ashutoshtembhekar.github.io/blinkit-qcommerce-dw/blinkit_dashboard.html).

---

## ðŸ”® Potential Extensions

The current project provides a foundation for further analytical development.

Potential improvements include:

- Adding a transaction-date dimension if timestamped source data becomes available.
- Introducing additional product and outlet dimensions.
- Building outlet-level product assortment comparisons.
- Adding inventory and stock-availability data for deeper operational analysis.
- Extending the warehouse with historical snapshots.
- Developing automated data-quality reporting.
- Exploring incremental ETL and scheduled refresh workflows.

These are potential extensions, not features currently claimed as implemented.

---

## ðŸ‘¤ Author

**Ashutosh Tembhekar**

Data Analytics & Forward Deployed Engineering Portfolio

Focused on building analytical data pipelines, relational data warehouses, and decision-ready business intelligence systems.

**Technologies:** Python Â· PostgreSQL Â· SQL Â· Pandas Â· SQLAlchemy Â· Power BI Â· DAX Â· Chart.js

[GitHub Profile](https://github.com/AshutoshTembhekar) | [LinkedIn](https://www.linkedin.com/in/ashutoshtembhekar/)

---

*This project was developed as a practical demonstration of data engineering fundamentals, analytical SQL, dimensional modeling, and business intelligence development using a quick-commerce retail dataset.*