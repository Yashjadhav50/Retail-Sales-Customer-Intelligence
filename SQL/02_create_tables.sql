-- Retail Sales & Customer Intelligence | MySQL 8.0
USE retail_intelligence;
CREATE TABLE IF NOT EXISTS customers (
 customer_id CHAR(32) PRIMARY KEY, customer_unique_id CHAR(32) NOT NULL,
 customer_zip_code_prefix CHAR(5) NOT NULL, customer_city VARCHAR(100) NOT NULL, customer_state CHAR(2) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS sellers (
 seller_id CHAR(32) PRIMARY KEY, seller_zip_code_prefix CHAR(5) NOT NULL,
 seller_city VARCHAR(100) NOT NULL, seller_state CHAR(2) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS category_translation (
 product_category_name VARCHAR(100) PRIMARY KEY, product_category_name_english VARCHAR(100) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS products (
 product_id CHAR(32) PRIMARY KEY, product_category_name VARCHAR(100),
 product_name_length INT, product_description_length INT, product_photos_qty INT,
 product_weight_g DECIMAL(12,3), product_length_cm DECIMAL(12,3), product_height_cm DECIMAL(12,3), product_width_cm DECIMAL(12,3)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS orders (
 order_id CHAR(32) PRIMARY KEY, customer_id CHAR(32) NOT NULL, order_status VARCHAR(20) NOT NULL,
 order_purchase_timestamp DATETIME NOT NULL, order_approved_at DATETIME,
 order_delivered_carrier_date DATETIME, order_delivered_customer_date DATETIME, order_estimated_delivery_date DATETIME NOT NULL,
 FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS order_items (
 order_id CHAR(32) NOT NULL, order_item_id INT NOT NULL, product_id CHAR(32) NOT NULL, seller_id CHAR(32) NOT NULL,
 shipping_limit_date DATETIME NOT NULL, price DECIMAL(12,2) NOT NULL, freight_value DECIMAL(12,2) NOT NULL,
 PRIMARY KEY(order_id,order_item_id), FOREIGN KEY(order_id) REFERENCES orders(order_id),
 FOREIGN KEY(product_id) REFERENCES products(product_id), FOREIGN KEY(seller_id) REFERENCES sellers(seller_id)
) ENGINE=InnoDB;
CREATE TABLE IF NOT EXISTS order_payments (
 order_id CHAR(32) NOT NULL, payment_sequential INT NOT NULL, payment_type VARCHAR(30) NOT NULL,
 payment_installments INT NOT NULL, payment_value DECIMAL(12,2) NOT NULL,
 PRIMARY KEY(order_id,payment_sequential), FOREIGN KEY(order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;
-- Source review_id is not unique; retain all source records.
CREATE TABLE IF NOT EXISTS order_reviews (
 review_row_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, review_id CHAR(32) NOT NULL,
 order_id CHAR(32) NOT NULL, review_score TINYINT NOT NULL, review_comment_title TEXT, review_comment_message TEXT,
 review_creation_date DATETIME NOT NULL, review_answer_timestamp DATETIME NOT NULL,
 FOREIGN KEY(order_id) REFERENCES orders(order_id)
) ENGINE=InnoDB;
-- ZIP prefixes are not unique; preserve raw geolocation records for cleaning later.
CREATE TABLE IF NOT EXISTS geolocation (
 geolocation_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY, geolocation_zip_code_prefix CHAR(5) NOT NULL,
 geolocation_lat DOUBLE NOT NULL, geolocation_lng DOUBLE NOT NULL, geolocation_city VARCHAR(100) NOT NULL, geolocation_state CHAR(2) NOT NULL
) ENGINE=InnoDB;
SHOW TABLES;
