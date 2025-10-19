-- insert_data.sql (Datos de ejemplo)
SET search_path = final_project, public;

-- Clientes
INSERT INTO customers(first_name, last_name, email, phone) VALUES
('María','González','maria.g@example.com','555-0101'),
('Juan','Pérez','juan.p@example.com','555-0102');

-- Categorías
INSERT INTO categories(name, description) VALUES
('Electrónica','Dispositivos y accesorios'),
('Hogar','Artículos para el hogar');

-- Proveedores
INSERT INTO suppliers(name, contact_name, phone) VALUES
('Global Supplies','Ana Ruiz','555-2001'),
('TechDistrib','Carlos López','555-2002');

-- Productos
INSERT INTO products(sku, name, category_id, supplier_id, unit_price) VALUES
('SKU-1001','Smartphone X',1,2,450.00),
('SKU-2001','Aspiradora 3000',2,1,120.00);

-- Almacén
INSERT INTO warehouses(name, location) VALUES ('Principal','Calle Falsa 123');

-- Inventario
INSERT INTO inventory(product_id, warehouse_id, quantity) VALUES
(1,1,50),(2,1,20);

-- Empleados
INSERT INTO employees(first_name,last_name,position) VALUES
('Luis','Martínez','Vendedor'),('Ana','Suarez','Almacén');

-- Pedidos y items
INSERT INTO orders(customer_id, order_date, status) VALUES
(1, now()-INTERVAL '3 days','COMPLETED'),
(2, now()-INTERVAL '1 days','COMPLETED');

INSERT INTO order_items(order_id, product_id, quantity, unit_price) VALUES
(1,1,2,450.00),(1,2,1,120.00),(2,1,1,450.00);

-- Pagos
INSERT INTO payments(order_id, amount, method) VALUES
(1,1020.00,'Tarjeta'),(2,450.00,'Efectivo');

-- Envíos
INSERT INTO shipments(order_id, shipped_at, carrier, tracking_number) VALUES
(1, now()-INTERVAL '2 days','Envíos SA','TRK12345'),(2, now()-INTERVAL '1 days','Envíos SA','TRK12346');

-- Purchase orders e items (reposición)
INSERT INTO purchase_orders(supplier_id, po_date, status) VALUES (2, now()-INTERVAL '10 days','RECEIVED');
INSERT INTO purchase_items(po_id, product_id, quantity, unit_cost) VALUES (1,1,100,300.00);

-- Returns
INSERT INTO returns(order_id, product_id, quantity, reason) VALUES (1,2,1,'Defecto');

-- Ejecutar funciones de mantenimiento básicas
SELECT fn_calculate_order_total(1);
SELECT fn_calculate_order_total(2);
CALL sp_refresh_fact_sales();
