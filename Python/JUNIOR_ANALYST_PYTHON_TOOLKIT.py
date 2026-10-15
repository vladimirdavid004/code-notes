"""
============================================================
JUNIOR ANALYST PYTHON TOOLKIT (pandas)
Reusable patterns for the questions analysts get asked in
almost any industry. Mirrors the SQL toolkit, plus loading,
cleaning, and charts.

HOW TO USE: copy the section you need into a notebook
(Kaggle, Colab, Jupyter) and swap the placeholder names:
    orders.csv               -> your file
    order_id, customer_id    -> your ID columns
    order_date               -> your date column
    amount                   -> the number you're measuring
    category, region         -> whatever you're grouping by

Install once (in a terminal, not inside Python):
    pip install pandas matplotlib
============================================================
"""

import glob

import matplotlib.pyplot as plt
import pandas as pd


# ------------------------------------------------------------
# PART 1: LOADING DATA
# ------------------------------------------------------------

# 1. Load one CSV.
#    parse_dates turns the date column into real dates instead of text.
df = pd.read_csv("orders.csv", parse_dates=["order_date"])

# 2. Load MANY CSVs and stack them into one table
#    (the Python version of the BigQuery wildcard load).
files = sorted(glob.glob("data/*.csv"))
df = pd.concat((pd.read_csv(f) for f in files), ignore_index=True)
df["order_date"] = pd.to_datetime(df["order_date"])

# 3. Load an Excel file (a specific sheet).
# df = pd.read_excel("report.xlsx", sheet_name="Sheet1")

# 4. Pull a BigQuery query straight into pandas.
#    Needs: pip install google-cloud-bigquery db-dtypes
# from google.cloud import bigquery
# client = bigquery.Client(project="your-project-id")
# df = client.query("SELECT * FROM `project.dataset.orders` LIMIT 1000").to_dataframe()


# ------------------------------------------------------------
# PART 2: GET TO KNOW A NEW TABLE
# ------------------------------------------------------------

# 5. Preview rows and see column names and types.
print(df.head(20))
df.info()                    # column types and non-null counts

# 6. How big is it, and what date range does it cover?
print("Rows:", len(df))
print("Unique customers:", df["customer_id"].nunique())
print("Date range:", df["order_date"].min(), "to", df["order_date"].max())

# 7. What values does a category column have, and how common is each?
print(df["category"].value_counts())

# 8. Quick stats for every number column (min, max, mean, quartiles).
print(df.describe())


# ------------------------------------------------------------
# PART 3: DATA QUALITY CHECKS AND CLEANING
# ------------------------------------------------------------

# 9. Missing values per column.
print(df.isna().sum())

# 10. Duplicate IDs.
dupes = df[df.duplicated(subset="order_id", keep=False)]
print("Duplicate rows:", len(dupes))

# 11. Outliers: negative or suspiciously large values.
print(df[df["amount"] < 0])
print(df["amount"].median())

# 12. A typical cleaning pass. Work on a copy so the raw data stays untouched.
clean = df.copy()
rows_before = len(clean)

clean = clean.drop_duplicates(subset="order_id")          # remove duplicate IDs
clean = clean.dropna(subset=["customer_id", "amount"])    # drop rows missing key fields
clean = clean[clean["amount"] > 0]                        # drop zero/negative amounts
clean["region"] = clean["region"].str.strip().str.title() # 'ny ' -> 'Ny', fixes spacing/case

# New calculated columns (like the Cyclistic ride_length / day_of_week columns).
clean["month"] = clean["order_date"].dt.to_period("M").astype(str)   # '2025-07'
clean["day_of_week"] = clean["order_date"].dt.day_name()             # 'Monday'
clean["hour"] = clean["order_date"].dt.hour

# Log how many rows each cleaning pass removed. Great for your write-up.
print(f"Rows before: {rows_before}, after: {len(clean)}, "
      f"removed: {rows_before - len(clean)} ({100 * (rows_before - len(clean)) / rows_before:.1f}%)")


# ------------------------------------------------------------
# PART 4: THE EVERYDAY BUSINESS QUESTIONS
# ------------------------------------------------------------

# 13. "What are total sales by region?"
by_region = (
    clean.groupby("region")
    .agg(orders=("order_id", "count"),
         total_amount=("amount", "sum"),
         avg_order=("amount", "mean"))
    .sort_values("total_amount", ascending=False)
    .round(2)
)
print(by_region)

# 14. "What percent of the total does each region make up?"
by_region["pct_of_total"] = (100 * by_region["total_amount"] / by_region["total_amount"].sum()).round(1)
print(by_region)

# 15. "How are we trending month to month?" plus month-over-month % change.
monthly = clean.groupby("month")["amount"].sum().to_frame("total_amount")
monthly["prev_month"] = monthly["total_amount"].shift(1)
monthly["pct_change"] = (monthly["total_amount"].pct_change() * 100).round(1)
print(monthly)

# 16. "Who are our top 10 customers?"
top_customers = (
    clean.groupby("customer_id")["amount"]
    .agg(orders="count", total_spent="sum")
    .nlargest(10, "total_spent")
)
print(top_customers)

# 17. "Top 3 categories IN EACH region."
top3 = (
    clean.groupby(["region", "category"])["amount"].sum()
    .reset_index()
    .sort_values(["region", "amount"], ascending=[True, False])
    .groupby("region")
    .head(3)
)
print(top3)

# 18. Running total and 7-day moving average by day.
daily = clean.set_index("order_date").resample("D")["amount"].sum().to_frame("daily_amount")
daily["running_total"] = daily["daily_amount"].cumsum()
daily["avg_7_day"] = daily["daily_amount"].rolling(7).mean().round(2)
print(daily.tail(14))


# ------------------------------------------------------------
# PART 5: SEGMENTING AND COMPARING
# ------------------------------------------------------------

# 19. Bucket a number into groups (order size, age band, tenure).
clean["order_size"] = pd.cut(
    clean["amount"],
    bins=[0, 25, 100, 500, float("inf")],
    labels=["Under $25", "$25-$99", "$100-$499", "$500+"],
    right=False,
)
print(clean["order_size"].value_counts().sort_index())

# 20. Side-by-side comparison table (a pivot), like member vs casual by day of week.
pivot = clean.pivot_table(
    index="day_of_week",
    columns="category",
    values="amount",
    aggfunc="count",
    fill_value=0,
)
day_order = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
pivot = pivot.reindex(day_order)
print(pivot)


# ------------------------------------------------------------
# PART 6: COMBINING TABLES
# ------------------------------------------------------------

customers = pd.read_csv("customers.csv", parse_dates=["signup_date"])

# 21. Add customer details to orders (like a SQL JOIN).
merged = clean.merge(customers, on="customer_id", how="inner")

# 22. "Which customers signed up but never ordered?" (like a LEFT JOIN ... IS NULL)
check = customers.merge(clean[["customer_id"]].drop_duplicates(),
                        on="customer_id", how="left", indicator=True)
never_ordered = check[check["_merge"] == "left_only"].drop(columns="_merge")
print(never_ordered)


# ------------------------------------------------------------
# PART 7: CUSTOMER BEHAVIOR
# ------------------------------------------------------------

# 23. New vs repeat customers.
order_counts = clean.groupby("customer_id").size()
customer_type = order_counts.apply(lambda n: "One-time" if n == 1 else "Repeat")
print(customer_type.value_counts(normalize=True).mul(100).round(1))

# 24. Customers who haven't ordered in 90+ days (churn risk list).
last_order = clean.groupby("customer_id")["order_date"].max()
days_since = (pd.Timestamp.today() - last_order).dt.days
churn_risk = days_since[days_since >= 90].sort_values(ascending=False)
print(churn_risk)


# ------------------------------------------------------------
# PART 8: CHARTS
# ------------------------------------------------------------

# 25. Bar chart: totals by group.
by_region["total_amount"].plot(kind="bar", title="Total Sales by Region")
plt.ylabel("Total amount")
plt.tight_layout()
plt.savefig("sales_by_region.png", dpi=150)   # saves a PNG for GitHub or slides
plt.show()

# 26. Line chart: trend over time.
monthly["total_amount"].plot(kind="line", marker="o", title="Monthly Sales Trend")
plt.ylabel("Total amount")
plt.xticks(rotation=45)
plt.tight_layout()
plt.savefig("monthly_trend.png", dpi=150)
plt.show()

# 27. Grouped bar chart: comparing two groups side by side (member vs casual style).
pivot.plot(kind="bar", title="Orders by Day of Week and Category")
plt.ylabel("Orders")
plt.tight_layout()
plt.savefig("day_of_week_comparison.png", dpi=150)
plt.show()


# ------------------------------------------------------------
# PART 9: SAVING RESULTS
# ------------------------------------------------------------

# 28. Save a cleaned table or a summary for Excel, Tableau, or a teammate.
clean.to_csv("orders_clean.csv", index=False)
by_region.to_csv("sales_by_region.csv")

# 29. Several summaries in one Excel file, one per tab (needs: pip install openpyxl).
with pd.ExcelWriter("summary.xlsx") as writer:
    by_region.to_excel(writer, sheet_name="By Region")
    monthly.to_excel(writer, sheet_name="Monthly")
    top_customers.to_excel(writer, sheet_name="Top Customers")
