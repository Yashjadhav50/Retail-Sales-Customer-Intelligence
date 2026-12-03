-- Retail Sales & Customer Intelligence | Corrected CSV import
-- Run once on empty tables. If an import fails, stop and inspect before retrying.
-- Disable backslash escaping: source CSV uses doubled quotation marks.
-- Preserve original LF/CRLF line endings for each source file.
USE retail_intelligence;

-- Import customers
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_customers_dataset.csv'
INTO TABLE customers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(customer_id,customer_unique_id,@zip,customer_city,customer_state)
SET customer_zip_code_prefix=LPAD(@zip,5,'0');
SHOW WARNINGS LIMIT 20;

-- Import sellers
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_sellers_dataset.csv'
INTO TABLE sellers
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(seller_id,@zip,seller_city,seller_state)
SET seller_zip_code_prefix=LPAD(@zip,5,'0');
SHOW WARNINGS LIMIT 20;

-- Import category_translation
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/product_category_name_translation.csv'
INTO TABLE category_translation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(product_category_name,product_category_name_english);
SHOW WARNINGS LIMIT 20;

-- Import products
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_products_dataset.csv'
INTO TABLE products
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(product_id,@cat,@n,@d,@p,@w,@l,@h,@width)
SET product_category_name=NULLIF(@cat,''),product_name_length=NULLIF(@n,''),product_description_length=NULLIF(@d,''),product_photos_qty=NULLIF(@p,''),product_weight_g=NULLIF(@w,''),product_length_cm=NULLIF(@l,''),product_height_cm=NULLIF(@h,''),product_width_cm=NULLIF(@width,'');
SHOW WARNINGS LIMIT 20;

-- Import orders
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_orders_dataset.csv'
INTO TABLE orders
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id,customer_id,order_status,order_purchase_timestamp,@approved,@carrier,@delivered,order_estimated_delivery_date)
SET order_approved_at=NULLIF(@approved,''),order_delivered_carrier_date=NULLIF(@carrier,''),order_delivered_customer_date=NULLIF(@delivered,'');
SHOW WARNINGS LIMIT 20;

-- Import order_items
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_order_items_dataset.csv'
INTO TABLE order_items
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id,order_item_id,product_id,seller_id,shipping_limit_date,price,freight_value);
SHOW WARNINGS LIMIT 20;

-- Import order_payments
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_order_payments_dataset.csv'
INTO TABLE order_payments
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(order_id,payment_sequential,payment_type,payment_installments,payment_value);
SHOW WARNINGS LIMIT 20;

-- Import order_reviews
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_order_reviews_dataset.csv'
INTO TABLE order_reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\r\n'
IGNORE 1 LINES
(review_id,order_id,review_score,@title,@message,review_creation_date,review_answer_timestamp)
SET review_comment_title=NULLIF(@title,''),review_comment_message=NULLIF(@message,'');
SHOW WARNINGS LIMIT 20;

-- Import geolocation
LOAD DATA LOCAL INFILE 'C:/Users/YASH/OneDrive/Desktop/Retail-Sales-Customer-Intelligence/Tables/olist_geolocation_dataset.csv'
INTO TABLE geolocation
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' ESCAPED BY ''
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(@zip,geolocation_lat,geolocation_lng,geolocation_city,geolocation_state)
SET geolocation_zip_code_prefix=LPAD(@zip,5,'0');
SHOW WARNINGS LIMIT 20;

-- Exact row counts after import
SELECT 'customers' AS table_name, COUNT(*) AS actual_rows, 99441 AS expected_rows FROM customers
UNION ALL
SELECT 'sellers' AS table_name, COUNT(*) AS actual_rows, 3095 AS expected_rows FROM sellers
UNION ALL
SELECT 'category_translation' AS table_name, COUNT(*) AS actual_rows, 71 AS expected_rows FROM category_translation
UNION ALL
SELECT 'products' AS table_name, COUNT(*) AS actual_rows, 32951 AS expected_rows FROM products
UNION ALL
SELECT 'orders' AS table_name, COUNT(*) AS actual_rows, 99441 AS expected_rows FROM orders
UNION ALL
SELECT 'order_items' AS table_name, COUNT(*) AS actual_rows, 112650 AS expected_rows FROM order_items
UNION ALL
SELECT 'order_payments' AS table_name, COUNT(*) AS actual_rows, 103886 AS expected_rows FROM order_payments
UNION ALL
SELECT 'order_reviews' AS table_name, COUNT(*) AS actual_rows, 99224 AS expected_rows FROM order_reviews
UNION ALL
SELECT 'geolocation' AS table_name, COUNT(*) AS actual_rows, 1000163 AS expected_rows FROM geolocation;
