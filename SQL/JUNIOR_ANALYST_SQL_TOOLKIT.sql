/* ============================================================
   JUNIOR ANALYST SQL TOOLKIT (BigQuery syntax)
   Reusable patterns that answer the questions analysts get asked
   in almost any industry: sales, telecom, retail, SaaS, healthcare.

   HOW TO USE: swap the placeholder names for your real ones.
     `project.dataset.orders`     -> your main table
     order_id, customer_id        -> your ID columns
     order_date                   -> your date or timestamp column
     amount                       -> the number you're measuring (revenue, cost, minutes)
     category, region             -> whatever you're grouping by
   ============================================================ */


/* ------------------------------------------------------------
   PART 1: GET TO KNOW A NEW TABLE
   Run these first on any dataset before analyzing anything.
   ------------------------------------------------------------ */

/* 1. Preview a few rows to see the columns and what the data looks like. */
SELECT *
FROM `project.dataset.orders`
LIMIT 20;

/* 2. How big is it, and what date range does it cover? */
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT customer_id) AS unique_customers,
  MIN(order_date) AS first_date,
  MAX(order_date) AS last_date
FROM `project.dataset.orders`;

/* 3. What values does a category column have, and how common is each?
   Good for spotting typos like 'NY', 'ny', and 'New York' all meaning the same thing. */
SELECT
  category,
  COUNT(*) AS rows_count
FROM `project.dataset.orders`
GROUP BY category
ORDER BY rows_count DESC;


/* ------------------------------------------------------------
   PART 2: DATA QUALITY CHECKS
   "Can I trust this data?"
   ------------------------------------------------------------ */

/* 4. Missing values: how many blanks in each important column? */
SELECT
  COUNTIF(customer_id IS NULL) AS missing_customer,
  COUNTIF(order_date IS NULL)  AS missing_date,
  COUNTIF(amount IS NULL)      AS missing_amount
FROM `project.dataset.orders`;

/* 5. Duplicates: IDs that should be unique but show up more than once. */
SELECT
  order_id,
  COUNT(*) AS times_seen
FROM `project.dataset.orders`
GROUP BY order_id
HAVING COUNT(*) > 1
ORDER BY times_seen DESC;

/* 6. Outliers: the range and spread of a number column.
   Negative amounts or giant max values usually mean bad data or refunds. */
SELECT
  MIN(amount) AS min_amount,
  MAX(amount) AS max_amount,
  ROUND(AVG(amount), 2) AS avg_amount,
  APPROX_QUANTILES(amount, 2)[OFFSET(1)] AS median_amount
FROM `project.dataset.orders`;


/* ------------------------------------------------------------
   PART 3: THE EVERYDAY BUSINESS QUESTIONS
   ------------------------------------------------------------ */

/* 7. "What are total sales by region?" (the most common question there is) */
SELECT
  region,
  COUNT(*) AS orders,
  ROUND(SUM(amount), 2) AS total_amount,
  ROUND(AVG(amount), 2) AS avg_order
FROM `project.dataset.orders`
GROUP BY region
ORDER BY total_amount DESC;

/* 8. "What percent of the total does each region make up?"
   SUM(...) OVER () adds up the whole table without collapsing rows. */
SELECT
  region,
  ROUND(SUM(amount), 2) AS total_amount,
  ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS pct_of_total
FROM `project.dataset.orders`
GROUP BY region
ORDER BY total_amount DESC;

/* 9. "How are we trending month to month?" */
SELECT
  FORMAT_DATE('%Y-%m', DATE(order_date)) AS month,
  COUNT(*) AS orders,
  ROUND(SUM(amount), 2) AS total_amount
FROM `project.dataset.orders`
GROUP BY month
ORDER BY month;

/* 10. "How much did we grow vs last month?"
    LAG pulls the previous row's value so you can compare. */
WITH monthly AS (
  SELECT
    FORMAT_DATE('%Y-%m', DATE(order_date)) AS month,
    SUM(amount) AS total_amount
  FROM `project.dataset.orders`
  GROUP BY month
)
SELECT
  month,
  ROUND(total_amount, 2) AS total_amount,
  ROUND(LAG(total_amount) OVER (ORDER BY month), 2) AS prev_month,
  ROUND(100 * SAFE_DIVIDE(total_amount - LAG(total_amount) OVER (ORDER BY month),
                          LAG(total_amount) OVER (ORDER BY month)), 1) AS pct_change
FROM monthly
ORDER BY month;

/* 11. "Who are our top 10 customers?" */
SELECT
  customer_id,
  COUNT(*) AS orders,
  ROUND(SUM(amount), 2) AS total_spent
FROM `project.dataset.orders`
GROUP BY customer_id
ORDER BY total_spent DESC
LIMIT 10;

/* 12. "What are the top 3 products IN EACH region?"
    ROW_NUMBER ranks within each group; QUALIFY keeps only the top ranks. */
SELECT
  region,
  category,
  ROUND(SUM(amount), 2) AS total_amount
FROM `project.dataset.orders`
GROUP BY region, category
QUALIFY ROW_NUMBER() OVER (PARTITION BY region ORDER BY SUM(amount) DESC) <= 3
ORDER BY region, total_amount DESC;

/* 13. "What's our running total so far this year?" */
SELECT
  DATE(order_date) AS day,
  ROUND(SUM(amount), 2) AS daily_amount,
  ROUND(SUM(SUM(amount)) OVER (ORDER BY DATE(order_date)), 2) AS running_total
FROM `project.dataset.orders`
WHERE EXTRACT(YEAR FROM order_date) = EXTRACT(YEAR FROM CURRENT_DATE())
GROUP BY day
ORDER BY day;

/* 14. "Smooth out the daily noise": 7-day moving average. */
SELECT
  DATE(order_date) AS day,
  ROUND(SUM(amount), 2) AS daily_amount,
  ROUND(AVG(SUM(amount)) OVER (ORDER BY DATE(order_date)
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 2) AS avg_7_day
FROM `project.dataset.orders`
GROUP BY day
ORDER BY day;


/* ------------------------------------------------------------
   PART 4: SEGMENTING AND COMPARING
   ------------------------------------------------------------ */

/* 15. Bucket a number into groups with CASE (order size, age band, tenure, etc.). */
SELECT
  CASE
    WHEN amount < 25  THEN '1. Under $25'
    WHEN amount < 100 THEN '2. $25-$99'
    WHEN amount < 500 THEN '3. $100-$499'
    ELSE '4. $500+'
  END AS order_size,
  COUNT(*) AS orders,
  ROUND(SUM(amount), 2) AS total_amount
FROM `project.dataset.orders`
GROUP BY order_size
ORDER BY order_size;

/* 16. Side-by-side comparison in one row per group (a "pivot").
    Same idea as your Cyclistic member vs casual split. */
SELECT
  region,
  COUNTIF(category = 'A') AS category_a_orders,
  COUNTIF(category = 'B') AS category_b_orders,
  ROUND(SUM(IF(category = 'A', amount, 0)), 2) AS category_a_amount,
  ROUND(SUM(IF(category = 'B', amount, 0)), 2) AS category_b_amount
FROM `project.dataset.orders`
GROUP BY region;


/* ------------------------------------------------------------
   PART 5: COMBINING TABLES
   ------------------------------------------------------------ */

/* 17. Add customer details to orders (INNER JOIN = only matches). */
SELECT
  c.customer_id,
  c.customer_name,
  c.signup_date,
  COUNT(o.order_id) AS orders,
  ROUND(SUM(o.amount), 2) AS total_spent
FROM `project.dataset.customers` AS c
JOIN `project.dataset.orders` AS o
  ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name, c.signup_date
ORDER BY total_spent DESC;

/* 18. "Which customers signed up but never ordered?"
    LEFT JOIN keeps every customer; no match means the order side is NULL. */
SELECT
  c.customer_id,
  c.customer_name,
  c.signup_date
FROM `project.dataset.customers` AS c
LEFT JOIN `project.dataset.orders` AS o
  ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;


/* ------------------------------------------------------------
   PART 6: CUSTOMER BEHAVIOR
   ------------------------------------------------------------ */

/* 19. New vs repeat customers: how many came back after their first order? */
WITH customer_orders AS (
  SELECT
    customer_id,
    COUNT(*) AS order_count
  FROM `project.dataset.orders`
  GROUP BY customer_id
)
SELECT
  IF(order_count = 1, 'One-time', 'Repeat') AS customer_type,
  COUNT(*) AS customers,
  ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_customers
FROM customer_orders
GROUP BY customer_type;

/* 20. Customers who haven't ordered in 90+ days (churn risk list). */
SELECT
  customer_id,
  MAX(DATE(order_date)) AS last_order,
  DATE_DIFF(CURRENT_DATE(), MAX(DATE(order_date)), DAY) AS days_since_last_order
FROM `project.dataset.orders`
GROUP BY customer_id
HAVING days_since_last_order >= 90
ORDER BY days_since_last_order DESC;
