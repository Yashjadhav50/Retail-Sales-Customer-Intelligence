-- Retail Sales & Customer Intelligence | MySQL 8.0.46
USE retail_intelligence;
-- Inspect existing indexes before adding any.
SHOW INDEX FROM orders;
-- Benchmark a selective date-range report. EXPLAIN ANALYZE executes the SELECT.
-- Save the BEFORE execution plan and actual times.
EXPLAIN ANALYZE
SELECT COUNT(*) AS delivered_orders
FROM orders
WHERE order_status='delivered'
 AND order_purchase_timestamp >= '2018-01-01'
 AND order_purchase_timestamp < '2018-02-01';

-- Add a composite index only if our named index is absent.
-- Equality column first, then date-range column.
SET @index_sql = IF(EXISTS(SELECT 1 FROM information_schema.statistics
 WHERE table_schema=DATABASE() AND table_name='orders'
 AND index_name='idx_orders_status_purchase'),
 'SELECT ''Index already exists'' AS info',
 'CREATE INDEX idx_orders_status_purchase ON orders(order_status, order_purchase_timestamp)');
PREPARE idx_stmt FROM @index_sql;
EXECUTE idx_stmt;
DEALLOCATE PREPARE idx_stmt;
ANALYZE TABLE orders;

-- AFTER: same query, same date range. Compare access path, rows and actual time.
EXPLAIN ANALYZE
SELECT COUNT(*) AS delivered_orders
FROM orders
WHERE order_status='delivered'
 AND order_purchase_timestamp >= '2018-01-01'
 AND order_purchase_timestamp < '2018-02-01';

-- Confirm the result and index definition.
SELECT COUNT(*) AS delivered_orders FROM orders
WHERE order_status='delivered' AND order_purchase_timestamp >= '2018-01-01'
 AND order_purchase_timestamp < '2018-02-01';
SHOW INDEX FROM orders WHERE Key_name='idx_orders_status_purchase';
-- Do not claim a speedup until measured. Repeat both plans under comparable
-- cache conditions if benchmarking formally. Indexes consume space and add write cost.
-- Optional rollback (do not execute for normal project setup):
-- DROP INDEX idx_orders_status_purchase ON orders;
