-- 006_create_staging.up.sql
-- Проміжний шар завантаження: сирі рядки джерела і відбраковані рядки з причиною.


CREATE TABLE stage_sales (
    source_row   integer PRIMARY KEY,
    order_raw    text,
    article_raw  text,
    ordered_raw  text,
    shipped_raw  text,
    status_raw   text,
    quantity_raw text,
    price_raw    text
);


CREATE TABLE stage_rejects (
    source_row    integer PRIMARY KEY,
    reject_reason text NOT NULL
);
