# Análisis y Consultas

Este archivo contiene consultas SQL que pueden servir como informes y como base para visualizaciones en Power BI o Excel.

1) Ventas diarias
SELECT * FROM final_project.vw_daily_revenue ORDER BY day DESC LIMIT 30;

2) Top 10 productos por unidades vendidas
SELECT * FROM final_project.vw_top_products LIMIT 10;

3) Estado de inventario por producto y almacén
SELECT * FROM final_project.vw_inventory_status ORDER BY product_id;

4) Clientes con más compras
SELECT customer, COUNT(order_id) AS num_orders, SUM(order_total) AS total_spent
FROM final_project.vw_order_totals
GROUP BY customer ORDER BY total_spent DESC LIMIT 20;

5) Consulta de extracción para Power BI / Excel (CSV):
COPY (
  SELECT o.order_id, o.order_date, c.first_name||' '||c.last_name AS customer, p.sku, p.name AS product, oi.quantity, oi.unit_price, oi.line_total
  FROM final_project.orders o
  JOIN final_project.order_items oi ON oi.order_id = o.order_id
  JOIN final_project.products p ON p.product_id = oi.product_id
  JOIN final_project.customers c ON c.customer_id = o.customer_id
) TO STDOUT WITH CSV HEADER;


-- Notas de análisis
- Para Power BI: conecta via PostgreSQL, importa las vistas `vw_daily_revenue` y `vw_top_products` como tablas.
- En Excel: ejecuta la consulta COPY TO a un archivo CSV y luego abre en Excel.
