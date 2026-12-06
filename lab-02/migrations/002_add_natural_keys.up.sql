-- 002_add_natural_keys.up.sql
-- Потенційні ключі з реальних даних: на них тримається повторне завантаження,
-- бо первинні ключі всіх таблиць - стовпці ідентичності.


ALTER TABLE brands
    ADD CONSTRAINT brands_brand_name_key UNIQUE (brand_name);

ALTER TABLE categories
    ADD CONSTRAINT categories_category_name_key UNIQUE (category_name);

ALTER TABLE suppliers
    ADD CONSTRAINT suppliers_supplier_name_key UNIQUE (supplier_name);

ALTER TABLE supplies
    ADD CONSTRAINT supplies_supplier_id_supply_date_key UNIQUE (supplier_id, supply_date);

ALTER TABLE orders
    ADD CONSTRAINT orders_customer_id_ordered_at_key UNIQUE (customer_id, ordered_at);

ALTER TABLE supply_items
    ADD CONSTRAINT supply_items_supply_id_product_id_key UNIQUE (supply_id, product_id);

ALTER TABLE order_items
    ADD CONSTRAINT order_items_order_id_product_id_key UNIQUE (order_id, product_id);
