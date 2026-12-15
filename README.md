# -E-COMMERECE-PROJECT-WITH-ADVANCED-ANALYSIS
<div align="center">

# E-Commerce Customer & Sales Analytics
**End-to-End Data Pipeline & 3-Page Interactive BI Dashboard**

![Python](https://img.shields.io/badge/Python-Pandas%20%7C%20Mlxtend-3776AB?style=for-the-badge&logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-Views%20%26%20Schema-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-DAX%20%26%20Dashboard-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)

</div>

---

## Project Snapshot (Key Numbers)

<img width="1282" height="762" alt="E-COM CHART-1" src="https://github.com/user-attachments/assets/9c481d22-7911-47f4-b0ac-ca7136083e73" />

<img width="1552" height="797" alt="E-COM CHART-2" src="https://github.com/user-attachments/assets/4dd65382-1f2f-4d93-b6af-4d6f934b7efc" />

<img width="1332" height="822" alt="E-COM CHART-3" src="https://github.com/user-attachments/assets/59067d5d-f797-4f3c-bc55-12ceabb49ca4" />

| Total Customers | Active Buyers | Champion Revenue Share | Max Cross-Sell Lift | Avg. Discount Rate |
| :---: | :---: | :---: | :---: | :---: |
| **10,000** | **7,235** | **66.66%** | **2.57x** | **10.65%** |

---

## End-to-End Project Flow

```mermaid
flowchart LR
    A[Raw CSV Data] -->|Pandas Cleaning| B[(MySQL Warehouse)]
    B -->|ov_summary_order & vw_customer_rfm| C[Python Analytics]
    C -->|RFM, Cohort & Apriori| B
    B -->|Direct Import & DAX| D[3-Page Power BI Dashboard]
```

| Stage | Tool | What Happens Here |
| :--- | :--- | :--- |
| **1. Prep** | `Pandas` | Missing values, duplicates & date standardization across orders and customers |
| **2. Warehouse** | `MySQL` | Normalized tables + production views (`ov_summary_order`, `vw_customer_rfm`) |
| **3. Modeling** | `Python` | RFM scoring, Monthly Cohort matrix & Apriori Market Basket (`mlxtend`) |
| **4. BI & Visuals** | `Power BI` | Dynamic DAX measures, custom page navigation & interactive slicers |

---

## Dashboard Showcase

### 1. Executive Overview — Revenue, Profit & Order Trends
![Executive Overview](images/01_executive_overview.png)
*Tracks top-line Net Sales, Net Profit, Order Volume, AOV, and category/regional performance.*

---

### 2. Customer Intelligence — RFM Pareto & Cohort Retention
![Customer Intelligence](images/02_customer_intelligence.png)
* **80/20 Concentration:** **Champions** drive **66.66%** of total revenue across **7,235** active buyers.
* **Retention Drop:** Month-2 retention averages **12.79%** (stabilizing at **12%–15%**), highlighting a clear 30-day onboarding opportunity.

---

### 3. Market Basket & Cross-Sell — Bundles & Promo Impact
![Market Basket and Cross-Sell](images/03_market_basket.png)
* **Top Bundles (`10 rules, lift > 1.50`):** *Skincare Cleansers → Sunscreens & Serums* (**2.57x lift**), *Laptops → Wireless Peripherals* (**2.25x lift**), *Smartphones → Wireless Earbuds* (**2.18x lift**).
* **Discount Efficiency:** Evaluates **68.12M** in total discounts (**10.65%** avg. rate) across `SAVE10`, `FESTIVE20`, `WELCOME15`, and `FLASH30`.

---

<details>
<summary><b>Click to view Repository Structure & Quick Setup</b></summary>

```text
├── data/               # Cleaned datasets & summary exports
├── notebooks/          # 01_data_cleaning.ipynb & 02_rfm_cohort_market_basket.ipynb
├── sql/                # Schema DDL & analytical views (ov_summary_order, vw_customer_rfm)
├── powerbi/            # Ecommerce_Analytics_Dashboard.pbix
├── images/             # Dashboard screenshots (01, 02, 03)
└── README.md
```

**Run Locally:**
1. Execute `/sql` scripts in MySQL to create tables and analytical views.
2. Run `/notebooks` in Python (`pandas`, `mlxtend`, `sqlalchemy`, `pymysql`) to populate summary tables.
3. Open `.pbix` in **Power BI Desktop** and click **Refresh**.

</details>
