CREATE DATABASE IF NOT EXISTS vitmio CHARACTER SET utf8mb4;
USE vitmio;
CREATE TABLE IF NOT EXISTS products (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL UNIQUE,
  category ENUM('Body Care','Face Care','Hair Care') NOT NULL,
  description TEXT,
  price_paise INT UNSIGNED NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  image_key VARCHAR(255),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS orders (
  id INT AUTO_INCREMENT PRIMARY KEY,
  customer_name VARCHAR(120) NOT NULL,
  email VARCHAR(160) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  address TEXT NOT NULL,
  total_paise INT UNSIGNED NOT NULL,
  status ENUM('created','paid') NOT NULL DEFAULT 'created',
  razorpay_order_id VARCHAR(64) UNIQUE,
  razorpay_payment_id VARCHAR(64),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS order_items (
  id INT AUTO_INCREMENT PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  price_paise INT UNSIGNED NOT NULL,
  FOREIGN KEY (order_id) REFERENCES orders(id),
  FOREIGN KEY (product_id) REFERENCES products(id)
);
-- Sample prices and stock: replace with real values
INSERT IGNORE INTO products (name,category,price_paise,stock) VALUES
 ('VeuSoft Cream','Body Care',29900,50),
 ('VeuSoft Lotion','Body Care',34900,50),
 ('VitGLEAM','Body Care',24900,50),
 ('VitBRIGHT','Face Care',39900,50),
 ('TresSoft','Hair Care',29900,50),
 ('A9GEN','Hair Care',49900,50);
