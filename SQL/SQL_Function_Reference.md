[sql_functions_reference.md](https://github.com/user-attachments/files/33507895/sql_functions_reference.md)
# SQL Functions Reference (BigQuery)

A plain-English cheat sheet of the SQL keywords and functions analysts use most, with what each one does, an example, and when you'd reach for it.

Written in **BigQuery** syntax. Most of it works the same in other databases (PostgreSQL, MySQL, SQL Server, Snowflake), and spots where other databases differ are noted.

**Placeholder names used in examples:** `orders` (order_id, customer_id, order_date, amount, region, category), `customers` (customer_id, customer_name, signup_date), and `trips` from the Cyclistic project.

---

## Contents
1. [Building a query: the core clauses](#1-building-a-query-the-core-clauses)
2. [Filtering conditions](#2-filtering-conditions)
3. [Aggregate functions](#3-aggregate-functions-summarizing-many-rows-into-one)
4. [Math functions](#4-math-functions)
5. [Handling NULLs and logic](#5-handling-nulls-and-logic)
6. [Text (string) functions](#6-text-string-functions)
7. [Date and time functions](#7-date-and-time-functions)
8. [Changing data types](#8-changing-data-types)
9. [Joining and combining tables](#9-joining-and-combining-tables)
10. [Window functions](#10-window-functions-calculations-across-rows-without-collapsing-them)
11. [Subqueries and CTEs](#11-subqueries-and-ctes)
12. [Creating and changing tables](#12-creating-and-changing-tables)
13. [The order SQL actually runs in](#13-the-order-sql-actually-runs-in)

---

## 1. Building a query: the core clauses

| Keyword | What it does | Example | Why you'd use it |
|---|---|---|---|
| `SELECT` | Picks which columns to show | `SELECT customer_id, amount FROM orders` | Every query starts here. Only pull the columns you need. |
| `FROM` | Says which table to read | `FROM \`project.dataset.orders\`` | Tells SQL where the data lives. |
| `*` | Means "all columns" | `SELECT * FROM orders LIMIT 10` | Quick preview of a new table. Avoid it in real analysis, since in BigQuery you pay for every column scanned. |
| `AS` | Renames a column or table (an alias) | `SUM(amount) AS total_sales` | Makes output readable and gives calculated columns a name. |
| `WHERE` | Filters rows **before** grouping | `WHERE region = 'East'` | Keep only the rows you care about. |
| `GROUP BY` | Collapses rows into one per group | `GROUP BY region` | Any "total by X" or "average per Y" question. |
| `HAVING` | Filters groups **after** grouping | `HAVING COUNT(*) > 100` | Filter on a total, like "regions with over 100 orders." `WHERE` can't do that. |
| `ORDER BY` | Sorts the results | `ORDER BY total_sales DESC` | Rankings and top lists. `DESC` = biggest first, `ASC` = smallest first (default). |
| `LIMIT` | Caps how many rows come back | `LIMIT 10` | Top 10 lists and quick previews. (SQL Server uses `TOP 10` instead.) |
| `DISTINCT` | Removes duplicate rows | `SELECT DISTINCT region FROM orders` | See what unique values a column has. |

---

## 2. Filtering conditions

| Operator | What it does | Example | Why you'd use it |
|---|---|---|---|
| `=`, `!=` (or `<>`) | Equal / not equal | `WHERE member_casual = 'casual'` | Basic matching. |
| `>`, `<`, `>=`, `<=` | Greater / less than | `WHERE amount >= 100` | Thresholds and date cutoffs. |
| `AND`, `OR`, `NOT` | Combine conditions | `WHERE region = 'East' AND amount > 50` | Multiple rules at once. Wrap `OR` conditions in parentheses to avoid surprises. |
| `IN` | Matches any value in a list | `WHERE region IN ('East', 'West')` | Cleaner than a chain of `OR`s. |
| `BETWEEN` | Inside a range (includes both ends) | `WHERE amount BETWEEN 10 AND 50` | Number or date ranges. |
| `LIKE` | Pattern match on text. `%` = any characters, `_` = one character | `WHERE station LIKE '%Lake%'` | Find text that contains, starts, or ends with something. |
| `IS NULL` / `IS NOT NULL` | Checks for blanks | `WHERE end_station_name IS NULL` | Finding missing data. **`= NULL` never works**, you must use `IS NULL`. |

---

## 3. Aggregate functions (summarizing many rows into one)

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `COUNT(*)` | Counts all rows | `COUNT(*) AS rides` | "How many?" questions. |
| `COUNT(column)` | Counts rows where that column isn't blank | `COUNT(end_station_name)` | Counting filled-in values. |
| `COUNT(DISTINCT col)` | Counts unique values | `COUNT(DISTINCT customer_id)` | "How many different customers?" |
| `SUM()` | Adds up values | `SUM(amount)` | Totals: revenue, cost, minutes. |
| `AVG()` | Average | `AVG(ride_length_min)` | Typical value. Watch out: outliers drag it around. |
| `MIN()` / `MAX()` | Smallest / largest | `MIN(order_date)` | Date ranges, spotting outliers. |
| `COUNTIF()` | Counts rows meeting a condition (BigQuery) | `COUNTIF(member_casual = 'casual')` | Count several conditions side by side in one row. Elsewhere: `SUM(CASE WHEN ... THEN 1 ELSE 0 END)`. |
| `APPROX_QUANTILES(col, 2)[OFFSET(1)]` | Median (BigQuery) | `APPROX_QUANTILES(amount, 2)[OFFSET(1)]` | Median is better than average when data has outliers. Elsewhere: `PERCENTILE_CONT(0.5)`. |
| `STRING_AGG()` | Joins text from many rows into one | `STRING_AGG(category, ', ')` | List all categories a customer bought, in one cell. |

---

## 4. Math functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `ROUND(x, n)` | Rounds to n decimals | `ROUND(AVG(amount), 2)` | Clean, readable numbers. |
| `SAFE_DIVIDE(a, b)` | Divides, returns NULL instead of an error if b is 0 (BigQuery) | `SAFE_DIVIDE(sales, orders)` | Percentages and rates without "division by zero" crashes. Elsewhere: `a / NULLIF(b, 0)`. |
| `ABS(x)` | Absolute value (removes the minus sign) | `ABS(actual - forecast)` | Size of a difference, ignoring direction. |
| `CEIL(x)` / `FLOOR(x)` | Round up / round down to a whole number | `FLOOR(age / 10) * 10` | Grouping into bins like 20s, 30s, 40s. |
| `MOD(a, b)` | Remainder after dividing | `MOD(order_id, 2) = 0` | Even/odd splits, sampling. |
| `POWER(x, n)` / `SQRT(x)` | Exponent / square root | `POWER(1.05, 3)` | Growth calculations. |

---

## 5. Handling NULLs and logic

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `CASE WHEN ... THEN ... ELSE ... END` | If/then logic, row by row | `CASE WHEN amount < 25 THEN 'Small' WHEN amount < 100 THEN 'Medium' ELSE 'Large' END` | Creating categories, labels, and buckets. **One of the most useful tools in SQL.** |
| `IF(cond, a, b)` | Short if/else (BigQuery) | `IF(order_count = 1, 'One-time', 'Repeat')` | Quick two-way labels. |
| `COALESCE(a, b, ...)` | Returns the first non-blank value | `COALESCE(start_station_name, 'Unknown')` | Fill in blanks with a default. |
| `IFNULL(a, b)` | Replace a NULL with b (BigQuery/MySQL) | `IFNULL(discount, 0)` | Same as COALESCE with two values. |
| `NULLIF(a, b)` | Returns NULL if a equals b | `sales / NULLIF(orders, 0)` | Avoid divide-by-zero in non-BigQuery databases. |

---

## 6. Text (string) functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `CONCAT(a, b)` | Joins text together | `CONCAT(first_name, ' ', last_name)` | Build full names, labels, IDs. |
| `UPPER()` / `LOWER()` | All caps / all lowercase | `LOWER(email)` | Make matching consistent ("NY" vs "ny"). |
| `INITCAP()` | Capitalizes each word (BigQuery) | `INITCAP('new york')` → `New York` | Clean up messy names. |
| `TRIM()` | Removes spaces at the start and end | `TRIM(region)` | Hidden spaces break matches and joins. Very common data problem. |
| `LENGTH()` | Number of characters | `WHERE LENGTH(zip_code) != 5` | Find malformed values. |
| `SUBSTR(text, start, length)` | Pulls part of the text | `SUBSTR(phone, 1, 3)` | Area codes, prefixes, codes inside IDs. |
| `LEFT()` / `RIGHT()` | First / last n characters | `RIGHT(card_number, 4)` | Same idea as SUBSTR, simpler. |
| `REPLACE(text, old, new)` | Swaps text | `REPLACE(price, '$', '')` | Strip symbols before converting to a number. |
| `SPLIT(text, ',')` | Breaks text into a list (BigQuery) | `SPLIT(tags, ',')[OFFSET(0)]` | Grab the first item from comma-separated text. |
| `STARTS_WITH()` / `ENDS_WITH()` | True/false check (BigQuery) | `STARTS_WITH(sku, 'BK')` | Filter by prefix. |
| `REGEXP_CONTAINS()` | Pattern match with regex (BigQuery) | `REGEXP_CONTAINS(email, r'@gmail\.com$')` | Complex text rules LIKE can't handle. |
| `REGEXP_EXTRACT()` | Pulls out the part that matches a pattern | `REGEXP_EXTRACT(url, r'utm_source=([^&]+)')` | Pull values out of URLs, codes, messy text. |

---

## 7. Date and time functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `CURRENT_DATE()` / `CURRENT_TIMESTAMP()` | Today / right now | `WHERE order_date >= DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)` | "Last 30 days" reports that update themselves. |
| `DATE(timestamp)` | Strips the time, keeps the date | `DATE(started_at)` | Group by day instead of by second. |
| `EXTRACT(part FROM date)` | Pulls one piece: YEAR, MONTH, DAY, HOUR, DAYOFWEEK | `EXTRACT(HOUR FROM started_at)` | Peak hours, seasonality, year-over-year. |
| `DATE_TRUNC(date, MONTH)` | Rounds a date down to the start of the month/week/year | `DATE_TRUNC(order_date, MONTH)` | Monthly totals that still sort as real dates. |
| `FORMAT_DATE('%Y-%m', date)` / `FORMAT_TIMESTAMP()` | Turns a date into text in any format | `FORMAT_TIMESTAMP('%A', started_at)` → `Monday` | Labels like "2025-07" or day names. `%Y` year, `%m` month, `%A` day name, `%B` month name. |
| `DATE_DIFF(end, start, DAY)` | Days (or MONTH, YEAR) between two dates | `DATE_DIFF(CURRENT_DATE(), last_order, DAY)` | Days since last purchase, customer age, tenure. |
| `TIMESTAMP_DIFF(end, start, MINUTE)` | Time between two timestamps | `TIMESTAMP_DIFF(ended_at, started_at, MINUTE)` | Ride length, call duration, time to resolve a ticket. |
| `DATE_ADD()` / `DATE_SUB()` | Adds or subtracts time | `DATE_SUB(CURRENT_DATE(), INTERVAL 1 YEAR)` | Rolling windows and same-period-last-year comparisons. |
| `LAST_DAY(date)` | Last day of that month | `LAST_DAY(order_date)` | Month-end reporting. |
| `PARSE_DATE('%m/%d/%Y', text)` | Turns text into a real date | `PARSE_DATE('%m/%d/%Y', '07/04/2025')` | Dates that loaded as text from a CSV. |

---

## 8. Changing data types

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `CAST(x AS type)` | Converts a value to another type (INT64, FLOAT64, STRING, DATE, TIMESTAMP) | `CAST(station_id AS STRING)` | Make columns match before joining, or turn text into numbers. |
| `SAFE_CAST(x AS type)` | Same, but returns NULL instead of erroring on bad values (BigQuery) | `SAFE_CAST(price AS FLOAT64)` | Messy data where a few rows won't convert. Lets you find the bad ones with `IS NULL`. |

---

## 9. Joining and combining tables

| Keyword | What it does | Example | Why you'd use it |
|---|---|---|---|
| `INNER JOIN` (or just `JOIN`) | Keeps only rows that match in both tables | `FROM orders o JOIN customers c ON o.customer_id = c.customer_id` | Add customer details to orders. |
| `LEFT JOIN` | Keeps every row from the left table, matches where possible, NULL where not | `FROM customers c LEFT JOIN orders o ON ...` | Keep everyone, even those with no orders. |
| `LEFT JOIN ... WHERE right.id IS NULL` | Rows in A with no match in B | `... WHERE o.order_id IS NULL` | "Customers who never ordered," "products never sold." |
| `RIGHT JOIN` | Mirror of LEFT JOIN | Rarely used | Just swap the table order and use LEFT JOIN instead. |
| `FULL OUTER JOIN` | Keeps all rows from both tables | `FROM a FULL OUTER JOIN b ON ...` | Reconciling two lists to see what's missing from each. |
| `CROSS JOIN` | Every row paired with every row | `FROM stores CROSS JOIN months` | Build a full grid, like every store × every month, so empty months show as 0. |
| `UNION ALL` | Stacks results on top of each other, keeps duplicates | `SELECT ... FROM q1 UNION ALL SELECT ... FROM q2` | Combine monthly or yearly tables with the same columns. |
| `UNION DISTINCT` | Stacks and removes duplicates | Same as above | When overlap between the sets is possible. (Plain `UNION` in other databases.) |

**Join tip:** after joining, check that the row count makes sense. If it jumped way up, the join key wasn't unique and rows got duplicated.

---

## 10. Window functions (calculations across rows without collapsing them)

A window function looks at a group of rows but still returns every row. The `OVER()` part defines the "window":
- `PARTITION BY` = restart the calculation for each group (like GROUP BY, but rows stay).
- `ORDER BY` = the order to process rows in.

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `ROW_NUMBER()` | Numbers rows 1, 2, 3... within each group | `ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date)` | First order per customer, removing duplicates (keep row 1). |
| `RANK()` | Ranking with gaps on ties (1, 2, 2, 4) | `RANK() OVER (ORDER BY sales DESC)` | Leaderboards where ties share a place. |
| `DENSE_RANK()` | Ranking without gaps (1, 2, 2, 3) | `DENSE_RANK() OVER (ORDER BY sales DESC)` | "Top 3 sales amounts" even with ties. |
| `NTILE(n)` | Splits rows into n equal buckets | `NTILE(4) OVER (ORDER BY total_spent)` | Quartiles: top 25% of customers, bottom 25%. |
| `LAG(col)` | Value from the previous row | `LAG(sales) OVER (ORDER BY month)` | Month-over-month change. |
| `LEAD(col)` | Value from the next row | `LEAD(order_date) OVER (PARTITION BY customer_id ORDER BY order_date)` | Days until a customer's next order. |
| `SUM() OVER (ORDER BY ...)` | Running total | `SUM(sales) OVER (ORDER BY day)` | Year-to-date totals. |
| `SUM() OVER ()` | Grand total next to every row | `amount / SUM(amount) OVER ()` | Percent of total. |
| `AVG() OVER (... ROWS BETWEEN 6 PRECEDING AND CURRENT ROW)` | Moving average | 7-day moving average | Smooth out noisy daily data. |
| `FIRST_VALUE()` / `LAST_VALUE()` | First / last value in the window | `FIRST_VALUE(channel) OVER (PARTITION BY customer_id ORDER BY order_date)` | How each customer was first acquired. |
| `QUALIFY` | Filters on a window function result (BigQuery, Snowflake) | `QUALIFY ROW_NUMBER() OVER (PARTITION BY region ORDER BY sales DESC) <= 3` | Top N per group without a subquery. |

---

## 11. Subqueries and CTEs

| Pattern | What it does | Example | Why you'd use it |
|---|---|---|---|
| `WITH name AS (...)` (a CTE) | Creates a named, temporary result you can query like a table | `WITH monthly AS (SELECT ...) SELECT * FROM monthly` | Break a hard problem into readable steps. **Use this instead of nesting queries inside queries.** |
| Subquery in `WHERE` | A query inside a filter | `WHERE customer_id IN (SELECT customer_id FROM vip_list)` | Filter using results from another query. |
| Subquery in `FROM` | Treat a query's result as a table | `FROM (SELECT ...) AS t` | Same idea as a CTE, harder to read. |
| `EXISTS` | True if the subquery returns any row | `WHERE EXISTS (SELECT 1 FROM orders o WHERE o.customer_id = c.customer_id)` | "Customers who have at least one order." |

---

## 12. Creating and changing tables

| Statement | What it does | Example | Why you'd use it |
|---|---|---|---|
| `CREATE TABLE ... AS SELECT` | Saves a query's results as a new table | `CREATE TABLE cyclistic.trips_clean AS SELECT ...` | Save a cleaned copy and leave the raw data untouched. |
| `CREATE OR REPLACE TABLE` | Same, but overwrites if it exists | `CREATE OR REPLACE TABLE ...` | Re-runnable cleaning scripts. |
| `CREATE VIEW` | Saves a query (not the data) that re-runs whenever you use it | `CREATE VIEW sales_summary AS SELECT ...` | Always-current summaries for dashboards. |
| `CREATE SCHEMA` | Creates a dataset (BigQuery's "folder") | `CREATE SCHEMA IF NOT EXISTS cyclistic` | Organize your tables. |
| `LOAD DATA` | Loads files from Cloud Storage into a table (BigQuery) | `LOAD DATA OVERWRITE t FROM FILES (format='CSV', uris=['gs://bucket/*.csv'])` | Load many CSVs at once. |
| `INSERT INTO` | Adds rows | `INSERT INTO t (a, b) VALUES (1, 'x')` | Append new data. |
| `UPDATE` | Changes existing rows | `UPDATE t SET region = 'East' WHERE region = 'east'` | Fix values in place. Always test with a `SELECT` using the same `WHERE` first. |
| `DELETE` | Removes rows | `DELETE FROM t WHERE amount < 0` | Remove bad data. Same warning: `SELECT` first, and there's no undo. |
| `DROP TABLE` | Deletes a whole table | `DROP TABLE IF EXISTS t` | Clean up temporary tables. |

---

## 13. The order SQL actually runs in

You **write** a query in this order: `SELECT` → `FROM` → `WHERE` → `GROUP BY` → `HAVING` → `ORDER BY` → `LIMIT`

SQL **runs** it in this order:

1. `FROM` / `JOIN`: get the tables
2. `WHERE`: filter rows
3. `GROUP BY`: make groups
4. `HAVING`: filter groups
5. `SELECT`: pick and calculate columns
6. `QUALIFY`: filter window results
7. `ORDER BY`: sort
8. `LIMIT`: cut off

**Why it matters:** it explains the most common errors.
- You can't use a column alias from `SELECT` inside `WHERE`, because `WHERE` runs first.
- You can't use `SUM()` in `WHERE`, because the groups don't exist yet. Use `HAVING`.
- `ORDER BY` *can* use aliases, because it runs last.
