-- =====================================================================
-- Pizza Sales Analysis | Step 2: business questions answered with SQL
-- Database: pizza_db   Table: pizza_sales   Period: Jan–Dec 2015
-- =====================================================================
USE pizza_db;

-- ---------------------------------------------------------------------
-- A. KEY KPIs
-- ---------------------------------------------------------------------
-- A1. Total revenue
SELECT ROUND(SUM(total_price), 2) AS total_revenue FROM pizza_sales;

-- A2. Average order value (revenue / distinct orders)
SELECT ROUND(SUM(total_price) / COUNT(DISTINCT order_id), 2) AS avg_order_value FROM pizza_sales;

-- A3. Total pizzas sold
SELECT SUM(quantity) AS total_pizzas_sold FROM pizza_sales;

-- A4. Total orders
SELECT COUNT(DISTINCT order_id) AS total_orders FROM pizza_sales;

-- A5. Average pizzas per order
SELECT ROUND(SUM(quantity) / COUNT(DISTINCT order_id), 2) AS avg_pizzas_per_order FROM pizza_sales;

-- ---------------------------------------------------------------------
-- B. TRENDS
-- ---------------------------------------------------------------------
-- B1. Orders by day of week
SELECT DAYNAME(order_date) AS order_day, COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales
GROUP BY DAYNAME(order_date), DAYOFWEEK(order_date)
ORDER BY DAYOFWEEK(order_date);

-- B2. Orders and revenue by month
SELECT MONTHNAME(order_date) AS month_name,
       COUNT(DISTINCT order_id) AS total_orders,
       ROUND(SUM(total_price), 2) AS revenue
FROM pizza_sales
GROUP BY MONTHNAME(order_date), MONTH(order_date)
ORDER BY MONTH(order_date);

-- B3. Orders by hour of day
SELECT HOUR(order_time) AS order_hour, COUNT(DISTINCT order_id) AS total_orders
FROM pizza_sales
GROUP BY HOUR(order_time)
ORDER BY order_hour;

-- ---------------------------------------------------------------------
-- C. CATEGORY & SIZE MIX
-- ---------------------------------------------------------------------
-- C1. % of revenue by pizza category
SELECT pizza_category,
       ROUND(SUM(total_price), 2) AS revenue,
       ROUND(SUM(total_price) * 100 / (SELECT SUM(total_price) FROM pizza_sales), 2) AS pct_of_revenue
FROM pizza_sales
GROUP BY pizza_category
ORDER BY revenue DESC;

-- C2. % of revenue by pizza size
SELECT pizza_size,
       ROUND(SUM(total_price), 2) AS revenue,
       ROUND(SUM(total_price) * 100 / (SELECT SUM(total_price) FROM pizza_sales), 2) AS pct_of_revenue
FROM pizza_sales
GROUP BY pizza_size
ORDER BY FIELD(pizza_size, 'S', 'M', 'L', 'XL', 'XXL');

-- C3. Pizzas sold by category
SELECT pizza_category, SUM(quantity) AS pizzas_sold
FROM pizza_sales
GROUP BY pizza_category
ORDER BY pizzas_sold DESC;

-- ---------------------------------------------------------------------
-- D. BEST & WORST SELLERS
-- ---------------------------------------------------------------------
-- D1. Top 5 pizzas by revenue
SELECT pizza_name, ROUND(SUM(total_price), 2) AS revenue
FROM pizza_sales GROUP BY pizza_name ORDER BY revenue DESC LIMIT 5;

-- D2. Bottom 5 pizzas by revenue
SELECT pizza_name, ROUND(SUM(total_price), 2) AS revenue
FROM pizza_sales GROUP BY pizza_name ORDER BY revenue ASC LIMIT 5;

-- D3. Top 5 pizzas by quantity sold
SELECT pizza_name, SUM(quantity) AS pizzas_sold
FROM pizza_sales GROUP BY pizza_name ORDER BY pizzas_sold DESC LIMIT 5;

-- D4. Bottom 5 pizzas by quantity sold
SELECT pizza_name, SUM(quantity) AS pizzas_sold
FROM pizza_sales GROUP BY pizza_name ORDER BY pizzas_sold ASC LIMIT 5;

-- =====================================================================
-- E. ADVANCED ANALYSIS (CTEs + window functions)
-- =====================================================================
-- E1. Rank every pizza inside its own category (window function)
SELECT pizza_category, pizza_name, revenue,
       RANK() OVER (PARTITION BY pizza_category ORDER BY revenue DESC) AS rank_in_category
FROM (
    SELECT pizza_category, pizza_name, ROUND(SUM(total_price), 2) AS revenue
    FROM pizza_sales
    GROUP BY pizza_category, pizza_name
) t
ORDER BY pizza_category, rank_in_category;

-- E2. Month-over-month revenue growth + running total (CTE + LAG + SUM OVER)
WITH monthly AS (
    SELECT MONTH(order_date) AS month_no,
           MONTHNAME(order_date) AS month_name,
           SUM(total_price) AS revenue
    FROM pizza_sales
    GROUP BY MONTH(order_date), MONTHNAME(order_date)
)
SELECT month_name,
       ROUND(revenue, 2) AS revenue,
       ROUND((revenue - LAG(revenue) OVER (ORDER BY month_no)) * 100
             / LAG(revenue) OVER (ORDER BY month_no), 2) AS mom_growth_pct,
       ROUND(SUM(revenue) OVER (ORDER BY month_no), 2) AS running_total
FROM monthly
ORDER BY month_no;

-- E3. Peak-time heatmap: average orders per day for each weekday x hour slot
WITH hourly AS (
    SELECT order_date, DAYOFWEEK(order_date) AS dow, DAYNAME(order_date) AS day_name,
           HOUR(order_time) AS hr, COUNT(DISTINCT order_id) AS orders
    FROM pizza_sales
    GROUP BY order_date, DAYOFWEEK(order_date), DAYNAME(order_date), HOUR(order_time)
)
SELECT day_name, hr AS order_hour, ROUND(AVG(orders), 1) AS avg_orders_in_slot
FROM hourly
GROUP BY dow, day_name, hr
ORDER BY avg_orders_in_slot DESC, dow, hr   -- tie-breakers keep the order stable
LIMIT 10;

-- E4. Order-size distribution: how many pizzas do customers buy per order?
WITH order_sizes AS (
    SELECT order_id, SUM(quantity) AS pizzas_in_order, SUM(total_price) AS order_value
    FROM pizza_sales
    GROUP BY order_id
)
SELECT CASE WHEN pizzas_in_order = 1 THEN '1 pizza'
            WHEN pizzas_in_order = 2 THEN '2 pizzas'
            WHEN pizzas_in_order BETWEEN 3 AND 4 THEN '3-4 pizzas'
            ELSE '5+ pizzas' END AS order_size,
       COUNT(*) AS orders,
       ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM order_sizes), 1) AS pct_of_orders,
       ROUND(SUM(order_value) * 100 / (SELECT SUM(order_value) FROM order_sizes), 1) AS pct_of_revenue
FROM order_sizes
GROUP BY 1
ORDER BY MIN(pizzas_in_order);

-- E5. Pareto check: how many pizza types make up 80% of revenue?
WITH pizza_rev AS (
    SELECT pizza_name, SUM(total_price) AS revenue FROM pizza_sales GROUP BY pizza_name
),
cumulative AS (
    SELECT pizza_name, revenue,
           SUM(revenue) OVER (ORDER BY revenue DESC) * 100 / SUM(revenue) OVER () AS cum_pct
    FROM pizza_rev
)
SELECT COUNT(*) AS pizza_types_for_80pct_revenue,
       (SELECT COUNT(*) FROM pizza_rev) AS total_pizza_types
FROM cumulative
WHERE cum_pct <= 80;

-- E6. Weekday vs weekend: average daily revenue and orders
WITH daily AS (
    SELECT order_date,
           CASE WHEN DAYOFWEEK(order_date) IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END AS day_type,
           SUM(total_price) AS revenue, COUNT(DISTINCT order_id) AS orders
    FROM pizza_sales
    GROUP BY order_date
)
SELECT day_type, COUNT(*) AS days,
       ROUND(AVG(revenue), 2) AS avg_daily_revenue,
       ROUND(AVG(orders), 1) AS avg_daily_orders
FROM daily
GROUP BY day_type;
