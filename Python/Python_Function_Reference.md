# Python Functions Reference for Data Analysts

A plain-English cheat sheet of the Python and pandas functions analysts use most, with what each one does, an example, and when you'd reach for it.

**Placeholder names used in examples:** `df` is a pandas DataFrame (a table) with columns like `order_id`, `customer_id`, `order_date`, `amount`, `region`, `category`. Cyclistic columns (`member_casual`, `started_at`, `ride_length_min`) show up too.

**Standard imports** (put these at the top of every notebook):
```python
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
```

---

## Contents
1. [Python basics](#1-python-basics)
2. [Built-in functions](#2-built-in-functions)
3. [Lists and dictionaries](#3-lists-and-dictionaries)
4. [Loading and saving data](#4-loading-and-saving-data)
5. [Exploring a DataFrame](#5-exploring-a-dataframe)
6. [Selecting and filtering](#6-selecting-and-filtering)
7. [Cleaning data](#7-cleaning-data)
8. [Text columns (.str)](#8-text-columns-str)
9. [Date columns (.dt)](#9-date-columns-dt)
10. [Creating new columns](#10-creating-new-columns)
11. [Grouping and summarizing](#11-grouping-and-summarizing)
12. [Sorting and ranking](#12-sorting-and-ranking)
13. [Time series: trends and changes](#13-time-series-trends-and-changes)
14. [Combining tables](#14-combining-tables)
15. [Reshaping tables](#15-reshaping-tables)
16. [Charts](#16-charts)
17. [Connecting to BigQuery](#17-connecting-to-bigquery)
18. [SQL to pandas translation](#18-sql-to-pandas-translation)

---

## 1. Python basics

| Concept | What it does | Example | Why you'd use it |
|---|---|---|---|
| Variable | Stores a value under a name | `bucket_name = "case_studybucket_1"` | Set values once at the top, reuse everywhere. |
| `#` comment | A note Python ignores | `# remove negative rides` | Explain *why* you did something. |
| `import` | Loads a library | `import pandas as pd` | Brings in tools Python doesn't have built in. |
| f-string | Puts variables inside text | `f"Loaded {len(df)} rows"` | Readable printouts and labels. |
| `if` / `elif` / `else` | Runs code only when a condition is true | `if missing > 0: print("Check data")` | Decisions and checks. |
| `for` loop | Repeats code for each item | `for f in files: print(f)` | Process many files or columns. |
| `def` | Creates your own reusable function | `def pct(a, b): return 100 * a / b` | Stop copy-pasting the same logic. |
| `lambda` | A tiny one-line function | `lambda x: x * 2` | Quick logic inside `.apply()` or `sorted()`. |
| `try` / `except` | Catches errors instead of crashing | `try: ... except FileNotFoundError: print("Missing")` | Scripts that handle bad files gracefully. |
| `None` / `np.nan` | "No value" (Python) / missing number (pandas) | `df["amount"].isna()` | How blanks show up. Same idea as SQL `NULL`. |

**Comparison operators:** `==` equal, `!=` not equal, `>`, `<`, `>=`, `<=`. **Logic:** `and`, `or`, `not` in plain Python, but **`&`, `|`, `~` inside pandas filters**, with each condition in parentheses.

---

## 2. Built-in functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `print()` | Shows output | `print(df.head())` | Check your work as you go. |
| `len()` | Counts items or rows | `len(df)` | Row counts before and after cleaning. |
| `type()` | Tells you what kind of object something is | `type(df["amount"])` | Debugging "why won't this work?" |
| `sum()`, `min()`, `max()` | Total, smallest, largest of a list | `sum([10, 20, 30])` | Quick math on lists. |
| `round(x, n)` | Rounds to n decimals | `round(3.14159, 2)` | Clean output. |
| `sorted()` | Returns a sorted copy | `sorted(files)` | Process files in order (like months). |
| `range(n)` | Numbers 0 to n-1 | `for i in range(12):` | Repeat something n times. |
| `enumerate()` | Gives position and item together | `for i, f in enumerate(files):` | Numbered progress printouts. |
| `zip()` | Pairs up two lists | `dict(zip(names, scores))` | Combine matching lists. |
| `int()`, `float()`, `str()` | Convert types | `int("42")` | Text to number and back. |
| `help()` | Shows documentation | `help(pd.merge)` | Learn what a function does without leaving the notebook. |

---

## 3. Lists and dictionaries

| Thing | What it does | Example | Why you'd use it |
|---|---|---|---|
| List `[]` | Ordered collection | `regions = ["East", "West"]` | Lists of columns, files, values to filter. |
| `.append()` | Adds to a list | `results.append(total)` | Collect results in a loop. |
| List comprehension | Builds a list in one line | `[c.lower() for c in df.columns]` | Clean up all column names at once. |
| Dictionary `{}` | Key → value pairs | `{"member": "blue", "casual": "orange"}` | Lookups, renaming maps, chart colors. |
| `.get(key, default)` | Safe lookup | `colors.get("casual", "gray")` | Avoid errors on missing keys. |
| `in` | Checks membership | `"amount" in df.columns` | Confirm a column exists before using it. |

---

## 4. Loading and saving data

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `pd.read_csv()` | Loads a CSV | `pd.read_csv("orders.csv", parse_dates=["order_date"])` | The most common way data arrives. `parse_dates` makes dates real dates. |
| `pd.read_excel()` | Loads an Excel sheet | `pd.read_excel("report.xlsx", sheet_name="Q3")` | Business data that lives in spreadsheets. Needs `openpyxl`. |
| `glob.glob()` | Lists files matching a pattern | `glob.glob("data/*.csv")` | Find every monthly file at once. |
| `pd.concat()` | Stacks tables on top of each other | `pd.concat([df1, df2], ignore_index=True)` | Combine monthly files into one table. Like SQL `UNION ALL`. |
| `.to_csv()` | Saves to CSV | `df.to_csv("clean.csv", index=False)` | Hand off to Excel, Tableau, a teammate. `index=False` skips the extra number column. |
| `.to_excel()` | Saves to Excel | `df.to_excel("summary.xlsx", index=False)` | Reports for non-technical people. |
| `pd.ExcelWriter()` | Writes several tables to one Excel file, one per tab | `with pd.ExcelWriter("report.xlsx") as w: df.to_excel(w, sheet_name="Data")` | Multi-tab reports. |

---

## 5. Exploring a DataFrame

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.head(n)` / `.tail(n)` | First / last n rows | `df.head(10)` | First look at any table. |
| `.sample(n)` | Random rows | `df.sample(10)` | See the middle of the data, not just the top. |
| `.shape` | (rows, columns) | `df.shape` | How big is it? |
| `.columns` | List of column names | `df.columns` | Exact spelling of column names. |
| `.dtypes` | Data type of each column | `df.dtypes` | Spot dates or numbers that loaded as text (`object`). |
| `.info()` | Types, non-null counts, memory | `df.info()` | Best single overview of a new table. |
| `.describe()` | Count, mean, min, max, quartiles | `df.describe()` | Spot outliers and weird ranges fast. |
| `.value_counts()` | Counts of each value | `df["region"].value_counts()` | See categories and find typos. Add `normalize=True` for percentages. |
| `.nunique()` | Number of unique values | `df["customer_id"].nunique()` | How many customers, stations, products. |
| `.unique()` | The unique values themselves | `df["rideable_type"].unique()` | See exactly what's in a column. |

---

## 6. Selecting and filtering

| Syntax | What it does | Example | Why you'd use it |
|---|---|---|---|
| `df["col"]` | One column | `df["amount"]` | Work with a single column. |
| `df[["a", "b"]]` | Several columns (note double brackets) | `df[["customer_id", "amount"]]` | Keep only what you need. Like `SELECT a, b`. |
| `df[condition]` | Rows that match | `df[df["amount"] > 100]` | Like SQL `WHERE`. |
| `&`, `\|`, `~` | And, or, not (in filters) | `df[(df["region"] == "East") & (df["amount"] > 50)]` | Multiple conditions. **Parentheses around each one are required.** |
| `.isin()` | Matches any value in a list | `df[df["region"].isin(["East", "West"])]` | Like SQL `IN`. |
| `.between()` | Inside a range | `df[df["amount"].between(10, 50)]` | Like SQL `BETWEEN`. |
| `.query()` | Filter written as text | `df.query("amount > 100 and region == 'East'")` | Easier to read for long filters. |
| `.loc[rows, cols]` | Select by label/condition | `df.loc[df["amount"] < 0, "amount"] = 0` | Filter and change values in one step. |
| `.iloc[rows, cols]` | Select by position | `df.iloc[0:5, 0:3]` | First 5 rows, first 3 columns. |

---

## 7. Cleaning data

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.copy()` | Makes an independent copy | `clean = df.copy()` | Clean a copy, keep the raw data as a backup. |
| `.isna()` / `.notna()` | True where blank / not blank | `df.isna().sum()` | Count missing values per column. |
| `.dropna()` | Removes rows with blanks | `df.dropna(subset=["customer_id"])` | Drop rows missing key fields. Use `subset` so you don't drop too much. |
| `.fillna()` | Fills blanks with a value | `df["discount"].fillna(0)` | Replace blanks with a sensible default. Like SQL `COALESCE`. |
| `.duplicated()` | True for repeat rows | `df[df.duplicated("order_id")]` | Find duplicates before removing them. |
| `.drop_duplicates()` | Removes repeat rows | `df.drop_duplicates(subset="order_id")` | Remove duplicate records. |
| `.rename()` | Renames columns | `df.rename(columns={"amt": "amount"})` | Clear, consistent names. |
| `.drop()` | Removes columns or rows | `df.drop(columns=["notes"])` | Drop columns you won't use. |
| `.astype()` | Changes the type | `df["zip"].astype(str)` | Fix columns that loaded as the wrong type. Like SQL `CAST`. |
| `pd.to_numeric(errors="coerce")` | Text → number, bad values become NaN | `pd.to_numeric(df["price"], errors="coerce")` | Like SQL `SAFE_CAST`. Then find the bad ones with `.isna()`. |
| `pd.to_datetime()` | Text → real dates | `pd.to_datetime(df["order_date"])` | Dates must be real dates for `.dt`, sorting, and time math. |
| `.replace()` | Swaps values | `df["region"].replace({"NY": "New York"})` | Standardize inconsistent labels. |
| `.clip(lower, upper)` | Caps values to a range | `df["amount"].clip(lower=0)` | Limit outliers instead of deleting them. |

---

## 8. Text columns (`.str`)

Add `.str` before a text function to apply it to every row in a column.

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.str.strip()` | Removes spaces at the ends | `df["region"].str.strip()` | Hidden spaces break grouping and joins. |
| `.str.lower()` / `.upper()` / `.title()` | Change case | `df["region"].str.title()` | "ny" and "NY" become the same. |
| `.str.replace(old, new)` | Swap text | `df["price"].str.replace("$", "")` | Strip symbols before converting to numbers. |
| `.str.contains()` | True if text contains something | `df[df["station"].str.contains("Lake", na=False)]` | Like SQL `LIKE '%Lake%'`. `na=False` avoids errors on blanks. |
| `.str.startswith()` / `.endswith()` | Prefix / suffix check | `df["sku"].str.startswith("BK")` | Filter by code prefix. |
| `.str.split()` | Breaks text apart | `df["name"].str.split(" ", expand=True)` | First and last name into two columns. |
| `.str.len()` | Length of each value | `df[df["zip"].str.len() != 5]` | Find malformed values. |
| `.str[0:3]` | Slice characters | `df["phone"].str[0:3]` | Area codes, prefixes. Like SQL `SUBSTR`. |
| `.str.extract()` | Pull out text with a regex | `df["url"].str.extract(r"utm_source=([^&]+)")` | Pull values out of messy text. |

---

## 9. Date columns (`.dt`)

The column must be a real datetime first (`pd.to_datetime`).

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.dt.year`, `.dt.month`, `.dt.day` | Pieces of the date | `df["started_at"].dt.month` | Seasonality, year-over-year. |
| `.dt.hour` | Hour (0–23) | `df["started_at"].dt.hour` | Peak hours, commute patterns. |
| `.dt.day_name()` | Monday, Tuesday... | `df["started_at"].dt.day_name()` | Weekday vs weekend analysis. |
| `.dt.dayofweek` | 0 = Monday ... 6 = Sunday | `df["started_at"].dt.dayofweek >= 5` | Flag weekends. Sort days in order. |
| `.dt.to_period("M")` | Groups into months (or "W", "Q", "Y") | `df["order_date"].dt.to_period("M")` | Monthly totals. Like SQL `DATE_TRUNC`. |
| `.dt.strftime()` | Date → text in any format | `df["order_date"].dt.strftime("%Y-%m")` | Labels like "2025-07". Same codes as SQL `FORMAT_DATE`. |
| `.dt.date` | Drops the time | `df["started_at"].dt.date` | Group by day. |
| End − start, then `.dt.total_seconds()` | Time between two dates | `(df["ended_at"] - df["started_at"]).dt.total_seconds() / 60` | Ride length in minutes. Like SQL `TIMESTAMP_DIFF`. |
| `pd.Timestamp.today()` | Right now | `(pd.Timestamp.today() - df["last_order"]).dt.days` | Days since last purchase. |
| `pd.DateOffset()` | Add or subtract time | `df["order_date"] + pd.DateOffset(months=1)` | Renewal dates, follow-ups. |

---

## 10. Creating new columns

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `df["new"] = ...` | Adds a column | `df["total"] = df["price"] * df["qty"]` | Calculated fields. |
| `np.where(cond, a, b)` | If/else for a whole column | `np.where(df["amount"] > 100, "Large", "Small")` | Two-way labels. Like SQL `IF`. |
| `np.select(conds, choices, default)` | Multi-way if/else | `np.select([df["amount"] < 25, df["amount"] < 100], ["Small", "Medium"], "Large")` | Like SQL `CASE WHEN`. |
| `pd.cut()` | Puts numbers into bins | `pd.cut(df["age"], bins=[0, 25, 40, 60, 120], labels=["<25", "25-39", "40-59", "60+"])` | Age bands, order-size groups. |
| `pd.qcut()` | Bins with equal counts | `pd.qcut(df["total_spent"], 4, labels=["Q1", "Q2", "Q3", "Q4"])` | Quartiles. Like SQL `NTILE`. |
| `.map()` | Swaps values using a dictionary | `df["region"].map({"E": "East", "W": "West"})` | Code → label lookups. |
| `.apply()` | Runs a function on each value or row | `df["name"].apply(lambda x: x.split()[0])` | Custom logic nothing built-in handles. **Slow on big data**, so prefer built-ins. |
| `.assign()` | Adds columns in a chain | `df.assign(month=df["order_date"].dt.month)` | Tidy multi-step code. |

---

## 11. Grouping and summarizing

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.groupby().sum()` (also `.mean()`, `.count()`, `.size()`) | One result per group | `df.groupby("region")["amount"].sum()` | "Total by X." Like SQL `GROUP BY`. |
| `.groupby().agg()` | Several summaries at once | `df.groupby("member_casual").agg(rides=("ride_id", "count"), avg_min=("ride_length_min", "mean"))` | Your Cyclistic comparisons in one step. |
| `.reset_index()` | Turns the group labels back into a normal column | `df.groupby("region")["amount"].sum().reset_index()` | Makes results easier to chart, merge, and save. |
| `.pivot_table()` | Rows × columns summary table | `df.pivot_table(index="day_of_week", columns="member_casual", values="ride_id", aggfunc="count")` | Side-by-side comparisons. Same as an Excel pivot table. |
| `pd.crosstab()` | Counts for two categories | `pd.crosstab(df["region"], df["category"], normalize="index")` | Quick count or % tables. |
| `.median()` | Middle value | `df.groupby("region")["amount"].median()` | Better than mean when there are outliers. |
| `.quantile(q)` | Percentile | `df["amount"].quantile(0.9)` | "Top 10% of orders start at $X." |
| `.corr()` | Correlation between number columns | `df[["price", "qty"]].corr()` | Do two things move together? |

---

## 12. Sorting and ranking

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.sort_values()` | Sorts rows | `df.sort_values("amount", ascending=False)` | Like SQL `ORDER BY`. |
| `.nlargest(n, col)` / `.nsmallest()` | Top / bottom n rows | `df.nlargest(10, "total_spent")` | Top 10 lists in one step. |
| `.rank()` | Rank each value | `df["amount"].rank(ascending=False)` | Like SQL `RANK()`. |
| `.groupby().head(n)` | First n rows per group (after sorting) | `df.sort_values("sales", ascending=False).groupby("region").head(3)` | Top 3 per group. Like SQL `QUALIFY ROW_NUMBER() <= 3`. |
| `.reindex()` | Puts rows in a custom order | `pivot.reindex(["Monday", "Tuesday", ..., "Sunday"])` | Days of the week in real order, not alphabetical. |

---

## 13. Time series: trends and changes

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.resample("D")` (or "W", "M") | Groups a date index by period | `df.set_index("order_date").resample("M")["amount"].sum()` | Daily/weekly/monthly totals, including empty periods. |
| `.shift(1)` | Value from the previous row | `monthly["prev"] = monthly["sales"].shift(1)` | Like SQL `LAG`. |
| `.pct_change()` | % change from the previous row | `monthly["sales"].pct_change() * 100` | Month-over-month growth in one step. |
| `.diff()` | Difference from the previous row | `monthly["sales"].diff()` | Change in raw numbers. |
| `.cumsum()` | Running total | `daily["amount"].cumsum()` | Year-to-date totals. |
| `.rolling(n).mean()` | Moving average | `daily["amount"].rolling(7).mean()` | Smooth noisy daily data. |

---

## 14. Combining tables

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `pd.merge(how="inner")` | Keeps only matches | `orders.merge(customers, on="customer_id", how="inner")` | Like SQL `INNER JOIN`. |
| `pd.merge(how="left")` | Keeps all rows from the left table | `customers.merge(orders, on="customer_id", how="left")` | Like SQL `LEFT JOIN`. |
| `indicator=True` | Adds a column showing where each row matched | `merge(..., how="left", indicator=True)` then filter `_merge == "left_only"` | "Customers who never ordered." |
| `left_on` / `right_on` | Join on columns with different names | `merge(a, b, left_on="cust_id", right_on="customer_id")` | When the key isn't named the same. |
| `pd.concat()` | Stacks tables | `pd.concat([jan, feb, mar])` | Like SQL `UNION ALL`. |

**Merge tip:** check `len()` before and after. If the row count jumped, the key wasn't unique and rows got duplicated.

---

## 15. Reshaping tables

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.melt()` | Wide → long (columns become rows) | `df.melt(id_vars="region", var_name="month", value_name="sales")` | Excel-style tables with a column per month become chart-ready. |
| `.pivot()` | Long → wide | `df.pivot(index="region", columns="month", values="sales")` | Make a readable report table. |
| `.set_index()` / `.reset_index()` | Move a column into / out of the row labels | `df.set_index("order_date")` | Needed for `resample()`, and for cleaner output. |
| `.T` | Flips rows and columns | `summary.T` | Make a wide summary easier to read. |

---

## 16. Charts

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `.plot(kind="bar")` | Bar chart | `by_region.plot(kind="bar")` | Compare groups. |
| `.plot(kind="barh")` | Horizontal bar | `top10.plot(kind="barh")` | Long labels, like station names. |
| `.plot(kind="line")` | Line chart | `monthly.plot(kind="line", marker="o")` | Trends over time. |
| `.plot(kind="hist", bins=30)` | Histogram | `df["ride_length_min"].plot(kind="hist", bins=30)` | See how values are spread out. |
| `.plot(kind="scatter", x=, y=)` | Scatter plot | `df.plot(kind="scatter", x="price", y="qty")` | Relationship between two numbers. |
| `.plot(kind="box")` | Box plot | `df.boxplot(column="amount", by="region")` | Compare spreads and spot outliers. |
| `plt.title()`, `plt.xlabel()`, `plt.ylabel()` | Labels | `plt.title("Casual riders take longer rides")` | Titles should state the takeaway. |
| `plt.xticks(rotation=45)` | Tilt axis labels | `plt.xticks(rotation=45)` | Stop long labels from overlapping. |
| `plt.tight_layout()` | Fixes cramped spacing | `plt.tight_layout()` | Call before saving. |
| `plt.savefig()` | Saves the chart as an image | `plt.savefig("chart.png", dpi=150)` | For GitHub, slides, reports. Call **before** `plt.show()`. |
| `color=` | Sets colors | `.plot(kind="bar", color=["#1f77b4", "#ff7f0e"])` | Keep group colors consistent across charts. |

For nicer-looking charts with less code, look into **seaborn** (`import seaborn as sns`), e.g. `sns.barplot(data=df, x="day_of_week", y="rides", hue="member_casual")`.

---

## 17. Connecting to BigQuery

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `bigquery.Client()` | Connects to your project | `client = bigquery.Client(project="case-study-1-511513")` | First step for any BigQuery work in Python. |
| `client.query(sql).to_dataframe()` | Runs SQL, returns a pandas table | `df = client.query("SELECT ...").to_dataframe()` | Heavy lifting in SQL, charts in Python. Needs `db-dtypes` installed. |
| `client.load_table_from_uri()` | Loads files from a bucket into a table | See your Cyclistic load script | Loading CSVs from Cloud Storage with Python. |
| `client.get_table()` | Info about a table | `client.get_table("dataset.table").num_rows` | Confirm a load worked. |

Install: `pip install google-cloud-bigquery db-dtypes`

---

## 18. SQL to pandas translation

| SQL | pandas |
|---|---|
| `SELECT a, b FROM t` | `df[["a", "b"]]` |
| `WHERE x > 5` | `df[df["x"] > 5]` |
| `WHERE x IN (1, 2)` | `df[df["x"].isin([1, 2])]` |
| `WHERE x IS NULL` | `df[df["x"].isna()]` |
| `COUNT(DISTINCT x)` | `df["x"].nunique()` |
| `GROUP BY g` + `SUM(x)` | `df.groupby("g")["x"].sum()` |
| `HAVING SUM(x) > 100` | `s = df.groupby("g")["x"].sum(); s[s > 100]` |
| `ORDER BY x DESC LIMIT 10` | `df.nlargest(10, "x")` |
| `CASE WHEN ... END` | `np.select(...)` or `np.where(...)` |
| `COALESCE(x, 0)` | `df["x"].fillna(0)` |
| `CAST(x AS STRING)` | `df["x"].astype(str)` |
| `INNER JOIN` / `LEFT JOIN` | `pd.merge(..., how="inner")` / `how="left"` |
| `UNION ALL` | `pd.concat([a, b])` |
| `LAG(x) OVER (ORDER BY d)` | `df.sort_values("d")["x"].shift(1)` |
| `SUM(x) OVER (ORDER BY d)` | `df.sort_values("d")["x"].cumsum()` |
| `ROW_NUMBER() OVER (PARTITION BY g ORDER BY x DESC)` | `df.groupby("g")["x"].rank(method="first", ascending=False)` |
| `DATE_TRUNC(d, MONTH)` | `df["d"].dt.to_period("M")` |
| `TIMESTAMP_DIFF(end, start, MINUTE)` | `(df["end"] - df["start"]).dt.total_seconds() / 60` |
