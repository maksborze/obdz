-- 007_add_orders_shipped_check.down.sql
-- Скасування 007_add_orders_shipped_check.up.sql.


ALTER TABLE orders
    DROP CONSTRAINT orders_shipped_after_ordered_check;
