# 🍕 Pizza Sales Analysis | MySQL + Power BI

Analysis of one full year (Jan–Dec 2015) of sales from a pizza restaurant: **48,620 order lines, 21,350 orders, 32 pizza types**. I used SQL to answer the business questions and Power BI to build an interactive dashboard, then turned the findings into recommendations.

![Pizza Sales Dashboard](dashboard.png)

## Business questions
1. How much revenue do we make, and what are our key KPIs?
2. When are we busiest: which days, months and hours?
3. Which pizza categories and sizes drive revenue?
4. Which pizzas are best and worst sellers?
5. *(Advanced)* How concentrated is revenue? How big are orders? Do weekends perform better than weekdays?

## Tools & skills
| Tool | Used for |
|---|---|
| **MySQL** | Database and table design, data loading, KPI queries, aggregations, **CTEs, window functions (RANK, LAG, running totals)**, CASE logic |
| **Power BI** | Data import, **DAX measures**, calculated columns, sort-by-column, interactive dashboard |

## Project files
| File | Description |
|---|---|
| `pizza_sales.csv` | Raw dataset (48,620 rows) |
| `01_create_and_load.sql` | Creates `pizza_db` and the table, imports the CSV, runs data-quality checks |
| `02_analysis_queries.sql` | 21 business queries: KPIs, trends, mix, best/worst sellers + 6 advanced queries |
| `Pizza_Sales_Dashboard.pbix` | Power BI dashboard |
| `dashboard.png` | Dashboard screenshot |

## Key KPIs
| Total Revenue | Total Orders | Avg Order Value | Pizzas Sold | Avg Pizzas / Order |
|---|---|---|---|---|
| **$817,860** | **21,350** | **$38.31** | **49,574** | **2.32** |

## Key findings
**When are customers ordering?**
- **Friday is the busiest day** (3,538 orders) and **Sunday the quietest** (2,624), about 35% lower.
- There are two daily peaks: **lunch, 12–1 PM** (about 4,975 orders across those two hours) and **dinner, 5–7 PM**. The busiest single slot is Thursday 1 PM, with 8.4 orders per hour on average.
- **July is the best month** ($72.6K revenue). **September–October is the weakest stretch** ($64.2K and $64.0K).
- An average weekday earns **$2,344/day**, compared with **$2,138/day at weekends** (about 9% lower).

**What are customers buying?**
- Revenue is spread evenly across categories: Classic 26.9%, Supreme 25.5%, Chicken 24.0%, Veggie 23.7%.
- **Large pizzas bring in 45.9% of revenue.** XL and XXL together contribute only **1.8%**, and only **28 XXL pizzas** were sold all year.
- **Top earners:** Thai Chicken ($43.4K), Barbecue Chicken ($42.8K) and California Chicken ($41.4K). Chicken pizzas take the top 3 spots.
- **Weakest pizza:** The Brie Carre, last in both revenue ($11.6K) and quantity sold (490).

**Advanced analysis (SQL CTEs and window functions)**
- **Pareto:** 21 of the 32 pizza types make up 80% of revenue, so the other 11 pizzas bring in only about 20%.
- **Order size:** **38% of orders contain only one pizza**, yet they bring in just 16.4% of revenue. Orders with 3–4 pizzas are 29.6% of orders but **44.6% of revenue**.

## Recommendations
1. **Staff and prep for the peaks:** schedule extra kitchen and delivery staff for 12–1 PM and 5–7 PM, especially Thursday and Friday.
2. **Upsell single-pizza orders:** a "second pizza" or combo deal targets the 38% of orders with only one pizza.
3. **Review the menu tail:** consider removing or reworking the Brie Carre and the XXL size. Both use menu space and ingredients while adding very little revenue.
4. **Fix the slow periods:** run Sunday and September–October promotions to lift the weakest days and months.
5. **Push the chicken range:** feature the top 3 chicken pizzas in marketing and in combos.

## How to run
1. Run `01_create_and_load.sql` in MySQL Workbench. It creates `pizza_db` and the `pizza_sales` table, imports `pizza_sales.csv` with `LOAD DATA LOCAL INFILE` (update the file path if needed), and runs data-quality checks (48,620 rows, no nulls).
2. Run `02_analysis_queries.sql` to reproduce every result.
3. Open `Pizza_Sales_Dashboard.pbix` in Power BI Desktop.

## Author
**Dipanshu Chauhan**
[LinkedIn](https://www.linkedin.com/in/dipanshu-chauhan-964919292/) · [GitHub](https://github.com/Dipanshu362377)

---
*Dataset: public Pizza Sales dataset (Kaggle).*
