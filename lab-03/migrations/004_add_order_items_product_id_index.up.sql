-- 004_add_order_items_product_id_index.up.sql
-- Індекс за зовнішнім ключем: запит позицій замовлень певного товару читає всю таблицю,
-- бо для REFERENCES PostgreSQL індексу не створює, а унікальне обмеження
-- order_items_order_id_product_id_key починається зі стовпця order_id.


CREATE INDEX order_items_product_id_idx ON order_items (product_id);
