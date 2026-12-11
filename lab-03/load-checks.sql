-- load-checks.sql
-- Перевірки завантаження сховища (база dbsa). Кожну команду виконують окремо.


-- Кількість рядків у таблицях сховища і сума головного показника.
-- Очікування після завантаження: 10, 48, 12 і 4600.
SELECT 'dim_products' AS item, count(*) AS value FROM dim_products
UNION ALL
SELECT 'dim_dates', count(*) FROM dim_dates
UNION ALL
SELECT 'fact_order_items', count(*) FROM fact_order_items
UNION ALL
SELECT 'line_revenue_sum', sum(line_revenue) FROM fact_order_items;


-- Дослід з оновленням. Значення до зміни: quantity = 2, line_revenue = 440.
SELECT f.quantity, f.line_revenue
FROM fact_order_items AS f
JOIN dim_products AS dp ON dp.product_key = f.product_key
JOIN orders AS o ON o.order_id = f.order_id
WHERE o.customer_id = 3 AND o.ordered_at = '2026-10-31 18:10' AND dp.article = 'MTN-002';

-- Зміна в робочій таблиці: виправлено кількість позиції з 2 на 3.
UPDATE order_items
SET quantity = 3
WHERE order_id = (SELECT order_id FROM orders
                  WHERE customer_id = 3 AND ordered_at = '2026-10-31 18:10')
  AND product_id = (SELECT product_id FROM products WHERE article = 'MTN-002');

-- Після цього третього запуску load-star.sql (усі три команди) виконати перевірку ще раз:
-- кількість рядків факту лишається 12, у позиції quantity = 3, line_revenue = 660, сума 4820.


-- Повернення початкового значення (після досліду), далі ще раз виконати load-star.sql:
UPDATE order_items
SET quantity = 2
WHERE order_id = (SELECT order_id FROM orders
                  WHERE customer_id = 3 AND ordered_at = '2026-10-31 18:10')
  AND product_id = (SELECT product_id FROM products WHERE article = 'MTN-002');
