-- workload-queries.sql
-- Два навантаження для розділу 4. Виконують у базі dbsa_big.
-- Кожен EXPLAIN ANALYZE виконують окремо, тричі, і беруть типове значення Execution Time.


-- Навантаження 1: пошук за зовнішнім ключем (той самий запит, що в index-experiments.sql, крок 3).
EXPLAIN ANALYZE
SELECT * FROM order_items WHERE product_id = 10042;


-- Навантаження 2: аналітичний звіт - кількість позицій і виручка за кожен день і кожну категорію.
EXPLAIN ANALYZE
SELECT CAST(o.ordered_at AS date) AS order_day,
       c.category_name,
       count(*) AS item_count,
       sum(oi.quantity * oi.sale_price) AS revenue_sum
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN categories AS c ON c.category_id = p.category_id
GROUP BY CAST(o.ordered_at AS date), c.category_name
ORDER BY order_day, c.category_name;
