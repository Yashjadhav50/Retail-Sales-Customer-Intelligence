-- Non-destructive cleaning: preserve imported source tables.
USE retail_intelligence;
-- One row per exact geographic observation, not one row per ZIP.
CREATE OR REPLACE VIEW v_geolocation_clean AS
SELECT MIN(geolocation_id) AS geolocation_id, geolocation_zip_code_prefix, geolocation_lat, geolocation_lng, MIN(geolocation_city) AS geolocation_city, MIN(geolocation_state) AS geolocation_state
FROM geolocation GROUP BY geolocation_zip_code_prefix,geolocation_lat,geolocation_lng,BINARY geolocation_city,BINARY geolocation_state;
-- One row per ZIP for safe analytical joins; average observed coordinates.
CREATE OR REPLACE VIEW v_geolocation_zip AS
SELECT geolocation_zip_code_prefix, AVG(geolocation_lat) AS latitude, AVG(geolocation_lng) AS longitude, COUNT(*) AS observation_count FROM v_geolocation_clean GROUP BY geolocation_zip_code_prefix;
-- Retain products even when categories or translations are missing.
CREATE OR REPLACE VIEW v_products_clean AS
SELECT p.*, COALESCE(NULLIF(TRIM(t.product_category_name_english),''),NULLIF(TRIM(p.product_category_name),''),'Unknown') AS category_label FROM products p LEFT JOIN category_translation t ON p.product_category_name=t.product_category_name;
-- Missing delivery dates remain NULL; distinguish delivered and late orders.
CREATE OR REPLACE VIEW v_orders_clean AS
SELECT o.*, CASE WHEN order_status='delivered' AND order_delivered_customer_date IS NOT NULL THEN DATEDIFF(order_delivered_customer_date,order_purchase_timestamp) END AS delivery_days,
CASE WHEN order_status='delivered' AND order_delivered_customer_date IS NOT NULL THEN CASE WHEN order_delivered_customer_date>order_estimated_delivery_date THEN 1 ELSE 0 END END AS late_delivery_flag FROM orders o;
-- Retain all reviews; aggregate to order grain to prevent join fan-out.
CREATE OR REPLACE VIEW v_reviews_by_order AS
SELECT order_id, AVG(review_score) AS avg_review_score, COUNT(*) AS review_count FROM order_reviews WHERE review_score BETWEEN 1 AND 5 GROUP BY order_id;
SELECT (SELECT COUNT(*) FROM geolocation) AS raw_geo_rows,(SELECT COUNT(*) FROM v_geolocation_clean) AS clean_geo_rows,(SELECT COUNT(*) FROM v_geolocation_zip) AS distinct_zip_prefixes;
SELECT COUNT(*) AS clean_products, SUM(category_label='Unknown') AS unknown_categories FROM v_products_clean;
SELECT order_status, COUNT(*) AS orders_count, SUM(late_delivery_flag=1) AS late_deliveries FROM v_orders_clean GROUP BY order_status;
