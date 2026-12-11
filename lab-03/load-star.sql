-- load-star.sql
-- Завантаження сховища з робочих таблиць (база dbsa). Порядок команд задає посилальна цілісність:
-- спершу виміри, потім таблиця фактів. Кожну команду виконують окремо.
-- Повторний запуск не додає рядків: нові значення оновлюють наявні рядки.


-- Крок 1: вимір товарів (бренд і категорія переносяться в рядок товару як текст).
INSERT INTO dim_products (article, product_name, brand_name, category_name)
SELECT p.article,
       p.product_name,
       b.brand_name,
       c.category_name
FROM products AS p
JOIN brands AS b ON b.brand_id = p.brand_id
JOIN categories AS c ON c.category_id = p.category_id
ON CONFLICT (article) DO UPDATE
SET product_name  = EXCLUDED.product_name,
    brand_name    = EXCLUDED.brand_name,
    category_name = EXCLUDED.category_name;


-- Крок 2: вимір дат за період даних - від першого до останнього замовлення.
INSERT INTO dim_dates (date_key, year_number, month_number, month_label, day_of_week, is_weekend)
SELECT CAST(d AS date),
       CAST(EXTRACT(year FROM d) AS integer),
       CAST(EXTRACT(month FROM d) AS integer),
       to_char(d, 'YYYY-MM'),
       CAST(EXTRACT(isodow FROM d) AS integer),
       EXTRACT(isodow FROM d) >= 6
FROM generate_series((SELECT date_trunc('day', min(ordered_at)) FROM orders),
                     (SELECT date_trunc('day', max(ordered_at)) FROM orders),
                     interval '1 day') AS d
ON CONFLICT (date_key) DO NOTHING;


-- Крок 3: таблиця фактів - одна позиція замовлення на рядок.
INSERT INTO fact_order_items (order_id, product_id, product_key, date_key,
                              order_status, quantity, line_revenue)
SELECT oi.order_id,
       oi.product_id,
       dp.product_key,
       CAST(o.ordered_at AS date),
       o.status,
       oi.quantity,
       oi.quantity * oi.sale_price
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN dim_products AS dp ON dp.article = p.article
ON CONFLICT (order_id, product_id) DO UPDATE
SET product_key  = EXCLUDED.product_key,
    date_key     = EXCLUDED.date_key,
    order_status = EXCLUDED.order_status,
    quantity     = EXCLUDED.quantity,
    line_revenue = EXCLUDED.line_revenue;
