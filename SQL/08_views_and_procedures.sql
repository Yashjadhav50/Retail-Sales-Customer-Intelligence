-- Retail Sales & Customer Intelligence | MySQL 8.0
USE retail_intelligence;
-- One row per delivered order; aggregate items before joining.
CREATE OR REPLACE VIEW v_delivered_order_sales AS
SELECT o.order_id, o.order_purchase_timestamp, c.customer_unique_id,
 c.customer_state, i.merchandise_revenue_brl, i.freight_brl, i.item_count,
 o.delivery_days, o.late_delivery_flag
FROM v_orders_clean o JOIN customers c ON c.customer_id=o.customer_id
LEFT JOIN (SELECT order_id, SUM(price) AS merchandise_revenue_brl,
 SUM(freight_value) AS freight_brl, COUNT(*) AS item_count
 FROM order_items GROUP BY order_id) i ON i.order_id=o.order_id
WHERE o.order_status='delivered';

CREATE OR REPLACE VIEW v_monthly_sales_kpis AS
SELECT DATE_FORMAT(order_purchase_timestamp,'%Y-%m') AS sales_month,
 COUNT(*) AS delivered_orders, COUNT(merchandise_revenue_brl) AS orders_with_items,
 COUNT(DISTINCT customer_unique_id) AS unique_buyers,
 ROUND(SUM(merchandise_revenue_brl),2) AS revenue_brl,
 ROUND(AVG(merchandise_revenue_brl),2) AS average_order_value_brl,
 ROUND(100*AVG(late_delivery_flag),2) AS late_delivery_pct
FROM v_delivered_order_sales GROUP BY sales_month;

CREATE OR REPLACE VIEW v_state_delivery_kpis AS
SELECT customer_state, COUNT(*) AS delivered_orders,
 COUNT(late_delivery_flag) AS valid_delivery_records,
 SUM(late_delivery_flag=1) AS late_deliveries,
 ROUND(100*AVG(late_delivery_flag),2) AS late_delivery_pct,
 ROUND(AVG(delivery_days),2) AS avg_delivery_days
FROM v_delivered_order_sales GROUP BY customer_state;

-- Reusable parameterized sales report; end date is inclusive.
DROP PROCEDURE IF EXISTS sp_sales_report;
DELIMITER $$
CREATE PROCEDURE sp_sales_report(IN p_start DATE, IN p_end DATE)
READS SQL DATA
BEGIN
 IF p_start IS NULL OR p_end IS NULL OR p_start>p_end THEN
  SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Provide a valid start and end date';
 END IF;
 SELECT COUNT(*) AS delivered_orders, COUNT(merchandise_revenue_brl) AS orders_with_items,
 COUNT(DISTINCT customer_unique_id) AS unique_buyers,
 ROUND(SUM(merchandise_revenue_brl),2) AS revenue_brl,
 ROUND(AVG(merchandise_revenue_brl),2) AS average_order_value_brl,
 ROUND(100*AVG(late_delivery_flag),2) AS late_delivery_pct
 FROM v_delivered_order_sales
 WHERE order_purchase_timestamp>=p_start AND order_purchase_timestamp<DATE_ADD(p_end,INTERVAL 1 DAY);
END$$
DELIMITER ;

SELECT * FROM v_monthly_sales_kpis ORDER BY sales_month;
SELECT * FROM v_state_delivery_kpis ORDER BY late_delivery_pct DESC;
CALL sp_sales_report('2018-01-01','2018-03-31');
