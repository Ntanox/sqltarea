-- create_schema.sql (Creación del esquema y objetos)
-- Asume PostgreSQL 12+

-- Drop to allow re-run
DROP SCHEMA IF EXISTS final_project CASCADE;
CREATE SCHEMA final_project;
SET search_path = final_project, public;

-- TABLAS DIMENSION Y MAESTRAS
CREATE TABLE customers (
  customer_id SERIAL PRIMARY KEY,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  email VARCHAR(255) UNIQUE,
  phone VARCHAR(30),
  created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE categories (
  category_id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT
);

CREATE TABLE suppliers (
  supplier_id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  contact_name VARCHAR(200),
  phone VARCHAR(50)
);

CREATE TABLE products (
  product_id SERIAL PRIMARY KEY,
  sku VARCHAR(50) UNIQUE NOT NULL,
  name VARCHAR(200) NOT NULL,
  category_id INT REFERENCES categories(category_id),
  supplier_id INT REFERENCES suppliers(supplier_id),
  unit_price NUMERIC(12,2) NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT now()
);

CREATE TABLE employees (
  employee_id SERIAL PRIMARY KEY,
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  position VARCHAR(100)
);

CREATE TABLE warehouses (
  warehouse_id SERIAL PRIMARY KEY,
  name VARCHAR(150),
  location TEXT
);

-- INVENTARIO (estado por producto/warehouse)
CREATE TABLE inventory (
  inventory_id SERIAL PRIMARY KEY,
  product_id INT REFERENCES products(product_id),
  warehouse_id INT REFERENCES warehouses(warehouse_id),
  quantity INT NOT NULL DEFAULT 0,
  last_updated TIMESTAMP DEFAULT now(),
  UNIQUE(product_id, warehouse_id)
);

-- TABLAS TRANSACCIONALES
CREATE TABLE orders (
  order_id SERIAL PRIMARY KEY,
  customer_id INT REFERENCES customers(customer_id),
  order_date TIMESTAMP DEFAULT now(),
  status VARCHAR(50) DEFAULT 'CREATED',
  total NUMERIC(14,2) DEFAULT 0
);

CREATE TABLE order_items (
  order_item_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
  product_id INT REFERENCES products(product_id),
  quantity INT NOT NULL,
  unit_price NUMERIC(12,2) NOT NULL,
  line_total NUMERIC(14,2) GENERATED ALWAYS AS (quantity * unit_price) STORED
);

-- PAGOS Y ENVÍOS
CREATE TABLE payments (
  payment_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
  amount NUMERIC(14,2) NOT NULL,
  paid_at TIMESTAMP DEFAULT now(),
  method VARCHAR(50)
);

CREATE TABLE shipments (
  shipment_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
  shipped_at TIMESTAMP,
  carrier VARCHAR(100),
  tracking_number VARCHAR(200)
);

-- COMPRA A PROVEEDOR
CREATE TABLE purchase_orders (
  po_id SERIAL PRIMARY KEY,
  supplier_id INT REFERENCES suppliers(supplier_id),
  po_date TIMESTAMP DEFAULT now(),
  status VARCHAR(50) DEFAULT 'CREATED',
  total NUMERIC(14,2) DEFAULT 0
);

CREATE TABLE purchase_items (
  purchase_item_id SERIAL PRIMARY KEY,
  po_id INT REFERENCES purchase_orders(po_id) ON DELETE CASCADE,
  product_id INT REFERENCES products(product_id),
  quantity INT NOT NULL,
  unit_cost NUMERIC(12,2) NOT NULL,
  line_total NUMERIC(14,2) GENERATED ALWAYS AS (quantity * unit_cost) STORED
);

CREATE TABLE returns (
  return_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  product_id INT REFERENCES products(product_id),
  quantity INT,
  reason TEXT,
  returned_at TIMESTAMP DEFAULT now()
);

-- FACT TABLE (VENTAS)
CREATE TABLE fact_sales (
  sale_id SERIAL PRIMARY KEY,
  order_id INT REFERENCES orders(order_id),
  customer_id INT REFERENCES customers(customer_id),
  product_id INT REFERENCES products(product_id),
  sale_date DATE,
  quantity INT,
  unit_price NUMERIC(12,2),
  revenue NUMERIC(14,2)
);

-- TABLA AUXILIAR DE FECHAS (opcional)
CREATE TABLE dim_date (
  date_id DATE PRIMARY KEY,
  year INT,
  quarter INT,
  month INT,
  day INT,
  weekday INT
);

-- VISTAS (5+)
CREATE VIEW vw_order_totals AS
SELECT o.order_id, o.order_date, c.first_name || ' ' || c.last_name AS customer,
       SUM(oi.line_total) AS order_total
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
LEFT JOIN customers c ON c.customer_id = o.customer_id
GROUP BY o.order_id, o.order_date, customer;

CREATE VIEW vw_daily_revenue AS
SELECT DATE(o.order_date) AS day, SUM(oi.line_total) AS revenue
FROM orders o
JOIN order_items oi ON oi.order_id = o.order_id
GROUP BY DATE(o.order_date)
ORDER BY day DESC;

CREATE VIEW vw_top_products AS
SELECT p.product_id, p.name, SUM(oi.quantity) AS units_sold
FROM order_items oi
JOIN products p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.name
ORDER BY units_sold DESC LIMIT 50;

CREATE VIEW vw_inventory_status AS
SELECT p.product_id, p.name, w.name AS warehouse, i.quantity
FROM inventory i
JOIN products p ON p.product_id = i.product_id
JOIN warehouses w ON w.warehouse_id = i.warehouse_id;

CREATE VIEW vw_customer_orders AS
SELECT c.customer_id, c.first_name, c.last_name, o.order_id, o.order_date, o.status
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id;

-- FUNCIONES
-- Calcula total de un pedido
CREATE OR REPLACE FUNCTION fn_calculate_order_total(p_order_id INT) RETURNS NUMERIC AS $$
DECLARE
  v_total NUMERIC := 0;
BEGIN
  SELECT COALESCE(SUM(line_total),0) INTO v_total FROM order_items WHERE order_id = p_order_id;
  UPDATE orders SET total = v_total WHERE order_id = p_order_id;
  RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- Devuelve stock total disponible para un producto
CREATE OR REPLACE FUNCTION fn_stock_available(p_product_id INT) RETURNS INT AS $$
DECLARE
  v_stock INT := 0;
BEGIN
  SELECT COALESCE(SUM(quantity),0) INTO v_stock FROM inventory WHERE product_id = p_product_id;
  RETURN v_stock;
END;
$$ LANGUAGE plpgsql;

-- PROCEDIMIENTOS (POSTGRES >=11)
CREATE OR REPLACE PROCEDURE sp_reorder_low_stock(min_threshold INT DEFAULT 10)
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO purchase_orders(supplier_id, po_date, status, total)
  SELECT p.supplier_id, now(), 'CREATED', 0
  FROM products p
  WHERE (SELECT COALESCE(SUM(quantity),0) FROM inventory i WHERE i.product_id = p.product_id) < min_threshold
  GROUP BY p.supplier_id;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_refresh_fact_sales()
LANGUAGE plpgsql
AS $$
BEGIN
  TRUNCATE TABLE fact_sales;
  INSERT INTO fact_sales(order_id, customer_id, product_id, sale_date, quantity, unit_price, revenue)
  SELECT o.order_id, o.customer_id, oi.product_id, DATE(o.order_date), oi.quantity, oi.unit_price, oi.line_total
  FROM orders o JOIN order_items oi ON oi.order_id = o.order_id;
END;
$$;

-- TRIGGERS: actualizar inventario al insertar order_item
CREATE OR REPLACE FUNCTION trg_decrease_inventory() RETURNS trigger AS $$
BEGIN
  -- decrementar inventario (simple: toma warehouse_id=1 por defecto)
  UPDATE inventory SET quantity = quantity - NEW.quantity, last_updated = now()
  WHERE product_id = NEW.product_id AND warehouse_id = 1;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_after_order_item_insert
AFTER INSERT ON order_items
FOR EACH ROW
EXECUTE FUNCTION trg_decrease_inventory();

-- Trigger para cuando se inserta un purchase_item aumentar inventario
CREATE OR REPLACE FUNCTION trg_increase_inventory() RETURNS trigger AS $$
BEGIN
  INSERT INTO inventory(product_id, warehouse_id, quantity, last_updated)
  VALUES (NEW.product_id, 1, NEW.quantity, now())
  ON CONFLICT (product_id, warehouse_id) DO UPDATE SET quantity = inventory.quantity + EXCLUDED.quantity, last_updated = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER t_after_purchase_item_insert
AFTER INSERT ON purchase_items
FOR EACH ROW
EXECUTE FUNCTION trg_increase_inventory();

-- Índices adicionales
CREATE INDEX idx_order_date ON orders(order_date);
CREATE INDEX idx_product_sku ON products(sku);

-- Fin schema
COMMENT ON SCHEMA final_project IS 'Esquema del proyecto final: Sistema de Ventas e Inventario';
