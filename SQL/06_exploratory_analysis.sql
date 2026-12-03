-- Retail Sales & Customer Intelligence | MySQL 8
USE retail_intelligence;
-- Revenue definition: merchandise value (price), delivered orders only.
-- Freight and payments are separate metrics; no profit inferred.
-- Q1: Order-level KPIs (aggregate items before joining).
WITH item_totals AS (SELECT order_id, SUM(price) AS sales, SUM(freight_value) AS freight FROM order_items GROUP BY order_id)
SELECT COUNT(*) AS delivered_orders, COUNT(i.order_id) AS orders_with_items,
ROUND(SUM(i.sales),2) AS merchandise_revenue_brl,
ROUND(AVG(i.sales),2) AS average_order_value_brl,
ROUND(SUM(i.freight),2) AS freight_brl
FROM orders o LEFT JOIN item_totals i ON o.order_id=i.order_id WHERE o.order_status='delivered';
-- Q2: Monthly sales
SELECT DATE_FORMAT(o.order_purchase_timestamp,'%Y-%m') AS sales_month, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(i.price),2) AS revenue_brl
FROM orders o JOIN order_items i ON o.order_id=i.order_id WHERE o.order_status='delivered' GROUP BY sales_month ORDER BY sales_month;
-- Q3: Category performance
SELECT p.category_label, COUNT(*) AS items_sold, ROUND(SUM(i.price),2) AS revenue_brl FROM order_items i JOIN orders o ON i.order_id=o.order_id JOIN v_products_clean p ON i.product_id=p.product_id WHERE o.order_status='delivered' GROUP BY p.category_label ORDER BY revenue_brl DESC LIMIT 10;
-- Q4: State performance
SELECT c.customer_state, COUNT(DISTINCT o.order_id) AS orders, ROUND(SUM(i.price),2) AS revenue_brl FROM customers c JOIN orders o ON c.customer_id=o.customer_id JOIN order_items i ON o.order_id=i.order_id WHERE o.order_status='delivered' GROUP BY c.customer_state ORDER BY revenue_brl DESC;
-- Q5: Payment method usage (payment rows, not unique orders)
SELECT p.payment_type, COUNT(*) AS payment_records, COUNT(DISTINCT p.order_id) AS orders_using_method, ROUND(SUM(p.payment_value),2) AS payments_brl FROM order_payments p JOIN orders o ON p.order_id=o.order_id WHERE o.order_status='delivered' GROUP BY p.payment_type ORDER BY payments_brl DESC;
-- Q6: Delivery performance
SELECT COUNT(*) AS delivered_orders, COUNT(late_delivery_flag) AS valid_delivery_records, SUM(late_delivery_flag=1) AS late_deliveries, SUM(late_delivery_flag=0) AS on_time_deliveries, ROUND(100*AVG(late_delivery_flag),2) AS late_pct FROM v_orders_clean WHERE order_status='delivered';
-- Q7: Customer satisfaction by delivery status (one row per order)
SELECT CASE WHEN o.late_delivery_flag=1 THEN 'Late' ELSE 'On time' END AS delivery_group, COUNT(*) AS reviewed_orders, ROUND(AVG(r.avg_review_score),2) AS mean_order_rating FROM v_orders_clean o JOIN v_reviews_by_order r ON o.order_id=r.order_id WHERE o.order_status='delivered' AND o.late_delivery_flag IS NOT NULL GROUP BY delivery_group;
