-- window-queries.sql
-- Три запити з віконними функціями до робочих таблиць (база dbsa).
-- Виручка позиції замовлення = quantity * sale_price.
-- Кожен запит виконують окремо: виділити запит разом із коментарем і виконати.
-- Числа в коментарях пораховані вручну за скриптом seed-data.sql роботи №2 до будь-яких змін даних.


-- Запит 1. Місце товару за кількістю проданих одиниць.
-- Рядків: 9 (товар MTN-003 не продавався). LOP-002 - перше місце (10 одиниць);
-- MOL-011 і MTN-001 ділять друге (по 7); LOP-001 - четверте (5); MOL-010 - пʼяте (3);
-- MOL-012 і MTN-002 ділять шосте (по 2); LOP-A01 і MTN-A01 діляють восьме (по 1).
SELECT p.article,
       sum(oi.quantity) AS units_sold,
       rank() OVER (ORDER BY sum(oi.quantity) DESC) AS rank_place,
       dense_rank() OVER (ORDER BY sum(oi.quantity) DESC) AS dense_place,
       row_number() OVER (ORDER BY sum(oi.quantity) DESC, p.article) AS row_place
FROM order_items AS oi
JOIN products AS p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.article
ORDER BY rank_place, p.article;


-- Запит 2. Як день за днем зростала виручка не скасованих замовлень за листопад 2026 року.
-- Рядків: 4 - 1530, 1680, 1800, 2370 (по дню: 1530, 150, 120, 570).
SELECT d.order_day,
       d.revenue_sum,
       sum(d.revenue_sum) OVER (ORDER BY d.order_day) AS running_total
FROM (SELECT CAST(o.ordered_at AS date) AS order_day,
             sum(oi.quantity * oi.sale_price) AS revenue_sum
      FROM orders AS o
      JOIN order_items AS oi ON oi.order_id = o.order_id
      WHERE o.ordered_at >= '2026-11-01' AND o.ordered_at < '2026-12-01'
        AND o.status <> 'скасоване'
      GROUP BY CAST(o.ordered_at AS date)) AS d
ORDER BY d.order_day;


-- Запит 3. Середня виручка за три останні дні із замовленнями.
-- Рядків: 4 - 1530.00, 840.00, 600.00, 280.00. Значення 280.00 пораховано за 15, 20 і 28 листопада.
SELECT d.order_day,
       d.revenue_sum,
       round(avg(d.revenue_sum) OVER (ORDER BY d.order_day
                                      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg
FROM (SELECT CAST(o.ordered_at AS date) AS order_day,
             sum(oi.quantity * oi.sale_price) AS revenue_sum
      FROM orders AS o
      JOIN order_items AS oi ON oi.order_id = o.order_id
      WHERE o.ordered_at >= '2026-11-01' AND o.ordered_at < '2026-12-01'
        AND o.status <> 'скасоване'
      GROUP BY CAST(o.ordered_at AS date)) AS d
ORDER BY d.order_day;
