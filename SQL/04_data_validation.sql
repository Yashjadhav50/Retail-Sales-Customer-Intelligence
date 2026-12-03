-- Retail Intelligence: read-only validation
USE retail_intelligence;
SELECT 'customers' AS table_name, COUNT(*) AS actual_rows, 99441 AS expected_rows FROM customers
UNION ALL SELECT 'sellers',COUNT(*),3095 FROM sellers
UNION ALL SELECT 'category_translation',COUNT(*),71 FROM category_translation
UNION ALL SELECT 'products',COUNT(*),32951 FROM products
UNION ALL SELECT 'orders',COUNT(*),99441 FROM orders
UNION ALL SELECT 'order_items',COUNT(*),112650 FROM order_items
UNION ALL SELECT 'order_payments',COUNT(*),103886 FROM order_payments
UNION ALL SELECT 'order_reviews',COUNT(*),99224 FROM order_reviews
UNION ALL SELECT 'geolocation',COUNT(*),1000163 FROM geolocation;
-- Referential integrity: all counts should be zero.
SELECT 'orders/customer' AS relationship_name,COUNT(*) AS orphan_rows FROM orders o LEFT JOIN customers c ON o.customer_id=c.customer_id WHERE c.customer_id IS NULL
UNION ALL SELECT 'items/order',COUNT(*) FROM order_items i LEFT JOIN orders o ON i.order_id=o.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'items/product',COUNT(*) FROM order_items i LEFT JOIN products p ON i.product_id=p.product_id WHERE p.product_id IS NULL
UNION ALL SELECT 'items/seller',COUNT(*) FROM order_items i LEFT JOIN sellers s ON i.seller_id=s.seller_id WHERE s.seller_id IS NULL
UNION ALL SELECT 'payments/order',COUNT(*) FROM order_payments p LEFT JOIN orders o ON p.order_id=o.order_id WHERE o.order_id IS NULL
UNION ALL SELECT 'reviews/order',COUNT(*) FROM order_reviews r LEFT JOIN orders o ON r.order_id=o.order_id WHERE o.order_id IS NULL;
SELECT COUNT(*) AS orders_count, COUNT(DISTINCT c.customer_unique_id) AS unique_buyers, MIN(o.order_purchase_timestamp) AS first_order, MAX(o.order_purchase_timestamp) AS last_order FROM orders o JOIN customers c ON o.customer_id=c.customer_id;
SELECT order_status,COUNT(*) AS orders_count, SUM(order_delivered_customer_date IS NULL) AS missing_delivery_date FROM orders GROUP BY order_status;
SELECT SUM(product_category_name IS NULL OR TRIM(product_category_name)='') AS missing_category, SUM(product_weight_g IS NULL) AS missing_weight FROM products;
SELECT SUM(review_comment_title IS NULL OR TRIM(review_comment_title)='') AS missing_title, SUM(review_comment_message IS NULL OR TRIM(review_comment_message)='') AS missing_message, SUM(review_score NOT BETWEEN 1 AND 5) AS invalid_scores, COUNT(*)-COUNT(DISTINCT review_id) AS repeated_review_ids FROM order_reviews;
SELECT SUM(price<0) AS negative_price, SUM(freight_value<0) AS negative_freight FROM order_items;
SELECT SUM(payment_value<0) AS negative_payment FROM order_payments;
SELECT SUM(n-1) AS exact_duplicate_geo_rows FROM (SELECT COUNT(*) AS n FROM geolocation GROUP BY geolocation_zip_code_prefix,geolocation_lat,geolocation_lng,BINARY geolocation_city,BINARY geolocation_state HAVING COUNT(*)>1) d;
