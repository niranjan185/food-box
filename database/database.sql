CREATE DATABASE foodbox;

USE foodbox;

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100),
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    user_type ENUM('customer','delivery','restaurant') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Addresses per customer
CREATE TABLE IF NOT EXISTS customer_addresses (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    label VARCHAR(50) NOT NULL,
    street VARCHAR(255) NOT NULL,
    apartment VARCHAR(100) NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    zip_code VARCHAR(20) NOT NULL,
    country VARCHAR(100) NOT NULL,
    is_default TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_customer_addresses_customer FOREIGN KEY (customer_id) REFERENCES customer(id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_customer_addresses_customer (customer_id),
    INDEX idx_customer_addresses_default (is_default)
);

-- Base entities used across the app
CREATE TABLE IF NOT EXISTS customer (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS delivery (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



-- Menu items offered by restaurants
CREATE TABLE IF NOT EXISTS menu_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    restaurant_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    category VARCHAR(50),
    image_url VARCHAR(255),
    is_available TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_menu_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurant(id) ON DELETE CASCADE ON UPDATE CASCADE,
    INDEX idx_menu_restaurant (restaurant_id),
    INDEX idx_menu_category (category)
);

-- Orders and items
CREATE TABLE IF NOT EXISTS orders (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    restaurant_id INT NOT NULL,
    delivery_partner_id INT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    delivery_address VARCHAR(500) NULL,
    status ENUM('pending', 'confirmed', 'preparing', 'ready', 'out_for_delivery', 'delivered', 'cancelled') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id) REFERENCES customer(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_orders_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurant(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_orders_delivery FOREIGN KEY (delivery_partner_id) REFERENCES delivery(id) ON DELETE SET NULL ON UPDATE CASCADE,
    INDEX idx_orders_customer (customer_id),
    INDEX idx_orders_restaurant (restaurant_id),
    INDEX idx_orders_delivery (delivery_partner_id),
    INDEX idx_orders_status (status)
);

CREATE TABLE IF NOT EXISTS order_items (
    id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT NOT NULL,
    menu_item_id INT NOT NULL,
    quantity INT NOT NULL,
    price_at_time DECIMAL(10,2) NOT NULL,
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_menu FOREIGN KEY (menu_item_id) REFERENCES menu_items(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    INDEX idx_order_items_order (order_id),
    INDEX idx_order_items_menu (menu_item_id)
);

-- Customer cart
CREATE TABLE IF NOT EXISTS cart (
    id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    menu_item_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_cart_customer FOREIGN KEY (customer_id) REFERENCES customer(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_cart_menu FOREIGN KEY (menu_item_id) REFERENCES menu_items(id) ON DELETE CASCADE ON UPDATE CASCADE,
    UNIQUE KEY uniq_cart_customer_item (customer_id, menu_item_id),
    INDEX idx_cart_customer (customer_id)
);
CREATE TABLE IF NOT EXISTS restaurant (
    id INT AUTO_INCREMENT PRIMARY KEY,
    restaurant_name VARCHAR(150) NOT NULL,
    owner_name VARCHAR(100),
    phone VARCHAR(20) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    license_id VARCHAR(100),
    food_commission_id VARCHAR(100),
    -- address VARCHAR(255),
    -- cuisine_type VARCHAR(50),
    -- opening_time TIME NULL,
    -- closing_time TIME NULL,
    -- logo_url VARCHAR(255),
    -- status ENUM('open','closed') DEFAULT 'open',
    is_verified TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO restaurant (restaurant_name, owner_name, email, phone, password, license_id, food_commission_id, address, cuisine_type, opening_time, closing_time, logo_url, status, is_verified)
VALUES
('Demo Restaurant', 'Demo Owner', 'demo.restaurant@example.com', '9999990001', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, '123 Demo Street, City', 'Indian', '09:00:00', '22:00:00', NULL, 'open', 1),
('Food Box Test', 'Test Owner', 'test.restaurant@example.com', '9999990002', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', NULL, NULL, '456 Sample Avenue, City', 'Chinese', '10:00:00', '23:00:00', NULL, 'open', 1);
ALTER TABLE restaurant
    ADD COLUMN email VARCHAR(150) NULL AFTER owner_name,
    ADD COLUMN cuisine_type VARCHAR(50) NULL,
    ADD COLUMN address VARCHAR(255) NULL,
    ADD COLUMN opening_time TIME NULL,
    ADD COLUMN closing_time TIME NULL,
    ADD COLUMN logo_url VARCHAR(255) NULL,
    ADD COLUMN status ENUM('open','closed','busy') DEFAULT 'open';
-- Optional: enforce unique email if desired
ALTER TABLE orders
  ADD COLUMN driver_earning DECIMAL(10,2) DEFAULT 0 AFTER total_amount,
  ADD COLUMN tip_amount DECIMAL(10,2) DEFAULT 0 AFTER driver_earning;
-- ALTER TABLE restaurant ADD UNIQUE KEY uq_restaurant_email (email);
UPDATE orders
SET driver_earning = ROUND(total_amount * 0.10, 2)
WHERE status = 'delivered' AND (driver_earning IS NULL OR driver_earning = 0);


CREATE TABLE reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  restaurant_id INT NOT NULL,
  user_id INT NOT NULL,
  rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE menu_items
  ADD COLUMN diet_type ENUM('veg','non_veg') NOT NULL DEFAULT 'veg';


-- Example aggregated avg per restaurant
SELECT r.id, r.restaurant_name, AVG(rv.rating) AS avg_rating
FROM restaurant r
LEFT JOIN reviews rv ON rv.restaurant_id = r.id
GROUP BY r.id;



UPDATE menu_items SET diet_type = 'non_veg' WHERE name LIKE '%chicken%' OR name LIKE '%mutton%';


ALTER TABLE reviews ADD COLUMN order_id INT NULL;
ALTER TABLE reviews ADD UNIQUE KEY uq_review_per_order_user (order_id, user_id);

ALTER TABLE orders ADD COLUMN delivery_address_id INT NULL;

ALTER TABLE orders ADD COLUMN payment_method VARCHAR(32) NULL;


ALTER TABLE delivery
  ADD COLUMN email VARCHAR(150) NULL,
  ADD COLUMN address VARCHAR(255) NULL,
  ADD COLUMN vehicle_make VARCHAR(100) NULL,
  ADD COLUMN vehicle_model VARCHAR(100) NULL,
  ADD COLUMN license_plate VARCHAR(32) NULL;

ALTER TABLE restaurant
  ADD COLUMN lat DECIMAL(10,7) NULL,
  ADD COLUMN lng DECIMAL(10,7) NULL;

ALTER TABLE customer_addresses
  ADD COLUMN lat DECIMAL(10,7) NULL,
  ADD COLUMN lng DECIMAL(10,7) NULL;

ALTER TABLE restaurant ADD COLUMN is_verified TINYINT(1) NOT NULL DEFAULT 0;


ALTER TABLE orders ADD COLUMN delivery_address_id INT NULL AFTER delivery_address;
CREATE INDEX idx_orders_delivery_address_id ON orders (delivery_address_id);


-- Add this to your database.sql file
-- Customer favorite restaurants
CREATE TABLE IF NOT EXISTS customer_favorite (
  id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  restaurant_id INT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uniq_customer_restaurant (customer_id, restaurant_id),
  INDEX idx_customer (customer_id),
  INDEX idx_restaurant (restaurant_id),
  CONSTRAINT fk_fav_customer FOREIGN KEY (customer_id) REFERENCES customer(id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_fav_restaurant FOREIGN KEY (restaurant_id) REFERENCES restaurant(id)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Add indexes for better performance on the favorites queries
CREATE INDEX idx_favorite_restaurant ON customer_favorite(restaurant_id);
CREATE INDEX idx_favorite_customer_restaurant ON customer_favorite(customer_id, restaurant_id);

-- Support tickets master
CREATE TABLE IF NOT EXISTS support_tickets (
  id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  order_id INT NULL,
  topic VARCHAR(255) NOT NULL,
  message TEXT NOT NULL,
  status ENUM('open','in_progress','resolved','closed') DEFAULT 'open',
  contact_email VARCHAR(255) NOT NULL,
  contact_phone VARCHAR(50) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  -- updated_at optional; backend does not require it
  -- updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_customer (customer_id),
  INDEX idx_order (order_id),
  INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Conversation replies
CREATE TABLE IF NOT EXISTS support_ticket_replies (
  id INT AUTO_INCREMENT PRIMARY KEY,
  ticket_id INT NOT NULL,
  user_id INT NOT NULL,
  user_type ENUM('admin','customer') NOT NULL,
  message TEXT NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_ticket (ticket_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;