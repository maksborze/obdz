-- 003_add_nullable_columns.up.sql
-- Необовʼязкові стовпці: телефон клієнта і час відправлення замовлення
-- (поки замовлення не відправлене, значення відсутнє - NULL).


ALTER TABLE customers
    ADD COLUMN phone text;

ALTER TABLE orders
    ADD COLUMN shipped_at timestamp;
