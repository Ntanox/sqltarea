Final Project - Sistema de Ventas e Inventario

Archivos principales:
- create_schema.sql  -> script de creación de tablas, vistas, funciones, triggers y procedimientos
- insert_data.sql    -> script de inserción de datos de ejemplo y ejecución de rutinas
- Idea_Apellido.md   -> documentación principal (exportar a PDF con el nombre requerido)
- er_diagram.puml    -> PlantUML para generar diagrama E-R
- analysis.md        -> consultas e indicaciones para análisis y exportación

Cómo ejecutar (uso rápido con Docker):
1) Levantar Postgres en Docker:
   docker run --name fp_pg -e POSTGRES_PASSWORD=pgpass -p 5432:5432 -d postgres:14
2) Copiar los scripts al contenedor o ejecutar localmente con psql apuntando a la DB.
3) Crear DB y ejecutar:
   psql -h localhost -U postgres -c "CREATE DATABASE final_project_db;"
   psql -h localhost -U postgres -d final_project_db -f create_schema.sql
   psql -h localhost -U postgres -d final_project_db -f insert_data.sql


