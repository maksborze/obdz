-- 003_add_nullable_columns.down.sql
-- Скасування 003_add_nullable_columns.up.sql.


ALTER TABLE orders
    DROP COLUMN shipped_at;

ALTER TABLE customers
    DROP COLUMN phone;
