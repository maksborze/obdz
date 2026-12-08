-- transactions.sql
-- Операція: оплата замовлення. Статус замовлення стає «оплачене» і зі складу списується
-- куплена кількість товару. Змінюються два рядки в різних таблицях (orders і products),
-- і має сенс лише повністю: оплачене замовлення без списання залишку (або навпаки) - помилка обліку.
-- Кожну команду виконують окремо: виділити команду і натиснути Execute.


-- Частина 1. COMMIT. Замовлення клієнта 5 від 2026-11-15 13:40: 10 кепів LOP-002.
BEGIN;
UPDATE orders
SET status = 'оплачене'
WHERE customer_id = 5 AND ordered_at = '2026-11-15 13:40';       -- UPDATE 1
UPDATE products
SET stock_quantity = stock_quantity - 10
WHERE article = 'LOP-002';                                       -- UPDATE 1
COMMIT;
SELECT status FROM orders
WHERE customer_id = 5 AND ordered_at = '2026-11-15 13:40';       -- оплачене
SELECT stock_quantity FROM products
WHERE article = 'LOP-002';                                       -- 170 (було 180)


-- Частина 2. ROLLBACK. Замовлення клієнта 3 від 2026-11-28 16:25: 6 одиниць MOL-011.
BEGIN;
UPDATE orders
SET status = 'оплачене'
WHERE customer_id = 3 AND ordered_at = '2026-11-28 16:25';       -- UPDATE 1
UPDATE products
SET stock_quantity = stock_quantity - 6
WHERE article = 'MOL-011';                                       -- UPDATE 1
SELECT status FROM orders
WHERE customer_id = 3 AND ordered_at = '2026-11-28 16:25';       -- оплачене (у цьому сеансі зміни видно)
SELECT stock_quantity FROM products
WHERE article = 'MOL-011';                                       -- 44
ROLLBACK;
SELECT status FROM orders
WHERE customer_id = 3 AND ordered_at = '2026-11-28 16:25';       -- нове
SELECT stock_quantity FROM products
WHERE article = 'MOL-011';                                       -- 50


-- Частина 3. Помилка всередині транзакції: списання 100 одиниць MOL-011 при залишку 50.
BEGIN;
UPDATE orders
SET status = 'оплачене'
WHERE customer_id = 3 AND ordered_at = '2026-11-28 16:25';       -- UPDATE 1
UPDATE products
SET stock_quantity = stock_quantity - 100
WHERE article = 'MOL-011';
-- Очікувано: new row for relation "products" violates check constraint "products_stock_quantity_check"
SELECT status FROM orders
WHERE customer_id = 3 AND ordered_at = '2026-11-28 16:25';
-- Очікувано: current transaction is aborted, commands ignored until end of transaction block
COMMIT;                                                          -- відповідь СУБД: ROLLBACK
SELECT status FROM orders
WHERE customer_id = 3 AND ordered_at = '2026-11-28 16:25';       -- нове: першої зміни теж немає
