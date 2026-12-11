-- 007_add_orders_shipped_check.up.sql
-- Правило: відправлення не може бути раніше за оформлення замовлення.
-- Без цього обмеження схема не відхиляла б суперечність між двома стовпцями рядка.


ALTER TABLE orders
    ADD CONSTRAINT orders_shipped_after_ordered_check
    CHECK (shipped_at IS NULL OR shipped_at >= ordered_at);
