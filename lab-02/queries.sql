-- queries.sql
-- Запити з фільтрацією і сортуванням для графіті-магазину.
-- Кожен запит виконують окремо: виділити його разом із коментарем і виконати.


-- Запит 1. Які товари коштують від 100 грн і мають залишок менше 50 штук?
-- Рядків: 6
SELECT article, product_name, price, stock_quantity
FROM products
WHERE price >= 100
  AND stock_quantity < 50
ORDER BY price, article;


-- Запит 2. Які товари коштують від 90 до 220 грн включно?
-- Рядків: 7
SELECT article, product_name, price
FROM products
WHERE price BETWEEN 90 AND 220
ORDER BY price, article;


-- Запит 3. Які замовлення мають статус «нове» або «оплачене»?
-- Рядків: 4
SELECT order_id, ordered_at, status, customer_id
FROM orders
WHERE status IN ('нове', 'оплачене')
ORDER BY ordered_at, order_id;


-- Запит 4. Які товари мають назву, що починається зі слова Montana?
-- Рядків: 3
SELECT article, product_name, price
FROM products
WHERE product_name LIKE 'Montana%'
ORDER BY article;


-- Запит 5. Які замовлення клієнтів 1 або 3 за листопад 2026 року ще не відправлені?
-- Рядків: 2
SELECT order_id, ordered_at, status, customer_id
FROM orders
WHERE (customer_id = 1 OR customer_id = 3)
  AND shipped_at IS NULL
  AND ordered_at >= '2026-11-01' AND ordered_at < '2026-12-01'
ORDER BY ordered_at, order_id;


-- Запит 6. Які два останні відправлені замовлення?
-- Рядків: 2
SELECT order_id, ordered_at, shipped_at
FROM orders
WHERE shipped_at IS NOT NULL
ORDER BY shipped_at DESC, order_id
LIMIT 2;


-- Пара запитів для стовпця без NOT NULL (customers.phone).

-- Клієнти, чий телефон не починається з +380 50.
-- Рядків: 2 - клієнтів без телефону немає в результаті: для NULL умова дає «невідомо».
SELECT customer_id, customer_name, phone
FROM customers
WHERE phone NOT LIKE '+380 50%';


-- Виправлено. Рядків: 5
SELECT customer_id, customer_name, phone
FROM customers
WHERE phone NOT LIKE '+380 50%' OR phone IS NULL;
