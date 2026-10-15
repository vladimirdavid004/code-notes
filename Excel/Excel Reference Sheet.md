[excel_functions_reference.md](https://github.com/user-attachments/files/33508085/excel_functions_reference.md)
# Excel Functions Reference for Data Analysts

A plain-English cheat sheet of the Excel functions and features analysts use most, with what each one does, an example, and when you'd reach for it.

**Version note:** functions marked **(365)** need Microsoft 365 or Excel 2021+. Most also work in Google Sheets. Older Excel versions won't have them, so it's worth knowing the classic alternative listed next to them.

**Placeholder ranges used in examples:** column A = order date, B = customer, C = region, D = category, E = amount. Cyclistic examples use rider type, start and end times, and ride length.

---

## Contents
1. [Basics you need first](#1-basics-you-need-first)
2. [Math and summary functions](#2-math-and-summary-functions)
3. [Conditional summaries (the IFS family)](#3-conditional-summaries-the-ifs-family)
4. [Logic functions](#4-logic-functions)
5. [Lookup functions](#5-lookup-functions)
6. [Dynamic array functions](#6-dynamic-array-functions-365)
7. [Text functions](#7-text-functions)
8. [Date and time functions](#8-date-and-time-functions)
9. [Statistics functions](#9-statistics-functions)
10. [Features that aren't formulas](#10-features-that-arent-formulas)
11. [Error messages and what they mean](#11-error-messages-and-what-they-mean)
12. [Keyboard shortcuts worth learning](#12-keyboard-shortcuts-worth-learning)
13. [Excel to SQL to Python translation](#13-excel-to-sql-to-python-translation)

---

## 1. Basics you need first

| Concept | What it does | Example | Why you'd use it |
|---|---|---|---|
| `=` | Starts every formula | `=E2*1.0625` | Without it, Excel treats your input as text. |
| Cell reference | Points to a cell | `=E2` | Formulas update when the source changes. |
| Range | A block of cells | `E2:E1000` | Feed many cells into one function. |
| Relative reference | Shifts when you copy the formula | `=E2*2` copied down becomes `=E3*2` | The default. Right for most row-by-row math. |
| Absolute reference `$` | Stays locked when copied | `=E2/$H$1` | Dividing everything by one total or rate cell. Press **F4** to add the `$` signs. |
| Mixed reference | Locks only the row or column | `=$A2*B$1` | Grids like a multiplication table or price × quantity matrix. |
| Other sheet | Refers to a cell on another tab | `=Customers!B2` | Keep raw data and calculations on separate tabs. |
| Excel Table (**Ctrl+T**) | Turns a range into a smart table | `=SUM(Orders[Amount])` | Formulas, charts, and pivots grow automatically with new data. Column names make formulas readable. **Do this first with any raw data.** |
| Named range | A name for a cell or range | `=E2*TaxRate` | Readable formulas. Set it in the Name Box (left of the formula bar). |
| `&` | Joins text | `=B2&" - "&C2` | Build labels and keys. |

---

## 2. Math and summary functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `SUM` | Adds values | `=SUM(E2:E1000)` | Totals. |
| `AVERAGE` | Mean | `=AVERAGE(E2:E1000)` | Typical value. Outliers drag it around. |
| `MEDIAN` | Middle value | `=MEDIAN(E2:E1000)` | Better than average when there are outliers. |
| `COUNT` | Counts cells with numbers | `=COUNT(E2:E1000)` | How many numeric entries. |
| `COUNTA` | Counts non-empty cells | `=COUNTA(B2:B1000)` | Row counts, how many filled-in values. |
| `COUNTBLANK` | Counts empty cells | `=COUNTBLANK(C2:C1000)` | Missing-data check. |
| `MIN` / `MAX` | Smallest / largest | `=MAX(A2:A1000)` | Date ranges, spotting outliers. |
| `LARGE` / `SMALL` | The nth largest / smallest | `=LARGE(E2:E1000, 3)` | "Third-biggest order." |
| `ROUND(x, n)` | Rounds to n decimals | `=ROUND(AVERAGE(E2:E1000), 2)` | Clean numbers. Formatting only *displays* fewer decimals; ROUND actually changes the value. |
| `ROUNDUP` / `ROUNDDOWN` | Always up / always down | `=ROUNDUP(E2/12, 0)` | Boxes needed, billing increments. |
| `ABS` | Removes the minus sign | `=ABS(F2-E2)` | Size of a variance, ignoring direction. |
| `SUMPRODUCT` | Multiplies ranges row by row, then adds | `=SUMPRODUCT(F2:F100, G2:G100)` | Total revenue from price × quantity columns in one formula. Weighted averages. |
| `SUBTOTAL(9, range)` | Sum that ignores rows hidden by a filter | `=SUBTOTAL(9, E2:E1000)` | Totals that update when you filter. (`9` = SUM, `1` = AVERAGE, `3` = COUNTA.) |
| `AGGREGATE` | Like SUBTOTAL, but can also ignore errors | `=AGGREGATE(9, 6, E2:E1000)` | Sum a column that has #N/A in it. |
| `MOD` | Remainder after dividing | `=MOD(ROW(), 2)=0` | Even/odd rows for banding or sampling. |

---

## 3. Conditional summaries (the IFS family)

These are the workhorses of business reporting. Pattern: **what to add up, then pairs of (range to check, what to look for).**

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `SUMIFS` | Sum with one or more conditions | `=SUMIFS(E:E, C:C, "East", D:D, "Bikes")` | "Total East bike sales." Most-used report formula. |
| `COUNTIFS` | Count with conditions | `=COUNTIFS(RiderType, "casual", DayName, "Saturday")` | "How many casual rides on Saturdays?" |
| `AVERAGEIFS` | Average with conditions | `=AVERAGEIFS(RideLength, RiderType, "member")` | "Average member ride length." |
| `MAXIFS` / `MINIFS` | Max / min with conditions | `=MAXIFS(A:A, B:B, "Acme Co")` | "Most recent order date for this customer." |
| `SUMIF` / `COUNTIF` | Single-condition versions | `=COUNTIF(C:C, "East")` | Older, simpler. The IFS versions do everything these do. |

**Condition tricks:**
- Comparison: `">100"`, `"<>East"` (not equal), `">="&H1` (compare to a cell)
- Wildcards: `"*Lake*"` (contains "Lake"), `"Bk*"` (starts with "Bk")
- Dates: `">="&DATE(2025,1,1)`
- Blanks: `""` for blank, `"<>"` for not blank

---

## 4. Logic functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `IF` | If/else | `=IF(E2>100, "Large", "Small")` | Two-way labels and flags. |
| `IFS` | Several conditions, first true wins | `=IFS(E2<25, "Small", E2<100, "Medium", TRUE, "Large")` | Buckets without nesting IFs. `TRUE` at the end works as "everything else." Like SQL `CASE WHEN`. |
| `SWITCH` | Matches one value to a list of results | `=SWITCH(C2, "E", "East", "W", "West", "Other")` | Code → label translation. |
| `AND` / `OR` / `NOT` | Combine conditions | `=IF(AND(C2="East", E2>50), "Target", "")` | Multi-rule flags. |
| `IFERROR` | Replaces any error with something else | `=IFERROR(E2/F2, 0)` | Hide #DIV/0! and lookup errors in reports. Use carefully; it also hides real mistakes. |
| `IFNA` | Replaces only #N/A | `=IFNA(XLOOKUP(...), "Not found")` | Safer than IFERROR for lookups. |
| `ISBLANK` | TRUE if a cell is empty | `=IF(ISBLANK(C2), "Missing", C2)` | Flag missing data. |
| `ISNUMBER` | TRUE if it's a number | `=ISNUMBER(E2)` | Catch numbers stored as text. |
| `ISTEXT` | TRUE if it's text | `=ISTEXT(E2)` | Same check from the other side. |

---

## 5. Lookup functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `XLOOKUP` **(365)** | Finds a value in one column, returns the matching value from another | `=XLOOKUP(B2, Customers!A:A, Customers!C:C, "Not found")` | Pull customer details into an orders sheet. Like a SQL join. **Learn this one first.** |
| `XLOOKUP` (two-way) | Looks up a row and a column | `=XLOOKUP(H2, A:A, XLOOKUP(I1, B1:M1, B:M))` | Grab a value from a grid by row and column labels. |
| `VLOOKUP` | Older version. Looks in the first column, returns column n | `=VLOOKUP(B2, Customers!A:C, 3, FALSE)` | Still everywhere in older workbooks. **Always use `FALSE`** for exact match. Can't look to the left. |
| `HLOOKUP` | VLOOKUP sideways (searches across a row) | `=HLOOKUP("Q3", A1:E5, 3, FALSE)` | Rare. Data laid out horizontally. |
| `INDEX` | Returns the value at a row/column position | `=INDEX(C2:C100, 5)` | Combined with MATCH, the classic flexible lookup. |
| `MATCH` | Returns the position of a value | `=MATCH("East", C2:C100, 0)` | Feeds INDEX. `0` = exact match. |
| `INDEX` + `MATCH` | Lookup that works in any direction | `=INDEX(Customers!C:C, MATCH(B2, Customers!A:A, 0))` | The pre-XLOOKUP standard. Interviewers still ask about it. |
| `XMATCH` **(365)** | Newer MATCH | `=XMATCH("East", C2:C100)` | Exact match by default. |
| `CHOOSE` | Picks from a list by number | `=CHOOSE(WEEKDAY(A2), "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat")` | Number → label. |
| `INDIRECT` | Builds a reference from text | `=SUM(INDIRECT(H1&"!E:E"))` | Pull from a tab whose name is in a cell. Slows big workbooks; use sparingly. |

---

## 6. Dynamic array functions (365)

These return a whole list that "spills" into the cells below. Write the formula once, in one cell.

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `UNIQUE` | List of unique values | `=UNIQUE(C2:C1000)` | Every region, customer, or station without duplicates. |
| `FILTER` | Rows that match a condition | `=FILTER(A2:E1000, C2:C1000="East", "None")` | Live filtered list on a report tab. Like SQL `WHERE`. |
| `FILTER` (two conditions) | `*` = AND, `+` = OR | `=FILTER(A2:E1000, (C2:C1000="East")*(E2:E1000>100))` | Multi-condition filters. |
| `SORT` | Sorts a range | `=SORT(A2:E1000, 5, -1)` | Sort by column 5, largest first. Like SQL `ORDER BY`. |
| `SORTBY` | Sorts by another range | `=SORTBY(B2:B100, E2:E100, -1)` | Customers sorted by spend. |
| `TAKE` / `DROP` | Keep / remove the first or last n rows | `=TAKE(SORT(A2:E1000, 5, -1), 10)` | Top 10 list in one formula. Like SQL `LIMIT`. |
| `SEQUENCE` | List of numbers | `=SEQUENCE(12)` | Month numbers 1–12, row numbers, date series. |
| `VSTACK` / `HSTACK` | Stack ranges vertically / side by side | `=VSTACK(Jan!A2:E500, Feb!A2:E500)` | Combine monthly tabs. Like SQL `UNION ALL`. |
| `TEXTSPLIT` | Splits text into cells | `=TEXTSPLIT(B2, " ")` | First and last names into two columns. |
| `LET` | Names a value inside a formula | `=LET(total, SUM(E:E), E2/total)` | Shorter, readable formulas that don't repeat calculations. |
| `GROUPBY` / `PIVOTBY` | Group-and-summarize formulas | `=GROUPBY(C2:C1000, E2:E1000, SUM)` | A pivot table written as a formula. Newest 365 versions only. |

**Combine them:** `=SORT(UNIQUE(C2:C1000))` gives an alphabetical list of unique regions. Next to it, `=SUMIFS(E:E, C:C, H2#)` totals each one. The `#` means "the whole spilled list."

---

## 7. Text functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `TRIM` | Removes extra spaces | `=TRIM(C2)` | Hidden spaces break lookups and pivots. **Very common problem.** |
| `CLEAN` | Removes invisible non-printing characters | `=CLEAN(TRIM(C2))` | Data pasted from websites or other systems. |
| `UPPER` / `LOWER` / `PROPER` | All caps / lowercase / Capitalize Each Word | `=PROPER("new york")` → `New York` | Consistent labels. |
| `LEFT` / `RIGHT` | First / last n characters | `=RIGHT(B2, 4)` | Last 4 digits, codes, prefixes. |
| `MID` | Characters from the middle | `=MID(B2, 4, 3)` | Pull a code from inside an ID. |
| `LEN` | Number of characters | `=LEN(B2)<>5` | Find malformed zip codes or IDs. |
| `FIND` / `SEARCH` | Position of text (FIND is case-sensitive) | `=SEARCH("@", B2)` | Locate where to split. |
| `TEXTBEFORE` / `TEXTAFTER` **(365)** | Text before / after a character | `=TEXTAFTER(B2, "@")` | Email domains, splitting names. Much easier than LEFT + FIND. |
| `SUBSTITUTE` | Replaces specific text | `=SUBSTITUTE(E2, "$", "")` | Strip symbols. |
| `REPLACE` | Replaces by position | `=REPLACE(B2, 1, 3, "XXX")` | Mask part of an ID. |
| `CONCAT` / `&` | Joins text | `=CONCAT(B2, "-", C2)` | Build keys for lookups. |
| `TEXTJOIN` | Joins a range with a separator, skipping blanks | `=TEXTJOIN(", ", TRUE, D2:D10)` | All categories in one cell. |
| `TEXT` | Formats a number or date as text | `=TEXT(A2, "yyyy-mm")` | Labels like "2025-07". `"$#,##0"` for money. |
| `VALUE` | Text → number | `=VALUE(E2)` | Fix numbers stored as text (green triangle in the corner). |
| `EXACT` | Case-sensitive comparison | `=EXACT(B2, C2)` | Spot near-duplicates that differ only in case. |

---

## 8. Date and time functions

Excel stores dates as numbers (days since 1900) and times as fractions of a day. That's why date math works with plain `+` and `-`.

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `TODAY()` / `NOW()` | Today's date / date and time | `=TODAY()-A2` | Days since an order. Updates automatically. |
| `DATE(y, m, d)` | Builds a date | `=DATE(2025, 7, 1)` | Use in conditions instead of typing dates as text. |
| `YEAR` / `MONTH` / `DAY` | Pieces of a date | `=MONTH(A2)` | Seasonality, grouping. |
| `HOUR` / `MINUTE` | Pieces of a time | `=HOUR(StartTime)` | Peak hours, commute patterns. |
| `WEEKDAY` | Day number (1 = Sunday by default) | `=WEEKDAY(A2, 2)>5` | Weekend flag. With `2`, Monday = 1 and Sunday = 7. |
| `TEXT(date, "dddd")` | Day name | `=TEXT(A2, "dddd")` → `Monday` | Day-of-week analysis. `"ddd"` gives Mon, `"mmmm"` gives July. |
| `WEEKNUM` | Week of the year | `=WEEKNUM(A2)` | Weekly reporting. |
| `EOMONTH` | Last day of a month | `=EOMONTH(A2, 0)` | Month-end grouping. `EOMONTH(A2, -1)+1` = first day of the month. |
| `EDATE` | Adds months | `=EDATE(A2, 12)` | Renewal dates, contract end dates. |
| `DATEDIF` | Difference in days, months, or years | `=DATEDIF(B2, TODAY(), "m")` | Customer tenure in months. Hidden function; it won't autocomplete but works. |
| `NETWORKDAYS` | Business days between two dates | `=NETWORKDAYS(A2, B2)` | SLA tracking, time to resolve. |
| `WORKDAY` | Date n business days later | `=WORKDAY(A2, 5)` | Due dates that skip weekends. |
| End − Start | Time between timestamps | `=(EndTime-StartTime)*1440` | Ride length in **minutes** (1440 minutes in a day). `*24` gives hours. |

---

## 9. Statistics functions

| Function | What it does | Example | Why you'd use it |
|---|---|---|---|
| `STDEV.S` | Standard deviation (sample) | `=STDEV.S(E2:E1000)` | How spread out values are. |
| `PERCENTILE.INC` | Value at a percentile | `=PERCENTILE.INC(E2:E1000, 0.9)` | "Top 10% of orders start at $X." |
| `QUARTILE.INC` | Quartile values | `=QUARTILE.INC(E2:E1000, 1)` | Spot outliers (below Q1 or above Q3). |
| `RANK.EQ` | Rank of a value | `=RANK.EQ(E2, $E$2:$E$100, 0)` | Leaderboards. `0` = biggest is #1. |
| `CORREL` | Correlation (-1 to 1) | `=CORREL(F2:F100, G2:G100)` | Do two things move together? |
| `FORECAST.LINEAR` | Straight-line prediction | `=FORECAST.LINEAR(13, Sales, MonthNum)` | Simple next-month forecast. |
| `TREND` | Fitted values along a trendline | `=TREND(Sales, MonthNum)` | Draw a trend next to actuals. |
| `MODE.SNGL` | Most common value | `=MODE.SNGL(E2:E1000)` | The typical order amount. |

---

## 10. Features that aren't formulas

| Feature | Where to find it | Why you'd use it |
|---|---|---|
| **PivotTable** | Insert → PivotTable | The #1 analysis tool in Excel. Drag fields into Rows, Columns, and Values for instant "total by X" tables. Like SQL `GROUP BY`. |
| **Group dates in a pivot** | Right-click a date in the pivot → Group | Roll daily dates up to months, quarters, or years. |
| **Show Values As** | Right-click a pivot value → Show Values As | % of total, % of row, running total, rank, with no formulas. |
| **Calculated Field** | PivotTable Analyze → Fields, Items & Sets | Add a calculation like average order value inside the pivot. |
| **PivotChart** | PivotTable Analyze → PivotChart | A chart tied to the pivot that updates with it. |
| **Slicers** | PivotTable Analyze → Insert Slicer | Clickable filter buttons. Connect one to several pivots (right-click → Report Connections) to build a dashboard. |
| **Timeline** | PivotTable Analyze → Insert Timeline | A date slider for pivots. |
| **Conditional Formatting** | Home → Conditional Formatting | Heatmaps (Color Scales), data bars, highlighting duplicates or values over a target. |
| **Sort & Filter** | Data → Filter (**Ctrl+Shift+L**) | Quick exploring without changing the data. |
| **Remove Duplicates** | Data → Remove Duplicates | Delete repeat rows. Work on a copy first. |
| **Text to Columns** | Data → Text to Columns | Split "Last, First" or delimited text into columns. |
| **Flash Fill** | Data → Flash Fill (**Ctrl+E**) | Type one or two examples of the pattern you want, and Excel fills in the rest. |
| **Data Validation** | Data → Data Validation | Dropdown lists and input rules so others can't enter bad data. |
| **Power Query** | Data → Get Data | Load, clean, and combine files with repeatable steps. **Can load a whole folder of CSVs at once** and handle more rows than a sheet allows. Same engine as Power BI. |
| **Freeze Panes** | View → Freeze Panes | Keep headers visible while scrolling. |
| **Goal Seek** | Data → What-If Analysis → Goal Seek | "What price gets us to $50K revenue?" |
| **Charts** | Insert → Charts | Bar (compare), Line (trend), Clustered Column (two groups), Scatter (relationship), Histogram (spread). |
| **Sparklines** | Insert → Sparklines | Tiny trend charts inside cells, one per row. |

---

## 11. Error messages and what they mean

| Error | What it means | Usual fix |
|---|---|---|
| `#N/A` | Lookup couldn't find the value | Check for extra spaces (TRIM), numbers stored as text, or a value that really isn't there. Wrap in `IFNA` for reports. |
| `#VALUE!` | Wrong type, like math on text | Look for text in a number column. Use `VALUE` or clean the data. |
| `#DIV/0!` | Dividing by zero or a blank | `=IF(F2=0, 0, E2/F2)` or `IFERROR`. |
| `#REF!` | The formula points to a deleted cell | Undo, or rebuild the reference. |
| `#NAME?` | Excel doesn't recognize something | Typo in a function name, missing quotes around text, or a 365-only function in older Excel. |
| `#SPILL!` | A dynamic array has no room to spill | Clear the cells below or beside the formula. |
| `#NUM!` | Invalid number in a calculation | Check for negative values where they aren't allowed, or a huge result. |
| `######` | Column too narrow (not really an error) | Widen the column. |

---

## 12. Keyboard shortcuts worth learning

| Shortcut | What it does |
|---|---|
| **Ctrl+T** | Turn data into a Table |
| **Ctrl+Shift+L** | Toggle filters |
| **Ctrl+Arrow** | Jump to the edge of the data |
| **Ctrl+Shift+Arrow** | Select to the edge of the data |
| **Ctrl+Space** / **Shift+Space** | Select the whole column / row |
| **F4** | Add `$` to lock a reference (press again to cycle) |
| **Ctrl+D** | Fill down |
| **Ctrl+E** | Flash Fill |
| **Ctrl+;** | Insert today's date |
| **Ctrl+`** | Show all formulas instead of results |
| **Alt+=** | AutoSum |
| **F2** | Edit the active cell |
| **Ctrl+1** | Format Cells |
| **Alt, N, V** | Insert PivotTable (Windows) |

On a Mac, use **Cmd** for most Ctrl shortcuts. F4 may need **Cmd+T** or **Fn+F4**.

---

## 13. Excel to SQL to Python translation

| Task | Excel | SQL | Python (pandas) |
|---|---|---|---|
| Filter rows | `FILTER` or AutoFilter | `WHERE` | `df[df["x"] > 5]` |
| Unique values | `UNIQUE` | `SELECT DISTINCT` | `df["x"].unique()` |
| Count unique | `=COUNTA(UNIQUE(B2:B1000))` | `COUNT(DISTINCT x)` | `df["x"].nunique()` |
| Total by group | `SUMIFS` or PivotTable | `GROUP BY` + `SUM` | `df.groupby("g")["x"].sum()` |
| Count with conditions | `COUNTIFS` | `COUNTIF()` or `SUM(CASE ...)` | `((df.a == 1) & (df.b == 2)).sum()` |
| If/then labels | `IF` / `IFS` | `CASE WHEN` | `np.where` / `np.select` |
| Look up from another table | `XLOOKUP` | `JOIN` | `pd.merge` |
| Fill blanks | `IF(ISBLANK(...))` | `COALESCE` | `.fillna()` |
| Sort | `SORT` | `ORDER BY` | `.sort_values()` |
| Top 10 | `TAKE(SORT(...), 10)` | `ORDER BY ... LIMIT 10` | `.nlargest(10, "x")` |
| Stack tables | `VSTACK` / Power Query | `UNION ALL` | `pd.concat` |
| Pivot table | PivotTable | `COUNTIF` pivot pattern | `.pivot_table()` |
| Time between dates | `=(End-Start)*1440` | `TIMESTAMP_DIFF` | `(end - start).dt.total_seconds() / 60` |
| Day name | `TEXT(A2, "dddd")` | `FORMAT_TIMESTAMP('%A', ...)` | `.dt.day_name()` |
| Month label | `TEXT(A2, "yyyy-mm")` | `FORMAT_DATE('%Y-%m', ...)` | `.dt.strftime("%Y-%m")` |
| Trim spaces | `TRIM` | `TRIM` | `.str.strip()` |
| Previous row's value | `=E3-E2` | `LAG()` | `.shift(1)` |
| Running total | `=SUM($E$2:E2)` | `SUM() OVER (ORDER BY ...)` | `.cumsum()` |
