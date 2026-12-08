-- data-changes.sql
-- Зміна і видалення даних графіті-магазину.
-- Кожну команду виконують окремо: виділити команду і натиснути Execute.
-- Порядок для кожної зміни: BEGIN, SELECT, зміна, SELECT, COMMIT або ROLLBACK.


-- Зміна 1. Після перегляду прайсу ціни Montana дорожчих за 200 грн знижено на 10%.
BEGIN;
SELECT article, product_name, price
FROM products
WHERE article LIKE 'MTN-%' AND price > 200
ORDER BY article;                                          -- 4 рядки: MTN-001, MTN-002, MTN-003, MTN-A01
UPDATE products
SET price = round(price * 0.9, 2)
WHERE article LIKE 'MTN-%' AND price > 200;                -- UPDATE 4
SELECT article, product_name, price
FROM products
WHERE article LIKE 'MTN-%'
ORDER BY article;                                          -- 198.00, 198.00, 198.00, 585.00
COMMIT;


-- Зміна 2. Клієнтка Ірина Мельник повідомила номер телефону (виправлення даних).
BEGIN;
SELECT customer_id, customer_name, phone
FROM customers
WHERE email = 'ira.melnyk@example.com';                    -- 1 рядок, phone = NULL
UPDATE customers
SET phone = '+380 50 444 44 44'
WHERE email = 'ira.melnyk@example.com';                    -- UPDATE 1
SELECT customer_id, customer_name, phone
FROM customers
WHERE email = 'ira.melnyk@example.com';                    -- phone = +380 50 444 44 44
COMMIT;


-- Видалення. Клієнтка Софія Гнатюк попросила видалити свої дані; замовлень у неї немає.
BEGIN;
SELECT customer_id, customer_name, email
FROM customers
WHERE email = 'sofia.hnatiuk@example.com';                 -- 1 рядок
DELETE FROM customers
WHERE email = 'sofia.hnatiuk@example.com';                 -- DELETE 1
SELECT customer_id, customer_name, email
FROM customers
WHERE email = 'sofia.hnatiuk@example.com';                 -- 0 рядків
COMMIT;


-- Реакція RESTRICT: бренд Montana, до якого належать товари, видалити не можна.
BEGIN;
DELETE FROM brands WHERE brand_name = 'Montana';
-- Очікувано: update or delete on table "brands" violates RESTRICT setting
-- of foreign key constraint "products_brand_id_fkey" on table "products"
ROLLBACK;


-- Реакція CASCADE: разом із замовленням від 2026-10-31 18:10 видаляються його дві позиції.
BEGIN;
SELECT count(*) FROM order_items;                                -- 12
DELETE FROM orders
WHERE customer_id = 3 AND ordered_at = '2026-10-31 18:10';       -- DELETE 1
SELECT count(*) FROM order_items;                                -- 10: дві позиції видалено каскадом
ROLLBACK;
SELECT count(*) FROM order_items;                                -- 12: ROLLBACK повернув усе
