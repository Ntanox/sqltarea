# Idea del Proyecto: Sistema de Ventas e Inventario - Apellido

## Sumario
- Introducción
- Objetivo
- Situación problemática
- Modelo de negocio
- Diagrama E-R (ver `er_diagram.puml`)
- Listado de tablas y estructura
- Scripts (.sql)
- Informes y consultas
- Herramientas y tecnologías

## Introducción
Este proyecto propone un Sistema de Ventas e Inventario para una pequeña tienda minorista que vende productos electrónicos y para el hogar. La solución centraliza información de clientes, productos, proveedores, inventario y ventas para soportar operaciones y análisis.

## Objetivo
Implementar una base de datos relacional que permita almacenar transacciones de venta y achatamiento para análisis, mantenimiento mediante procedimientos y funciones, y generación de informes analíticos.

## Situación Problemática
La tienda actualmente gestiona datos en hojas de cálculo dispersas. Esto genera inconsistencias en inventario, demoras en reposición y baja trazabilidad de ventas. Una base de datos centralizada soluciona estas brechas.

## Modelo de Negocio
Retail (venta minorista) con gestión de inventario por almacén, compras a proveedores y análisis de ventas.

## Diagrama E-R

![Diagrama E-R](er_diagram.png)

Se incluye un archivo PlantUML `er_diagram.puml` para generar el diagrama. Puedes transformar ese archivo a PNG usando PlantUML o la extensión de VSCode.

## Listado de Tablas (resumen)
A continuación un extracto, para detalle completo ver `create_schema.sql`.
- `customers` (customer_id PK, first_name, last_name, email, phone)
- `products` (product_id PK, sku UNIQUE, name, category_id FK, supplier_id FK, unit_price)
- `categories` (category_id PK, name, description)
- `suppliers` (supplier_id PK, name, contact_name, phone)
- `warehouses` (warehouse_id PK, name, location)
- `inventory` (inventory_id PK, product_id FK, warehouse_id FK, quantity)
- `orders` (order_id PK, customer_id FK, order_date, status, total)
- `order_items` (order_item_id PK, order_id FK, product_id FK, quantity, unit_price, line_total)
- `payments`, `shipments`, `purchase_orders`, `purchase_items`, `returns`, `employees`, `fact_sales`, `dim_date`.

## Scripts incluidos
- `create_schema.sql` — crea tablas, vistas, funciones, procedimientos y triggers.
- `insert_data.sql` — inserta datos de ejemplo y ejecuta funciones básicas.

## Informes generados / Consultas ejemplo
En `analysis.md` hay consultas SQL para generar: ventas diarias, top productos, estado de inventario, análisis por cliente y un ejemplo de extracción para Power BI/Excel.

## Herramientas y tecnologías
- PostgreSQL 12+
- psql o pgAdmin para ejecución
- PlantUML para diagrama E-R
- Microsoft Excel / Power BI (para análisis)


## Cómo exportar este documento a PDF con el nombre requerido
1) Instala Pandoc y un motor LaTeX (por ejemplo, TinyTeX) o abre el Markdown en Word/VsCode y exporta a PDF.
2) Renombra el archivo a: "Idea Apellido.pdf" entregable final.

---

(El documento puede exportarse a PDF; si quieres, puedo generar el PDF aquí si me confirmas el texto final y tu apellido.)
