-- =====================================================================
-- Pizza Sales Analysis | Step 1: create the database and import pizza_sales.csv
-- =====================================================================
SET GLOBAL local_infile = 1;

DROP DATABASE IF EXISTS pizza_db;
CREATE DATABASE pizza_db;
USE pizza_db;

CREATE TABLE pizza_sales (
  pizza_id          INT PRIMARY KEY,
  order_id          INT NOT NULL,
  pizza_name_id     VARCHAR(50),
  quantity          INT,
  order_date        DATE,
  order_time        TIME,
  unit_price        DECIMAL(10,2),
  total_price       DECIMAL(10,2),
  pizza_size        VARCHAR(5),
  pizza_category    VARCHAR(20),
  pizza_ingredients VARCHAR(255),
  pizza_name        VARCHAR(100)
);

LOAD DATA LOCAL INFILE 'C:/Users/Dipanshu Chauhan/Desktop/Pizza_Sales_Project/pizza_sales.csv'
INTO TABLE pizza_sales
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- Data quality checks
SELECT COUNT(*) AS rows_loaded FROM pizza_sales;
SELECT COUNT(*) AS null_rows
FROM pizza_sales
WHERE order_id IS NULL OR order_date IS NULL OR total_price IS NULL;
SELECT MIN(order_date) AS first_day, MAX(order_date) AS last_day FROM pizza_sales;
