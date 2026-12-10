-- 005_create_star_schema.down.sql
-- Скасування 005_create_star_schema.up.sql: спершу факт, потім виміри.


DROP TABLE fact_order_items;
DROP TABLE dim_dates;
DROP TABLE dim_products;
