-- 005_create_star_schema.up.sql
-- Таблиці сховища: виміри товарів і дат та таблиця фактів позицій замовлень.


CREATE TABLE dim_products (
    product_key   integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    article       text NOT NULL UNIQUE,
    product_name  text NOT NULL,
    brand_name    text NOT NULL,
    category_name text NOT NULL
);


CREATE TABLE dim_dates (
    date_key     date PRIMARY KEY,
    year_number  integer NOT NULL,
    month_number integer NOT NULL,
    month_label  text NOT NULL,
    day_of_week  integer NOT NULL,
    is_weekend   boolean NOT NULL
);


CREATE TABLE fact_order_items (
    order_id     integer NOT NULL,
    product_id   integer NOT NULL,
    product_key  integer NOT NULL REFERENCES dim_products (product_key) ON DELETE RESTRICT,
    date_key     date NOT NULL REFERENCES dim_dates (date_key) ON DELETE RESTRICT,
    order_status text NOT NULL,
    quantity     integer NOT NULL,
    line_revenue numeric NOT NULL,
    PRIMARY KEY (order_id, product_id)
);
