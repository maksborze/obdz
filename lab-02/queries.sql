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




-- З'єднання 1. До якого бренду належить кожен товар?
-- Рядків: 10. Кожен із 10 товарів має рівно одного бренду: brand_id у products NOT NULL
-- і посилається (REFERENCES) на первинний ключ brands. Бренд Ironlak без товарів у результат не потрапляє.
SELECT p.article, p.product_name, p.price, b.brand_name
FROM products AS p
JOIN brands AS b ON b.brand_id = p.brand_id
ORDER BY p.article;


-- З'єднання 2. Усі продані позиції з даними замовлення, клієнта, товару, бренду і категорії.
-- Результат має ті самі стовпці, що й «погана» таблиця з розділу 5 звіту лабораторної 1.
-- Рядків: 12, по одному на кожну позицію замовлення (order_items): усі зовнішні ключі
-- NOT NULL і мають REFERENCES на первинні ключі, тому кожна позиція знаходить рівно одну пару в кожній таблиці.
SELECT o.order_id,
       o.ordered_at,
       o.status,
       c.customer_name,
       c.email,
       p.article,
       p.product_name,
       b.brand_name,
       cat.category_name,
       p.price,
       oi.quantity,
       oi.sale_price
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN brands AS b ON b.brand_id = p.brand_id
JOIN categories AS cat ON cat.category_id = p.category_id
ORDER BY o.order_id, p.article;


-- З'єднання 3. Які бренди не мають жодного товару?
-- Рядків: 1. Без WHERE ліве з'єднання дає 11 рядків: 10 товарів, кожен з одним брендом,
-- і бренд Ironlak без пари; WHERE лишає лише рядок без пари.
SELECT b.brand_id, b.brand_name
FROM brands AS b
LEFT JOIN products AS p ON p.brand_id = b.brand_id
WHERE p.product_id IS NULL;