# ⚡ Blinkit Q-Commerce Data Warehouse & Executive Analytics (`blinkit-qcommerce-dw`)

![Python](https://img.shields.io/badge/Python-3.12-3776AB?style=for-the-badge&logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-Star%20Schema-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%26%20BI-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![SQLAlchemy](https://img.shields.io/badge/SQLAlchemy-ETL%20Pipeline-D71F00?style=for-the-badge)

---

## 🎯 Executive Narrative: Why This Project Exists

Quick-Commerce (Q-Commerce) operates on razor-thin margins and 10-minute delivery SLAs. At that speed, **flat CSV reporting breaks down**—category managers, dark-store operators, and regional leads cannot rely on ad-hoc spreadsheets to answer critical unit-economics questions:

* *Which product categories drive disproportionate gross merchandise value (GMV) versus shelf-space clutter?*
* *How do Tier 1, Tier 2, and Tier 3 dark stores differ in basket value, SKU mix, and customer satisfaction?*
* *Are health-conscious ("Low Fat") SKUs outperforming legacy ("Regular") staples across different outlet footprints?*

**`blinkit-qcommerce-dw`** solves this by re-architecting raw retail transaction logs (**8,523 line items** across **1,559 unique SKUs** and **10 outlets**) into an end-to-end **PostgreSQL Star Schema Data Warehouse**, powered by an automated **Python ETL pipeline** and surfaced through **dual Business Intelligence layers**: a live **Power BI Desktop** semantic model and a standalone **Blinkit-branded Web Executive Dashboard**.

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
        F1 --> V1["Analytical SQL Views\n(vw_kpi_summary,\nvw_category_performance,\nvw_sales_by_outlet)"]
    end

    C --> PBI["Power BI Desktop\n(Star Schema + DAX)"]
    V1 --> WEB["Interactive Web Dashboard\n(HTML5 / Tailwind / Chart.js)"]
```

---

## 📊 Key Business Findings & KPI Snapshot

| Metric | Value | Analytical Takeaway |
| :--- | :---: | :--- |
| **Total Gross Sales** | **$1.20M** (`$1,201,681.48`) | Concentrated heavily in daily essentials and impulse categories. |
| **Average Sales / Item** | **$140.99** | Consistent unit pricing across Tier 1–3 locations, proving demand volume—not price inflation—drives outlet revenue. |
| **Total Line Items** | **8,523** (`1,559` Unique SKUs) | High SKU reuse across outlet formats enables centralized procurement. |
| **Average Customer Rating** | **3.97 / 5.00** | Stable service quality across all 4 outlet formats (`3.95` to `3.99`). |
| **Top Revenue Categories** | **Fruits & Veg ($178K)**, **Snacks ($175K)** | Top 2 categories alone account for nearly **30%** of total platform GMV. |
| **Health vs. Regular Mix** | **64.6% Low Fat** vs. **35.4% Regular** | Clear consumer preference toward low-fat variants across both urban and emerging tiers. |
| **Dominant Outlet Format** | **Supermarket Type 1 ($787.5K)** | Generates **65.5%** of total revenue across `5,577` recorded transactions. |

---

## 🗄️ Data Warehouse Design (Star Schema)

Rather than loading a denormalized flat table into Power BI, the warehouse enforces referential integrity and optimizes analytical query performance via a **3-table Star Schema**:

* **`dim_outlet`**: Stores outlet-level attributes (`outlet_identifier`, `outlet_establishment_year`, `outlet_location_type`, `outlet_size`, `outlet_type`).
* **`dim_item`**: Stores deduplicated product metadata (`item_identifier`, `item_type`, `item_fat_content`, `item_weight`).
* **`fact_sales`**: Stores quantitative transaction metrics (`sales_id`, `item_identifier`, `outlet_identifier`, `item_visibility`, `sales`, `rating`) linked via `1:*` foreign keys.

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

## 📁 Repository Directory Structure

| Path | Component | Description |
| :--- | :--- | :--- |
| `data/raw/blinkit_data.csv` | Raw Dataset | Source Q-commerce retail dataset (`8,523` rows). |
| `sql/01_schema_ddl.sql` | Warehouse DDL | PostgreSQL Star Schema table definitions and constraints. |
| `sql/02_analytics_views.sql` | SQL Views | Pre-aggregated executive views (`vw_kpi_summary`, `vw_category_performance`, `vw_sales_by_outlet`). |
| `scripts/init_db.py` | DB Bootstrap | Idempotent Python script that initializes the `blinkit_dw` database. |
| `scripts/load_blinkit_dw.py` | ETL Pipeline | Cleans raw CSV data, splits into dimensions/facts, and bulk-loads PostgreSQL via SQLAlchemy. |
| `scripts/create_views.py` | View Runner | Executes `02_analytics_views.sql` against `blinkit_dw`. |
| `docs/blinkit_dashboard.pbix` | Power BI Report | Interactive Power BI Desktop workbook connected directly to PostgreSQL. |
| `docs/blinkit_dashboard.html` | Web Dashboard | Standalone Blinkit-branded HTML5/Chart.js executive dashboard with Dark/Light mode. |

---

## 🚀 Quickstart: Reproducing the Pipeline Locally

### 1. Prerequisites
* **Python 3.12+** (`pandas`, `sqlalchemy`, `psycopg2-binary`)
* **PostgreSQL Server** running locally on port `5432`
* **Power BI Desktop** (optional, for `.pbix` exploration)

### 2. Install Dependencies
```powershell
py -m pip install pandas sqlalchemy psycopg2-binary
```

### 3. Configure Environment & Run ETL
Set your PostgreSQL password as an environment variable (never hardcoded in source control) and execute the pipeline:

```powershell
$env:PGPASSWORD = 'YOUR_POSTGRES_PASSWORD'

# 1. Initialize the blinkit_dw database
py scripts\init_db.py

# 2. Run DDL, clean data, and load Star Schema tables
py scripts\load_blinkit_dw.py

# 3. Deploy analytical SQL views
py scripts\create_views.py
```

### 4. Launch the Dashboards
* **Power BI Desktop:** Open `docs/blinkit_dashboard.pbix` and click **Refresh** to pull live from `localhost:5432/blinkit_dw`.
* **Web Dashboard:** Double-click `docs/blinkit_dashboard.html` to launch the interactive Blinkit-branded dashboard in any browser.

---

## 👤 Author

**Ashutosh Tembhekar**  
*Data Analytics & Forward Deployed Engineering Portfolio*  
Focused on building end-to-end data pipelines, relational data warehouses, and decision-ready BI systems.