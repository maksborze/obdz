-- 002_add_natural_keys.down.sql
-- Скасування 002_add_natural_keys.up.sql.


ALTER TABLE order_items
    DROP CONSTRAINT order_items_order_id_product_id_key;

ALTER TABLE supply_items
    DROP CONSTRAINT supply_items_supply_id_product_id_key;

ALTER TABLE orders
    DROP CONSTRAINT orders_customer_id_ordered_at_key;

ALTER TABLE supplies
    DROP CONSTRAINT supplies_supplier_id_supply_date_key;

ALTER TABLE suppliers
    DROP CONSTRAINT suppliers_supplier_name_key;

ALTER TABLE categories
    DROP CONSTRAINT categories_category_name_key;

ALTER TABLE brands
    DROP CONSTRAINT brands_brand_name_key;
