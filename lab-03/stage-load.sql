-- stage-load.sql
-- Перенесення рядків проміжного шару в таблицю фактів. Виконують у базі dbsa.
-- Кожну частину виконують окремо.


-- Частина 1. Відбракування до перетворення типів: незаповнена кількість і неіснуюча дата.
INSERT INTO stage_rejects (source_row, reject_reason)
SELECT s.source_row,
       CASE WHEN s.quantity_raw = '' THEN 'кількість не заповнена'
            ELSE 'такої дати не існує' END
FROM stage_sales AS s
LEFT JOIN dim_dates AS d ON to_char(d.date_key, 'DD.MM.YYYY') = left(s.ordered_raw, 10)
WHERE s.quantity_raw = '' OR d.date_key IS NULL
ON CONFLICT (source_row) DO NOTHING;


-- Частина 2. Перетворення типів, прибирання дублікатів (DISTINCT), перевірка суперечностей
-- і завантаження у факт.
INSERT INTO fact_order_items (order_id, product_id, product_key, date_key,
                              order_status, quantity, line_revenue)
SELECT DISTINCT
       t.order_id,
       p.product_id,
       dp.product_key,
       CAST(t.ordered_at AS date),
       t.order_status,
       t.quantity,
       t.quantity * t.price
FROM (SELECT CAST(st.order_raw AS integer) AS order_id,
             st.article_raw AS article,
             to_timestamp(st.ordered_raw, 'DD.MM.YYYY HH24:MI') AS ordered_at,
             to_timestamp(nullif(st.shipped_raw, ''), 'DD.MM.YYYY HH24:MI') AS shipped_at,
             st.status_raw AS order_status,
             CAST(st.quantity_raw AS integer) AS quantity,
             CAST(replace(st.price_raw, ' грн', '') AS numeric(8, 2)) AS price
      FROM stage_sales AS st
      LEFT JOIN stage_rejects AS rj ON rj.source_row = st.source_row
      WHERE rj.source_row IS NULL) AS t
JOIN products AS p ON p.article = t.article
JOIN dim_products AS dp ON dp.article = t.article
WHERE t.shipped_at IS NULL OR t.shipped_at >= t.ordered_at
ON CONFLICT (order_id, product_id) DO UPDATE
SET product_key  = EXCLUDED.product_key,
    date_key     = EXCLUDED.date_key,
    order_status = EXCLUDED.order_status,
    quantity     = EXCLUDED.quantity,
    line_revenue = EXCLUDED.line_revenue;
