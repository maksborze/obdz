-- dashboard-queries.sql
-- Три показники дашборду до таблиць сховища (база dbsa). Виручка - сума line_revenue
-- позицій не скасованих замовлень.
-- Числа в коментарях пораховані за станом після load-star.sql і stage-load.sql:
-- у таблиці фактів 16 рядків (12 з робочої бази і 4 з вивантаження оптового відділу).
-- Кожен запит виконують окремо; результат зберігають у CSV кнопкою Download as CSV.


-- Показник 1. Виручка за місяць (картка і підсумок).
-- Рядків: 2 - 2026-10: 1810, 2026-11: 4810 (разом 6620).
SELECT d.month_label,
       sum(f.line_revenue) AS revenue
FROM fact_order_items AS f
JOIN dim_dates AS d ON d.date_key = f.date_key
WHERE f.order_status <> 'скасоване'
GROUP BY d.month_label
ORDER BY d.month_label;


-- Показник 2. Виручка за товарами, разом із товарами без продажів (стовпчикова діаграма).
-- Рядків: 11 - від MTN-001 (2640) до MOL-012 і MTN-003 із нулем.
SELECT dp.article,
       dp.product_name,
       count(f.order_id) AS item_count,
       coalesce(sum(f.line_revenue), 0) AS revenue
FROM dim_products AS dp
LEFT JOIN fact_order_items AS f
       ON f.product_key = dp.product_key AND f.order_status <> 'скасоване'
GROUP BY dp.product_key, dp.article, dp.product_name
ORDER BY revenue DESC, dp.article;


-- Показник 3. Виручка день за днем (часовий ряд).
-- Рядків: 10 - від 2026-10-12 (1020) до 2026-11-28 (570); сума 6620.
SELECT d.date_key,
       sum(f.line_revenue) AS revenue
FROM fact_order_items AS f
JOIN dim_dates AS d ON d.date_key = f.date_key
WHERE f.order_status <> 'скасоване'
GROUP BY d.date_key
ORDER BY d.date_key;
