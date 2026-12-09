-- generate-data.sql
-- Генерація даних для заміру: приблизно 100 000 позицій замовлень разом із рядками таблиць,
-- на які вони посилаються. Виконують лише в базі заміру dbsa_big, у якій виконано всі файли *.up.sql
-- робіт №1 і 2; у робочу базу dbsa цей скрипт не запускають.
-- Ключі згенерованих рядків задано явно у власних діапазонах, які не перетинаються зі скриптом
-- наповнення роботи №2 (там ключі від 1 до 12, а артикули, email і назви - інші):
--   клієнти 100001-110000, товари 10001-12000, замовлення і позиції замовлень 100001-200000.
-- Дані вигадані. Повторний запуск рядків не додає.


-- Бренд і категорія, на які посилаються згенеровані товари.
INSERT INTO brands (brand_id, brand_name)
OVERRIDING SYSTEM VALUE
VALUES (1000, 'Тестовий бренд')
ON CONFLICT DO NOTHING;

INSERT INTO categories (category_id, category_name)
OVERRIDING SYSTEM VALUE
VALUES (1000, 'Тестова категорія')
ON CONFLICT DO NOTHING;


-- 2000 товарів: артикули BULK-1 - BULK-2000.
INSERT INTO products (product_id, article, product_name, price, stock_quantity, brand_id, category_id)
OVERRIDING SYSTEM VALUE
SELECT 10000 + n,
       'BULK-' || n,
       'Тестовий товар ' || n,
       100,
       1000,
       1000,
       1000
FROM generate_series(1, 2000) AS n
ON CONFLICT DO NOTHING;


-- 10 000 клієнтів: email bulk1@example.com - bulk10000@example.com.
INSERT INTO customers (customer_id, customer_name, email)
OVERRIDING SYSTEM VALUE
SELECT 100000 + n,
       'Клієнт ' || n,
       'bulk' || n || '@example.com'
FROM generate_series(1, 10000) AS n
ON CONFLICT DO NOTHING;


-- 100 000 замовлень з 1 січня 2025 року з кроком 5 хвилин, по 10 замовлень на клієнта.
-- n % 10000 по колу перебирає клієнтів; час замовлення в кожному рядку різний.
INSERT INTO orders (order_id, ordered_at, status, customer_id, shipped_at)
OVERRIDING SYSTEM VALUE
SELECT 100000 + n,
       timestamp '2025-01-01 08:00' + n * interval '5 minutes',
       'оплачене',
       100001 + n % 10000,
       timestamp '2025-01-02 08:00' + n * interval '5 minutes'
FROM generate_series(1, 100000) AS n
ON CONFLICT DO NOTHING;


-- 100 000 позицій замовлень (таблиця подій): по одній позиції на замовлення.
-- n % 2000 по колу перебирає товари, тому кожен товар зустрічається в 50 позиціях.
INSERT INTO order_items (order_item_id, quantity, sale_price, order_id, product_id)
OVERRIDING SYSTEM VALUE
SELECT 100000 + n,
       1 + n % 5,
       100,
       100000 + n,
       10001 + n % 2000
FROM generate_series(1, 100000) AS n
ON CONFLICT DO NOTHING;


-- Кількість рядків у таблиці подій: має бути 100000.
SELECT count(*) AS order_items_count FROM order_items;
