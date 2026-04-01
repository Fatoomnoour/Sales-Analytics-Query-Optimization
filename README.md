# Sales Analytics & Query Optimization Project 🚀

## 📌 Project Overview
A comprehensive SQL-based analytics project focused on building a robust Sales Database using **SQL Server (T-SQL)**. The project transforms raw sales data into actionable business insights using advanced querying techniques.
### 🎥 Project Walkthrough & Demo
Below is a video demonstration of the Sales Analytics queries in action, showcasing the data transformation and reporting logic:

<video src="https://github.com/Fatoomnoour/Sales-Analytics-Query-Optimization/issues/1#issue-4188423486" controls="controls" style="max-width: 100%; border-radius: 10px;">
  Your browser does not support the video tag.
</video>

---
## 📋 Definitions & Assumptions
* **Completed Order:** Any order with a status of `'shipped'` or `'delivered'`.
* **Revenue Formula:** Calculated as `SUM(quantity * unit_price * (1 - discount_rate))`.
* **L12M Window:** Last 12 Months analytical window for tracking trends and category performance.

## ⚙️ Execution Flow
1.  **Database Creation:** Execute `CREATE DATABASE SalesAnalytics`.
2.  **Schema Setup:** Run DDL scripts in the order: `customers` -> `products` -> `orders` -> `order_items`.
3.  **Data Ingestion:** Run the provided `INSERT` statements to populate the system.
4.  **Analytics:** Run the views and optimized reports scripts.

## ⚡ Performance Optimization
* **Indexes:** Added `idx_orders_customer` and `idx_orders_date` to speed up heavy joins and date-based filtering.
* **CTEs:** Used Common Table Expressions to pre-aggregate data, avoiding redundant joins in complex reports.

## 📊 Key Reports Included
* Monthly Revenue with Growth (using `LAG` function).
* Category Performance (Orders, Revenue, and AOV).
* Regional Leaderboard (Top products per region using `RANK()`).
