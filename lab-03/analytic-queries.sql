-- analytic-queries.sql
-- Запити на показники графіті-магазину до робочої схеми (база dbsa).
-- Виручка позиції замовлення = quantity * sale_price.
-- Кожен запит виконують окремо: виділити запит разом із коментарем і виконати.
-- Числа в коментарях пораховані вручну за скриптом seed-data.sql роботи №2 до будь-яких змін даних.


-- Запит 1. Скільки замовлень не скасовано і яка їхня загальна виручка?
-- Рядків: 1 - 7 замовлень на 4180.00 грн (усього 8 замовлень, одне скасоване на 420.00).
SELECT count(DISTINCT oi.order_id) AS order_count,
       sum(oi.quantity * oi.sale_price) AS revenue_sum
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
WHERE o.status <> 'скасоване';


-- Запит 2. Які клієнти за листопад 2026 року замовили не скасованих товарів на суму понад 500 грн?
-- Рядків: 2 - Олег Коваль: 2 замовлення на 1650.00, Андрій Шевчук: 1 замовлення на 570.00.
-- Денис Ткач (150.00) відкинутий умовою HAVING, замовлення Марії Бондар - умовою WHERE (скасоване).
SELECT c.customer_name,
       count(DISTINCT o.order_id) AS order_count,
       sum(oi.quantity * oi.sale_price) AS revenue_sum
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id = o.order_id
WHERE o.ordered_at >= '2026-11-01' AND o.ordered_at < '2026-12-01'
  AND o.status <> 'скасоване'
GROUP BY c.customer_id, c.customer_name
HAVING sum(oi.quantity * oi.sale_price) > 500
ORDER BY revenue_sum DESC;


-- Запит 3. Скільки замовлень зробив кожен клієнт і скільки з них ще не відправлено?
-- Рядків: 5 - Олег Коваль: 3 і 1, Ірина Мельник: 1 і 0, Андрій Шевчук: 2 і 2,
-- Марія Бондар: 1 і 1, Денис Ткач: 1 і 1. Клієнтка Софія Гнатюк замовлень не має, тому не потрапляє.
SELECT c.customer_name,
       count(*) AS order_count,
       count(CASE WHEN o.shipped_at IS NULL THEN 1 END) AS not_shipped_count
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY c.customer_id;


-- Запит 4. Які товари дорожчі за середню ціну всіх товарів?
-- Рядків: 5 - MTN-A01 (650.00), MTN-001, MTN-002, MTN-003 (по 220.00), MOL-012 (210.00).
-- Середня ціна 10 товарів - 194.50.
SELECT p.article, p.product_name, p.price
FROM products AS p
WHERE p.price > (SELECT avg(price) FROM products)
ORDER BY p.price DESC, p.article;


-- Запит 5. Яка середня сума замовлення?
-- Рядків: 1 - 575.00 грн (сума 8 замовлень 4600.00 поділена на 8).
SELECT round(avg(t.order_total), 2) AS avg_order_total
FROM (SELECT oi.order_id,
             sum(oi.quantity * oi.sale_price) AS order_total
      FROM order_items AS oi
      GROUP BY oi.order_id) AS t;


-- Запит 6. Скільки товарів у кожного бренду, разом із брендами без жодного товару?
-- Рядків: 4 - Montana: 4, Loop Colors: 3, Molotow: 3, Ironlak: 0.
SELECT b.brand_name,
       count(p.product_id) AS product_count
FROM brands AS b
LEFT JOIN products AS p ON p.brand_id = b.brand_id
GROUP BY b.brand_id, b.brand_name
ORDER BY product_count DESC, b.brand_name;
