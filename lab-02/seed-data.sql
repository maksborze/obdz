-- seed-data.sql
-- Наповнення бази графіті-магазину: бренди, категорії, постачальники, клієнти, товари,
-- поставки, замовлення, позиції поставок і позиції замовлень. Дані вигадані.
-- Повторний запуск не додає рядків і не завершується помилкою.


INSERT INTO brands (brand_name)
VALUES ('Montana'),
       ('Molotow'),
       ('Loop Colors'),
       ('Ironlak')                                  -- бренд без товарів
ON CONFLICT (brand_name) DO NOTHING;


INSERT INTO categories (category_name)
VALUES ('балончик'),
       ('маркер'),
       ('кеп'),
       ('аксесуар')
ON CONFLICT (category_name) DO NOTHING;


INSERT INTO suppliers (supplier_name, contact_phone)
VALUES ('Спрей-Опт', '+380 50 000 00 01'),
       ('Колір і Ко', '+380 67 000 00 02'),
       ('Арт Імпорт', '+380 63 000 00 03')          -- постачальник без поставок
ON CONFLICT (supplier_name) DO NOTHING;


INSERT INTO customers (customer_name, email, phone)
VALUES ('Олег Коваль', 'oleg.koval@example.com', '+380 50 111 11 11'),
       ('Ірина Мельник', 'ira.melnyk@example.com', NULL),
       ('Андрій Шевчук', 'andrii.shevchuk@example.com', '+380 67 222 22 22'),
       ('Марія Бондар', 'maria.bondar@example.com', NULL),
       ('Денис Ткач', 'denys.tkach@example.com', '+380 63 333 33 33'),
       ('Софія Гнатюк', 'sofia.hnatiuk@example.com', NULL)   -- клієнт без замовлень
ON CONFLICT (email) DO NOTHING;


INSERT INTO products (article, product_name, price, stock_quantity, brand_id, category_id)
VALUES ('MTN-001', 'Montana Black 400 мл чорний', 220, 40, 1, 1),
       ('MTN-002', 'Montana Black 400 мл білий', 220, 35, 1, 1),
       ('MTN-003', 'Montana Black 400 мл червоний', 220, 25, 1, 1),
       ('MOL-010', 'Molotow One4All 227HS', 180, 30, 2, 2),
       ('MOL-011', 'Molotow Grafx 2 мм', 95, 50, 2, 2),
       ('MOL-012', 'Molotow Burner', 210, 12, 2, 2),
       ('LOP-001', 'Loop Colors кеп Fat', 15, 200, 3, 3),
       ('LOP-002', 'Loop Colors кеп Skinny', 15, 180, 3, 3),
       ('MTN-A01', 'Респіратор Montana', 650, 8, 1, 4),
       ('LOP-A01', 'Рукавички нітрилові', 120, 60, 3, 4)
ON CONFLICT (article) DO NOTHING;


INSERT INTO supplies (supply_date, supplier_id)
VALUES ('2026-10-05', 1),
       ('2026-10-20', 2),
       ('2026-11-03', 1),
       ('2026-11-18', 2)
ON CONFLICT (supplier_id, supply_date) DO NOTHING;


INSERT INTO orders (ordered_at, status, customer_id, shipped_at)
VALUES ('2026-10-12 10:30', 'відправлене', 1, '2026-10-14 09:00'),
       ('2026-10-25 15:45', 'відправлене', 2, '2026-10-27 11:20'),
       ('2026-10-31 18:10', 'оплачене', 3, NULL),   -- останній день місяця пізніше за 00:00
       ('2026-11-02 09:05', 'відправлене', 1, '2026-11-04 12:00'),
       ('2026-11-08 20:15', 'скасоване', 4, NULL),
       ('2026-11-15 13:40', 'нове', 5, NULL),
       ('2026-11-20 11:00', 'оплачене', 1, NULL),
       ('2026-11-28 16:25', 'нове', 3, NULL)
ON CONFLICT (customer_id, ordered_at) DO NOTHING;


INSERT INTO supply_items (quantity, purchase_price, supply_id, product_id)
VALUES (50, 150, 1, 1),
       (40, 150, 1, 2),
       (30, 150, 1, 3),
       (40, 120, 2, 4),
       (60, 60, 2, 5),
       (15, 140, 2, 6),
       (200, 8, 3, 7),
       (180, 8, 3, 8),
       (10, 420, 4, 9),
       (70, 75, 4, 10)
ON CONFLICT (supply_id, product_id) DO NOTHING;


INSERT INTO order_items (quantity, sale_price, order_id, product_id)
VALUES (3, 220, 1, 1),
       (2, 180, 1, 4),
       (1, 180, 2, 4),
       (5, 15, 2, 7),
       (2, 220, 3, 2),
       (1, 95, 3, 5),
       (4, 220, 4, 1),
       (1, 650, 4, 9),
       (2, 210, 5, 6),
       (10, 15, 6, 8),
       (1, 120, 7, 10),
       (6, 95, 8, 5)
ON CONFLICT (order_id, product_id) DO NOTHING;
