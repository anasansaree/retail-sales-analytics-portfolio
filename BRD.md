# Business Requirements Document: E-Commerce Sales & Customer Analytics

## 1. Background
Ek Indian online store 5 categories (Electronics, Fashion, Home & Kitchen, Beauty, Books) 12 cities mein bechta hai. Data alag-alag jagah se aata hai aur ganda hai, isliye management ko sales, profit aur customers ki saaf picture nahi milti. (Fictional business, synthetic data.)

## 2. Objectives
1. Raw data ko audit aur clean karke PostgreSQL mein rakhna.
2. Neeche diye business questions ke jawab SQL se dena.
3. Management ke liye interactive Power BI dashboard banana.

## 3. Scope
- **Period:** January 2024 to December 2025
- **Out of scope:** forecasting, marketing spend, inventory, shipping cost, tax

## 4. Data Dictionary
| Table | Grain | Columns |
|---|---|---|
| customers | one row per customer | customer_id (PK), name, email, gender, city, state, signup_date, customer_segment |
| products | one row per product | product_id (PK), product_name, category, unit_price, cost_price |
| orders | one row per order | order_id (PK), customer_id (FK), order_date, delivery_date, order_status, payment_mode, discount_pct |
| order_items | one row per product in an order | order_item_id (PK), order_id (FK), product_id (FK), quantity, unit_price |

## 5. Business Rules
- Revenue = quantity × unit_price × (1 − discount_pct / 100), only for **Delivered** orders.
- Profit = Revenue − (quantity × cost_price).
- Average order value = Revenue / delivered orders.
- Repeat customer = 2 or more delivered orders.
- Return rate = returned / (delivered + returned). Cancel rate = cancelled / all orders.
- Cleaning assumptions: blank discount = 0; negative quantity = sign error; missing cost_price is estimated from the category median cost ratio.

## 6. Business Questions
1. What are the total revenue, total profit, delivered orders and average order value?
2. How did revenue change month by month (month-over-month growth %)?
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

## 7. Dashboard Requirements
| Page | Content |
|---|---|
| Sales Overview | Revenue, Profit, Orders, AOV cards; monthly trend; category, payment mode, state charts |
| Product Performance | Units, margin, return rate, YoY cards; product ranking; category scorecard; discount vs margin |
| Customers and Operations | Buyers, repeat rate, cancel rate, delivery days cards; top customers; city, segment, cancellation charts |

Har page par **Year, Category, State** slicers.

## 8. Success Criteria
- Primary keys unique, foreign keys valid, category values standard.
- Dashboard ke totals SQL results se match karein.
