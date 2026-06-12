# Sales Dataset Insights & Dashboard

**Tools:** Python · SQL (SQLite) · Power BI · DAX  
**Dataset:** 5,000 orders | Jan 2023 – Mar 2025 | 8 categories | 5 regions | ₹13.25 Cr revenue

## Objective
Extract revenue trends, top product performance, regional insights, and process inefficiencies from large sales datasets to drive data-backed business decisions and optimise profitability.

## Project Structure
```
sales-insights-dashboard/
├── data/
│   ├── sales_data.csv              # 5,000 orders (24 features)
│   └── monthly_targets.csv         # Revenue targets for actuals vs target comparison
├── sales_insights.ipynb            # Main analysis notebook
├── analysis_queries.sql            # 9 SQL queries (window functions, CTEs, JOINs)
├── generate_data.py                # Data generation script
└── README.md
```

## Key Analyses
| Analysis | SQL / Python Technique |
|---|---|
| Revenue vs target (monthly) | `JOIN` with targets table + achievement % |
| Top products by revenue & margin | `GROUP BY` aggregation on large dataset |
| YoY growth by category | `LAG() OVER (PARTITION BY category)` |
| Regional performance scorecard | Multi-KPI `GROUP BY` aggregation |
| Sales rep ranking | `RANK()` + `NTILE(4)` window functions |
| Discount impact on margin | `GROUP BY discount_pct` comparison |
| YTD cumulative revenue | `SUM() OVER (ROWS BETWEEN UNBOUNDED PRECEDING)` |
| Process inefficiencies (loss leaders) | `HAVING` + multi-condition filter |

## Key Findings
- **Electronics dominates** at 73% of revenue — over-concentration risk identified
- **North region** has highest revenue but also highest return rate (8.9%)
- **25% discount** reduces gross margin by ~18% with minimal incremental volume
- **Books & Toys** have 58–62% margins despite low volume — upsell opportunity
- **Online channel** has most orders, Retail has higher average order value

## Recommendations
- Cap discounts at 15% and replace deep discounts with loyalty points → **+20% margin recovery**
- Bundle Books/Toys with Electronics orders → **+₹50L incremental profit**
- Pre-position Q4 inventory in September to capture festive demand fully

## Setup
```bash
pip install pandas numpy matplotlib seaborn jupyter
jupyter notebook sales_insights.ipynb
```
