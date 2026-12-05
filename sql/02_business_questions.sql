-- Revenue rule (BRD): sirf 'Delivered' orders; revenue = quantity * unit_price * (1 - discount_pct/100)

CREATE OR REPLACE VIEW v_sales AS
SELECT o.order_id, o.customer_id, o.order_date, o.payment_mode, o.discount_pct,
       p.product_id, p.product_name, p.category, i.quantity,
       i.quantity * i.unit_price * (1 - o.discount_pct / 100.0) AS revenue,
       i.quantity * i.unit_price * (1 - o.discount_pct / 100.0) - i.quantity * p.cost_price AS profit
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN products p    ON p.product_id = i.product_id
WHERE o.order_status = 'Delivered';

-- Q1. What are the total revenue, total profit, delivered orders and average order value?
SELECT ROUND(SUM(revenue), 2) AS total_revenue,
       ROUND(SUM(profit), 2) AS total_profit,
       COUNT(DISTINCT order_id) AS delivered_orders,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS avg_order_value
FROM v_sales;

-- Q2. How did revenue change month by month (month-over-month growth %)?
WITH m AS (
    SELECT DATE_TRUNC('month', order_date)::date AS month, SUM(revenue) AS revenue
    FROM v_sales GROUP BY 1
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month), 2) AS mom_growth_pct
FROM m ORDER BY month;

-- Q3. What is the year-over-year revenue growth from 2024 to 2025?
WITH y AS (
    SELECT SUM(revenue) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2024) AS rev_2024,
           SUM(revenue) FILTER (WHERE EXTRACT(YEAR FROM order_date) = 2025) AS rev_2025
    FROM v_sales
)
SELECT ROUND(rev_2024, 2) AS rev_2024, ROUND(rev_2025, 2) AS rev_2025,
       ROUND(100 * (rev_2025 - rev_2024) / rev_2024, 2) AS yoy_growth_pct
FROM y;

-- Q4. Which categories generate the most revenue and what is their profit margin?
SELECT category, ROUND(SUM(revenue), 2) AS revenue, ROUND(SUM(profit), 2) AS profit,
       ROUND(100 * SUM(profit) / SUM(revenue), 2) AS margin_pct
FROM v_sales GROUP BY category ORDER BY revenue DESC;

-- Q5. What are the top 10 products by revenue?
SELECT product_id, product_name, category, SUM(quantity) AS units, ROUND(SUM(revenue), 2) AS revenue
FROM v_sales GROUP BY product_id, product_name, category
ORDER BY revenue DESC LIMIT 10;

-- Q6. Which are the top 3 products by revenue within each category?
WITH r AS (
    SELECT category, product_name, SUM(revenue) AS revenue,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY SUM(revenue) DESC) AS rnk
    FROM v_sales GROUP BY category, product_name
)
SELECT category, rnk, product_name, ROUND(revenue, 2) AS revenue
FROM r WHERE rnk <= 3 ORDER BY category, rnk;

-- Q7. Which states and cities bring the most revenue?
SELECT c.state, c.city, COUNT(DISTINCT s.order_id) AS orders, ROUND(SUM(s.revenue), 2) AS revenue
FROM v_sales s JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.state, c.city ORDER BY revenue DESC;

-- Q8. Who are the top 10 customers by lifetime revenue?
SELECT c.customer_id, c.name, c.city, COUNT(DISTINCT s.order_id) AS orders, ROUND(SUM(s.revenue), 2) AS revenue
FROM v_sales s JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.customer_id, c.name, c.city ORDER BY revenue DESC LIMIT 10;

-- Q9. What percentage of buying customers are repeat customers (2 or more delivered orders)?
WITH x AS (SELECT customer_id, COUNT(DISTINCT order_id) AS n FROM v_sales GROUP BY customer_id)
SELECT COUNT(*) AS buyers, COUNT(*) FILTER (WHERE n >= 2) AS repeat_buyers,
       ROUND(100.0 * COUNT(*) FILTER (WHERE n >= 2) / COUNT(*), 2) AS repeat_rate_pct
FROM x;

-- Q10. How do customer segments compare on revenue and average order value?
SELECT c.customer_segment, COUNT(DISTINCT s.customer_id) AS buyers, ROUND(SUM(s.revenue), 2) AS revenue,
       ROUND(SUM(s.revenue) / COUNT(DISTINCT s.order_id), 2) AS avg_order_value
FROM v_sales s JOIN customers c ON c.customer_id = s.customer_id
GROUP BY c.customer_segment ORDER BY revenue DESC;

-- Q11. Which payment modes are most used, and what is the cancellation rate of each?
SELECT payment_mode, COUNT(*) AS total_orders,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 2) AS share_pct,
       ROUND(100.0 * COUNT(*) FILTER (WHERE order_status = 'Cancelled') / COUNT(*), 2) AS cancel_rate_pct
FROM orders GROUP BY payment_mode ORDER BY total_orders DESC;

-- Q12. What is the return rate by category?
SELECT p.category,
       COUNT(DISTINCT o.order_id) FILTER (WHERE o.order_status = 'Returned') AS returned_orders,
       ROUND(100.0 * COUNT(DISTINCT o.order_id) FILTER (WHERE o.order_status = 'Returned')
             / NULLIF(COUNT(DISTINCT o.order_id) FILTER (WHERE o.order_status IN ('Delivered','Returned')), 0), 2) AS return_rate_pct
FROM orders o
JOIN order_items i ON i.order_id = o.order_id
JOIN products p ON p.product_id = i.product_id
GROUP BY p.category ORDER BY return_rate_pct DESC;

-- Q13. What is the average delivery time in days, by state?
SELECT c.state, ROUND(AVG(o.delivery_date - o.order_date), 2) AS avg_delivery_days
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
WHERE o.delivery_date IS NOT NULL
GROUP BY c.state ORDER BY avg_delivery_days DESC;

-- Q14. How does the discount level affect order value and profit margin?
SELECT discount_pct, COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(revenue) / COUNT(DISTINCT order_id), 2) AS avg_order_value,
       ROUND(100 * SUM(profit) / SUM(revenue), 2) AS margin_pct
FROM v_sales GROUP BY discount_pct ORDER BY discount_pct;

-- Q15. Which customers have not placed a delivered order in the last 180 days of the data (churn risk)?
WITH last_buy AS (SELECT customer_id, MAX(order_date) AS last_order, SUM(revenue) AS revenue FROM v_sales GROUP BY customer_id),
     ref AS (SELECT MAX(order_date) AS max_date FROM orders)
SELECT c.customer_id, c.name, l.last_order, ref.max_date - l.last_order AS days_inactive,
       ROUND(l.revenue, 2) AS lifetime_revenue
FROM last_buy l CROSS JOIN ref JOIN customers c ON c.customer_id = l.customer_id
WHERE ref.max_date - l.last_order > 180
ORDER BY lifetime_revenue DESC;
