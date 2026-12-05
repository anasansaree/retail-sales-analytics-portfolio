# Retail Sales & Customer Analysis

An end-to-end data analytics project: messy raw data is cleaned with Python, stored in PostgreSQL, analyzed with SQL, and visualized in Power BI.

> **Note:** The business and the data are fictional. The data is synthetic and was created for practice.

## Business Problem

An Indian online store sells five product categories in 12 cities. Its data is messy, so the management cannot clearly see sales, profit or customer behaviour. This project cleans the data and answers 15 business questions.

## Tools Used

| Tool | Purpose |
|---|---|
| Python, Pandas, Jupyter | Data audit and cleaning |
| PostgreSQL | Database and SQL analysis |
| Power BI | Dashboard |

## Project Workflow

Raw CSV files → Audit → Cleaning → Validation → PostgreSQL → SQL analysis → Power BI dashboard

## Dataset

The data covers January 2024 to December 2025.

| Table | Raw rows | Clean rows | Description |
|---|---|---|---|
| customers | 2,060 | 2,000 | Customer details, city and segment |
| products | 125 | 120 | Product name, category, price and cost |
| orders | 9,150 | 9,000 | Order date, delivery date, status, payment mode and discount |
| order_items | 16,503 | 16,253 | Products and quantity in each order |

**Table relationships**
- One customer can have many orders.
- One order can have many order items.
- One product can appear in many order items.

## Data Cleaning

| Problem | Solution |
|---|---|
| Duplicate rows | Removed |
| Extra spaces and mixed letter case | Trimmed and standardized |
| Different names for the same value (Bombay and Mumbai, CC and Credit Card) | Replaced with one standard name |
| Missing state | Filled using the city |
| Missing gender or customer segment | Filled with "Unknown" |
| Missing email | Left empty |
| Prices stored as text (such as ₹1,200) | Converted to numbers |
| Missing cost price | Estimated using the median cost ratio of the category |
| Blank discount | Set to 0 (assumption) |
| Negative quantity | Made positive (assumed to be a sign error) |
| Missing item price | Taken from the products table |

An empty delivery date is kept when there is no delivery to record, for example for a cancelled order.

## Business Rules

- **Revenue** = quantity × unit price × (1 − discount % / 100), for delivered orders only
- **Profit** = revenue − (quantity × cost price)
- **Average order value** = revenue / number of delivered orders
- **Repeat customer** = a customer with 2 or more delivered orders
- **Return rate** = returned orders / (delivered + returned orders)
- **Cancel rate** = cancelled orders / all orders

## Business Questions

1. What are the total revenue, total profit, delivered orders and average order value?
2. How did revenue change month by month?
3. What is the year-over-year revenue growth from 2024 to 2025?
4. Which categories generate the most revenue and what is their profit margin?
5. What are the top 10 products by revenue?
6. Which are the top 3 products by revenue within each category?
7. Which states and cities bring the most revenue?
8. Who are the top 10 customers by lifetime revenue?
9. What percentage of buying customers are repeat customers?
10. How do customer segments compare on revenue and average order value?
11. Which payment modes are most used, and what is the cancellation rate of each?
12. What is the return rate by category?
13. What is the average delivery time in days, by state?
14. How does the discount level affect order value and profit margin?
15. Which customers have not placed a delivered order in the last 180 days of the data?

SQL concepts used: joins, aggregations, views, CTEs, window functions (`LAG`, `DENSE_RANK`) and `FILTER`.

## Key Results

| Metric | Value |
|---|---|
| Total revenue | ₹3.59 crore |
| Total profit | ₹1.22 crore |
| Delivered orders | 7,688 |
| Average order value | ₹4,676 |
| Revenue growth (2025 vs 2024) | 25.35% |
| Repeat customer rate | 80.95% |

## Key Insights

- Revenue rises sharply in October and November in both years.
- Electronics earns the most revenue but has the lowest profit margin (23.42%).
- Beauty has the highest profit margin (52.86%).
- One product, Speaker Plus, earns about ₹43.95 lakh, so revenue depends heavily on it.
- Orders with a 20% discount have a 22.69% margin, compared with 38.05% without a discount.
- Return rates are similar across categories (7.05% to 7.75%).

## Recommendations

- Test whether smaller discounts can protect profit without losing sales.
- Promote high-margin categories such as Beauty and Fashion.
- Run a campaign to bring back valuable customers who have been inactive for more than 180 days.

## Power BI Dashboard

The dashboard has three pages, each with Year, Category and State filters.

| Page | What it shows |
|---|---|
| Sales Overview | Revenue, profit, orders, monthly trend, category, state and payment mode |
| Product Performance | Product ranking, category scorecard, margin by discount, return rate |
| Customers and Operations | Top customers, repeat rate, cancel rate, delivery days, city and segment |

## Folder Structure

```
├── README.md
├── BRD.md                 Business requirements
├── INSIGHTS.md            Summary of findings
├── data/
│   ├── raw/               Messy data
│   └── cleaned/           Clean data
├── notebooks/             Audit and cleaning notebook
├── reports/               Audit reports before and after cleaning
├── sql/                   Table schema and business queries
└── powerbi/               Power BI project files
```

## How to Run

1. **Create the database** in pgAdmin 4:
   ```sql
   CREATE DATABASE ecommerce_db;
   ```
2. **Install the libraries:**
   ```bash
   pip install jupyter pandas sqlalchemy psycopg2-binary
   ```
3. **Run the notebook** `notebooks/audit_and_cleaning.ipynb` from top to bottom. It asks for your PostgreSQL password, cleans the data and loads it into the database. Running it again replaces the four tables.
4. **Run the SQL file** `sql/02_business_questions.sql` in pgAdmin 4. Run the `CREATE VIEW` statement first, then each query.
5. **Open the dashboard:** open `powerbi/ECommerce.pbip` in the latest Power BI Desktop and click **Refresh**. If it does not open, enable the Power BI Project (`.pbip`), TMDL and PBIR options under *Preview features*, if they are listed. If your server or database name is different, change it under *Transform data → Edit parameters*.

## Author

**Md Anas Ansari**
[LinkedIn](https://www.linkedin.com/in/anas-ansari-695b10293/) | [GitHub](https://github.com/anasansaree)
