# Лабораторна робота №2. Наповнення бази даних і запити мовою SQL

Виконавець: Борзенков Максим СТСА-25-1.

Мета: наповнити схему роботи №1 даними власної предметної області так, щоб повторне
наповнення було безпечним; отримувати з бази відповіді на питання замовника запитами з
фільтрацією, сортуванням і зʼєднанням таблиць; змінювати дані в явних транзакціях і на
досліді у двох сеансах показати, від чого залежить, чи збережеться кожна зміна. Дані й
запити цієї роботи - основа роботи №3
Предметна область: Графіті шоп.


## 1. Ключі для повторного завантаження

| Таблиця | Обмеження | Стовпці ON CONFLICT |
|---|---|---|
| `brands` | `brands_brand_name_key` | `(brand_name)` |
| `categories` | `categories_category_name_key` | `(category_name)` |
| `suppliers` | `suppliers_supplier_name_key` | `(supplier_name)` |
| `customers` | `customers_email_key` | `(email)` |
| `products` | `products_article_key` | `(article)` |
| `supplies` | `supplies_supplier_id_supply_date_key` | `(supplier_id, supply_date)` |
| `orders` | `orders_customer_id_ordered_at_key` | `(customer_id, ordered_at)` |
| `supply_items` | `supply_items_supply_id_product_id_key` | `(supply_id, product_id)` |
| `order_items` | `order_items_order_id_product_id_key` | `(order_id, product_id)` |

Зміна схеми: міграції [migrations/002_add_natural_keys.up.sql](migrations/002_add_natural_keys.up.sql), [migrations/002_add_natural_keys.down.sql](migrations/002_add_natural_keys.down.sql) (унікальні обмеження на потенційних ключах) і [migrations/003_add_nullable_columns.up.sql](migrations/003_add_nullable_columns.up.sql), [migrations/003_add_nullable_columns.down.sql](migrations/003_add_nullable_columns.down.sql) (необовʼязкові стовпці `customers.phone` і `orders.shipped_at`).

Цикл up - down - up для міграцій: результат скрипта перевірки схеми після кожного кроку.

Після up (міграції 002 і 003):

```text
"table_name"	"kind"	"name"	"definition"
"brands"	"стовпець"	"brand_id"	"integer NOT NULL GENERATED AS IDENTITY"
"brands"	"стовпець"	"brand_name"	"text NOT NULL"
"brands"	"PRIMARY KEY"	"brands_pkey"	"PRIMARY KEY (brand_id)"
"brands"	"UNIQUE"	"brands_brand_name_key"	"UNIQUE (brand_name)"
"categories"	"стовпець"	"category_id"	"integer NOT NULL GENERATED AS IDENTITY"
"categories"	"стовпець"	"category_name"	"text NOT NULL"
"categories"	"PRIMARY KEY"	"categories_pkey"	"PRIMARY KEY (category_id)"
"categories"	"UNIQUE"	"categories_category_name_key"	"UNIQUE (category_name)"
"customers"	"стовпець"	"customer_id"	"integer NOT NULL GENERATED AS IDENTITY"
"customers"	"стовпець"	"customer_name"	"text NOT NULL"
"customers"	"стовпець"	"email"	"text NOT NULL"
"customers"	"стовпець"	"phone"	"text"
"customers"	"PRIMARY KEY"	"customers_pkey"	"PRIMARY KEY (customer_id)"
"customers"	"UNIQUE"	"customers_email_key"	"UNIQUE (email)"
"order_items"	"стовпець"	"order_item_id"	"integer NOT NULL GENERATED AS IDENTITY"
"order_items"	"стовпець"	"quantity"	"integer NOT NULL"
"order_items"	"стовпець"	"sale_price"	"numeric NOT NULL"
"order_items"	"стовпець"	"order_id"	"integer NOT NULL"
"order_items"	"стовпець"	"product_id"	"integer NOT NULL"
"order_items"	"PRIMARY KEY"	"order_items_pkey"	"PRIMARY KEY (order_item_id)"
"order_items"	"UNIQUE"	"order_items_order_id_product_id_key"	"UNIQUE (order_id, product_id)"
"order_items"	"FOREIGN KEY"	"order_items_order_id_fkey"	"FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE"
"order_items"	"FOREIGN KEY"	"order_items_product_id_fkey"	"FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT"
"order_items"	"CHECK"	"order_items_quantity_check"	"CHECK ((quantity > 0))"
"order_items"	"CHECK"	"order_items_sale_price_check"	"CHECK ((sale_price > (0)::numeric))"
"orders"	"стовпець"	"order_id"	"integer NOT NULL GENERATED AS IDENTITY"
"orders"	"стовпець"	"ordered_at"	"timestamp without time zone NOT NULL"
"orders"	"стовпець"	"status"	"text NOT NULL"
"orders"	"стовпець"	"customer_id"	"integer NOT NULL"
"orders"	"стовпець"	"shipped_at"	"timestamp without time zone"
"orders"	"PRIMARY KEY"	"orders_pkey"	"PRIMARY KEY (order_id)"
"orders"	"UNIQUE"	"orders_customer_id_ordered_at_key"	"UNIQUE (customer_id, ordered_at)"
"orders"	"FOREIGN KEY"	"orders_customer_id_fkey"	"FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT"
"orders"	"CHECK"	"orders_status_check"	"CHECK ((status = ANY (ARRAY['нове'::text, 'оплачене'::text, 'відправлене'::text, 'скасоване'::text])))"
"products"	"стовпець"	"product_id"	"integer NOT NULL GENERATED AS IDENTITY"
"products"	"стовпець"	"article"	"text NOT NULL"
"products"	"стовпець"	"product_name"	"text NOT NULL"
"products"	"стовпець"	"price"	"numeric NOT NULL"
"products"	"стовпець"	"stock_quantity"	"integer NOT NULL"
"products"	"стовпець"	"brand_id"	"integer NOT NULL"
"products"	"стовпець"	"category_id"	"integer NOT NULL"
"products"	"PRIMARY KEY"	"products_pkey"	"PRIMARY KEY (product_id)"
"products"	"UNIQUE"	"products_article_key"	"UNIQUE (article)"
"products"	"FOREIGN KEY"	"products_brand_id_fkey"	"FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE RESTRICT"
"products"	"FOREIGN KEY"	"products_category_id_fkey"	"FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT"
"products"	"CHECK"	"products_price_check"	"CHECK ((price > (0)::numeric))"
"products"	"CHECK"	"products_stock_quantity_check"	"CHECK ((stock_quantity >= 0))"
"suppliers"	"стовпець"	"supplier_id"	"integer NOT NULL GENERATED AS IDENTITY"
"suppliers"	"стовпець"	"supplier_name"	"text NOT NULL"
"suppliers"	"стовпець"	"contact_phone"	"text NOT NULL"
"suppliers"	"PRIMARY KEY"	"suppliers_pkey"	"PRIMARY KEY (supplier_id)"
"suppliers"	"UNIQUE"	"suppliers_supplier_name_key"	"UNIQUE (supplier_name)"
"supplies"	"стовпець"	"supply_id"	"integer NOT NULL GENERATED AS IDENTITY"
"supplies"	"стовпець"	"supply_date"	"date NOT NULL"
"supplies"	"стовпець"	"supplier_id"	"integer NOT NULL"
"supplies"	"PRIMARY KEY"	"supplies_pkey"	"PRIMARY KEY (supply_id)"
"supplies"	"UNIQUE"	"supplies_supplier_id_supply_date_key"	"UNIQUE (supplier_id, supply_date)"
"supplies"	"FOREIGN KEY"	"supplies_supplier_id_fkey"	"FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE RESTRICT"
"supply_items"	"стовпець"	"supply_item_id"	"integer NOT NULL GENERATED AS IDENTITY"
"supply_items"	"стовпець"	"quantity"	"integer NOT NULL"
"supply_items"	"стовпець"	"purchase_price"	"numeric NOT NULL"
"supply_items"	"стовпець"	"supply_id"	"integer NOT NULL"
"supply_items"	"стовпець"	"product_id"	"integer NOT NULL"
"supply_items"	"PRIMARY KEY"	"supply_items_pkey"	"PRIMARY KEY (supply_item_id)"
"supply_items"	"UNIQUE"	"supply_items_supply_id_product_id_key"	"UNIQUE (supply_id, product_id)"
"supply_items"	"FOREIGN KEY"	"supply_items_product_id_fkey"	"FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT"
"supply_items"	"FOREIGN KEY"	"supply_items_supply_id_fkey"	"FOREIGN KEY (supply_id) REFERENCES supplies(supply_id) ON DELETE CASCADE"
"supply_items"	"CHECK"	"supply_items_purchase_price_check"	"CHECK ((purchase_price > (0)::numeric))"
"supply_items"	"CHECK"	"supply_items_quantity_check"	"CHECK ((quantity > 0))"
```

Після down:

```text
"table_name"	"kind"	"name"	"definition"
"brands"	"стовпець"	"brand_id"	"integer NOT NULL GENERATED AS IDENTITY"
"brands"	"стовпець"	"brand_name"	"text NOT NULL"
"brands"	"PRIMARY KEY"	"brands_pkey"	"PRIMARY KEY (brand_id)"
"categories"	"стовпець"	"category_id"	"integer NOT NULL GENERATED AS IDENTITY"
"categories"	"стовпець"	"category_name"	"text NOT NULL"
"categories"	"PRIMARY KEY"	"categories_pkey"	"PRIMARY KEY (category_id)"
"customers"	"стовпець"	"customer_id"	"integer NOT NULL GENERATED AS IDENTITY"
"customers"	"стовпець"	"customer_name"	"text NOT NULL"
"customers"	"стовпець"	"email"	"text NOT NULL"
"customers"	"PRIMARY KEY"	"customers_pkey"	"PRIMARY KEY (customer_id)"
"customers"	"UNIQUE"	"customers_email_key"	"UNIQUE (email)"
"order_items"	"стовпець"	"order_item_id"	"integer NOT NULL GENERATED AS IDENTITY"
"order_items"	"стовпець"	"quantity"	"integer NOT NULL"
"order_items"	"стовпець"	"sale_price"	"numeric NOT NULL"
"order_items"	"стовпець"	"order_id"	"integer NOT NULL"
"order_items"	"стовпець"	"product_id"	"integer NOT NULL"
"order_items"	"PRIMARY KEY"	"order_items_pkey"	"PRIMARY KEY (order_item_id)"
"order_items"	"FOREIGN KEY"	"order_items_order_id_fkey"	"FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE"
"order_items"	"FOREIGN KEY"	"order_items_product_id_fkey"	"FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT"
"order_items"	"CHECK"	"order_items_quantity_check"	"CHECK ((quantity > 0))"
"order_items"	"CHECK"	"order_items_sale_price_check"	"CHECK ((sale_price > (0)::numeric))"
"orders"	"стовпець"	"order_id"	"integer NOT NULL GENERATED AS IDENTITY"
"orders"	"стовпець"	"ordered_at"	"timestamp without time zone NOT NULL"
"orders"	"стовпець"	"status"	"text NOT NULL"
"orders"	"стовпець"	"customer_id"	"integer NOT NULL"
"orders"	"PRIMARY KEY"	"orders_pkey"	"PRIMARY KEY (order_id)"
"orders"	"FOREIGN KEY"	"orders_customer_id_fkey"	"FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT"
"orders"	"CHECK"	"orders_status_check"	"CHECK ((status = ANY (ARRAY['нове'::text, 'оплачене'::text, 'відправлене'::text, 'скасоване'::text])))"
"products"	"стовпець"	"product_id"	"integer NOT NULL GENERATED AS IDENTITY"
"products"	"стовпець"	"article"	"text NOT NULL"
"products"	"стовпець"	"product_name"	"text NOT NULL"
"products"	"стовпець"	"price"	"numeric NOT NULL"
"products"	"стовпець"	"stock_quantity"	"integer NOT NULL"
"products"	"стовпець"	"brand_id"	"integer NOT NULL"
"products"	"стовпець"	"category_id"	"integer NOT NULL"
"products"	"PRIMARY KEY"	"products_pkey"	"PRIMARY KEY (product_id)"
"products"	"UNIQUE"	"products_article_key"	"UNIQUE (article)"
"products"	"FOREIGN KEY"	"products_brand_id_fkey"	"FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE RESTRICT"
"products"	"FOREIGN KEY"	"products_category_id_fkey"	"FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT"
"products"	"CHECK"	"products_price_check"	"CHECK ((price > (0)::numeric))"
"products"	"CHECK"	"products_stock_quantity_check"	"CHECK ((stock_quantity >= 0))"
"suppliers"	"стовпець"	"supplier_id"	"integer NOT NULL GENERATED AS IDENTITY"
"suppliers"	"стовпець"	"supplier_name"	"text NOT NULL"
"suppliers"	"стовпець"	"contact_phone"	"text NOT NULL"
"suppliers"	"PRIMARY KEY"	"suppliers_pkey"	"PRIMARY KEY (supplier_id)"
"supplies"	"стовпець"	"supply_id"	"integer NOT NULL GENERATED AS IDENTITY"
"supplies"	"стовпець"	"supply_date"	"date NOT NULL"
"supplies"	"стовпець"	"supplier_id"	"integer NOT NULL"
"supplies"	"PRIMARY KEY"	"supplies_pkey"	"PRIMARY KEY (supply_id)"
"supplies"	"FOREIGN KEY"	"supplies_supplier_id_fkey"	"FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE RESTRICT"
"supply_items"	"стовпець"	"supply_item_id"	"integer NOT NULL GENERATED AS IDENTITY"
"supply_items"	"стовпець"	"quantity"	"integer NOT NULL"
"supply_items"	"стовпець"	"purchase_price"	"numeric NOT NULL"
"supply_items"	"стовпець"	"supply_id"	"integer NOT NULL"
"supply_items"	"стовпець"	"product_id"	"integer NOT NULL"
"supply_items"	"PRIMARY KEY"	"supply_items_pkey"	"PRIMARY KEY (supply_item_id)"
"supply_items"	"FOREIGN KEY"	"supply_items_product_id_fkey"	"FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT"
"supply_items"	"FOREIGN KEY"	"supply_items_supply_id_fkey"	"FOREIGN KEY (supply_id) REFERENCES supplies(supply_id) ON DELETE CASCADE"
"supply_items"	"CHECK"	"supply_items_purchase_price_check"	"CHECK ((purchase_price > (0)::numeric))"
"supply_items"	"CHECK"	"supply_items_quantity_check"	"CHECK ((quantity > 0))"
```

Після повторного up:

```text
"table_name"	"kind"	"name"	"definition"
"brands"	"стовпець"	"brand_id"	"integer NOT NULL GENERATED AS IDENTITY"
"brands"	"стовпець"	"brand_name"	"text NOT NULL"
"brands"	"PRIMARY KEY"	"brands_pkey"	"PRIMARY KEY (brand_id)"
"categories"	"стовпець"	"category_id"	"integer NOT NULL GENERATED AS IDENTITY"
"categories"	"стовпець"	"category_name"	"text NOT NULL"
"categories"	"PRIMARY KEY"	"categories_pkey"	"PRIMARY KEY (category_id)"
"customers"	"стовпець"	"customer_id"	"integer NOT NULL GENERATED AS IDENTITY"
"customers"	"стовпець"	"customer_name"	"text NOT NULL"
"customers"	"стовпець"	"email"	"text NOT NULL"
"customers"	"PRIMARY KEY"	"customers_pkey"	"PRIMARY KEY (customer_id)"
"customers"	"UNIQUE"	"customers_email_key"	"UNIQUE (email)"
"order_items"	"стовпець"	"order_item_id"	"integer NOT NULL GENERATED AS IDENTITY"
"order_items"	"стовпець"	"quantity"	"integer NOT NULL"
"order_items"	"стовпець"	"sale_price"	"numeric NOT NULL"
"order_items"	"стовпець"	"order_id"	"integer NOT NULL"
"order_items"	"стовпець"	"product_id"	"integer NOT NULL"
"order_items"	"PRIMARY KEY"	"order_items_pkey"	"PRIMARY KEY (order_item_id)"
"order_items"	"FOREIGN KEY"	"order_items_order_id_fkey"	"FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE"
"order_items"	"FOREIGN KEY"	"order_items_product_id_fkey"	"FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT"
"order_items"	"CHECK"	"order_items_quantity_check"	"CHECK ((quantity > 0))"
"order_items"	"CHECK"	"order_items_sale_price_check"	"CHECK ((sale_price > (0)::numeric))"
"orders"	"стовпець"	"order_id"	"integer NOT NULL GENERATED AS IDENTITY"
"orders"	"стовпець"	"ordered_at"	"timestamp without time zone NOT NULL"
"orders"	"стовпець"	"status"	"text NOT NULL"
"orders"	"стовпець"	"customer_id"	"integer NOT NULL"
"orders"	"PRIMARY KEY"	"orders_pkey"	"PRIMARY KEY (order_id)"
"orders"	"FOREIGN KEY"	"orders_customer_id_fkey"	"FOREIGN KEY (customer_id) REFERENCES customers(customer_id) ON DELETE RESTRICT"
"orders"	"CHECK"	"orders_status_check"	"CHECK ((status = ANY (ARRAY['нове'::text, 'оплачене'::text, 'відправлене'::text, 'скасоване'::text])))"
"products"	"стовпець"	"product_id"	"integer NOT NULL GENERATED AS IDENTITY"
"products"	"стовпець"	"article"	"text NOT NULL"
"products"	"стовпець"	"product_name"	"text NOT NULL"
"products"	"стовпець"	"price"	"numeric NOT NULL"
"products"	"стовпець"	"stock_quantity"	"integer NOT NULL"
"products"	"стовпець"	"brand_id"	"integer NOT NULL"
"products"	"стовпець"	"category_id"	"integer NOT NULL"
"products"	"PRIMARY KEY"	"products_pkey"	"PRIMARY KEY (product_id)"
"products"	"UNIQUE"	"products_article_key"	"UNIQUE (article)"
"products"	"FOREIGN KEY"	"products_brand_id_fkey"	"FOREIGN KEY (brand_id) REFERENCES brands(brand_id) ON DELETE RESTRICT"
"products"	"FOREIGN KEY"	"products_category_id_fkey"	"FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT"
"products"	"CHECK"	"products_price_check"	"CHECK ((price > (0)::numeric))"
"products"	"CHECK"	"products_stock_quantity_check"	"CHECK ((stock_quantity >= 0))"
"suppliers"	"стовпець"	"supplier_id"	"integer NOT NULL GENERATED AS IDENTITY"
"suppliers"	"стовпець"	"supplier_name"	"text NOT NULL"
"suppliers"	"стовпець"	"contact_phone"	"text NOT NULL"
"suppliers"	"PRIMARY KEY"	"suppliers_pkey"	"PRIMARY KEY (supplier_id)"
"supplies"	"стовпець"	"supply_id"	"integer NOT NULL GENERATED AS IDENTITY"
"supplies"	"стовпець"	"supply_date"	"date NOT NULL"
"supplies"	"стовпець"	"supplier_id"	"integer NOT NULL"
"supplies"	"PRIMARY KEY"	"supplies_pkey"	"PRIMARY KEY (supply_id)"
"supplies"	"FOREIGN KEY"	"supplies_supplier_id_fkey"	"FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id) ON DELETE RESTRICT"
"supply_items"	"стовпець"	"supply_item_id"	"integer NOT NULL GENERATED AS IDENTITY"
"supply_items"	"стовпець"	"quantity"	"integer NOT NULL"
"supply_items"	"стовпець"	"purchase_price"	"numeric NOT NULL"
"supply_items"	"стовпець"	"supply_id"	"integer NOT NULL"
"supply_items"	"стовпець"	"product_id"	"integer NOT NULL"
"supply_items"	"PRIMARY KEY"	"supply_items_pkey"	"PRIMARY KEY (supply_item_id)"
"supply_items"	"FOREIGN KEY"	"supply_items_product_id_fkey"	"FOREIGN KEY (product_id) REFERENCES products(product_id) ON DELETE RESTRICT"
"supply_items"	"FOREIGN KEY"	"supply_items_supply_id_fkey"	"FOREIGN KEY (supply_id) REFERENCES supplies(supply_id) ON DELETE CASCADE"
"supply_items"	"CHECK"	"supply_items_purchase_price_check"	"CHECK ((purchase_price > (0)::numeric))"
"supply_items"	"CHECK"	"supply_items_quantity_check"	"CHECK ((quantity > 0))"
```

## 2. Скрипт наповнення

Файл: [seed-data.sql](seed-data.sql)

Результат скрипта підрахунку рядків після першого запуску:

```text
"table_name"	"row_count"
"brands"	4
"categories"	4
"customers"	6
"order_items"	12
"orders"	8
"products"	10
"suppliers"	3
"supplies"	4
"supply_items"	10
```

Рядки, додані для вимог до даних:

- NULL у стовпці без NOT NULL: `customers.phone` - NULL у клієнтів Ірини Мельник, Марії Бондар і Софії Гнатюк, значення в решти трьох; `orders.shipped_at` - NULL у замовлень зі статусами «оплачене», «скасоване» і «нове», значення в відправлених.
- Рядки, на які не посилається жоден рядок іншої таблиці: бренд Ironlak (без товарів), постачальник «Арт Імпорт» (без поставок), клієнтка Софія Гнатюк (без замовлень).
- Останній день місяця пізніше за 00:00: замовлення від 2026-10-31 18:10. Замовлення охоплюють жовтень і листопад 2026 року.

## 3. Ідемпотентність

| Дія | Повідомлення СУБД | Кількість рядків у таблицях |
|---|---|---|
| перший запуск `seed-data.sql` | `Query returned successfully` | як у розділі 2 |
| другий запуск `seed-data.sql` | `Query returned successfully` | без змін |
| команда INSERT для таблиці подій окремо | `INSERT 0 0` | без змін |
| та сама команда без ON CONFLICT | `ERROR: duplicate key value violates unique constraint "order_items_order_id_product_id_key"` | без змін |

Обмеження, яке захистило кожну таблицю від дублікатів: унікальність назви - для брендів, категорій і постачальників; унікальність email - для клієнтів; унікальність артикула - для товарів; унікальність пари «постачальник - дата» - для поставок; унікальність пари «клієнт - час замовлення» - для замовлень; унікальність пари «документ - товар» - для позицій поставки й позицій замовлення.

## 4. Запити з фільтрацією і сортуванням

Файл: [queries.sql](queries.sql)

| № | Питання замовника | Використані конструкції | Рядків |
|---|---|---|---|
| 1 | Які товари коштують від 100 грн і мають залишок менше 50 штук? | порівняння, AND, ORDER BY | 6 |
| 2 | Які товари коштують від 90 до 220 грн включно? | BETWEEN, ORDER BY | 7 |
| 3 | Які замовлення мають статус «нове» або «оплачене»? | IN, ORDER BY | 4 |
| 4 | Які товари мають назву, що починається зі слова Montana? | LIKE, ORDER BY | 3 |
| 5 | Які замовлення клієнтів 1 або 3 за листопад 2026 року ще не відправлені? | AND, OR з дужками, IS NULL, період напівінтервалом, ORDER BY | 2 |
| 6 | Які два останні відправлені замовлення? | IS NOT NULL, ORDER BY з LIMIT | 2 |

### Запити з NULL

```sql
-- запит, який губить рядки з NULL; рядків: 2
SELECT customer_id, customer_name, phone
FROM customers
WHERE phone NOT LIKE '+380 50%';
```

```sql
-- виправлений запит; рядків: 5
SELECT customer_id, customer_name, phone
FROM customers
WHERE phone NOT LIKE '+380 50%' OR phone IS NULL;
```

Пояснення трозначною логікою: у клієнтів без телефону значення `phone` дорівнює NULL, тобто невідоме. Порівняння `NULL NOT LIKE '+380 50%'` дає не «істина» і не «хиба», а «невідомо». Умова WHERE лишає лише рядки з результатом «істина», тому три клієнти без телефону випали з першого запиту, хоча їхній телефон точно не починається з +380 50. Умова `OR phone IS NULL` додає ці рядки назад.

## 5. Запити зі зʼєднанням таблиць

### Зʼєднання 1. Внутрішнє зʼєднання двох таблиць

```sql
SELECT p.article, p.product_name, p.price, b.brand_name
FROM products AS p
JOIN brands AS b ON b.brand_id = p.brand_id
ORDER BY p.article;
```

Рядків: 10. Чому саме стільки: у таблиці `products` 10 рядків. Стовпець `brand_id` має NOT NULL, тому кожен товар посилається на бренд; REFERENCES гарантує, що такий бренд існує, а первинний ключ `brands` - що він один. Отже, кожен товар знаходить рівно одну пару. Бренд Ironlak не має товарів і в результат не входить.

### Зʼєднання 2. Таблиці «поганої» таблиці роботи №1

```sql
SELECT o.order_id, o.ordered_at, o.status, c.customer_name, c.email,
       p.article, p.product_name, b.brand_name, cat.category_name,
       p.price, oi.quantity, oi.sale_price
FROM order_items AS oi
JOIN orders AS o ON o.order_id = oi.order_id
JOIN customers AS c ON c.customer_id = o.customer_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN brands AS b ON b.brand_id = p.brand_id
JOIN categories AS cat ON cat.category_id = p.category_id
ORDER BY o.order_id, p.article;
```

Рядків: 12. Чому саме стільки: у `order_items` 12 рядків. Усі зовнішні ключі (`order_id`, `product_id`, `customer_id`, `brand_id`, `category_id`) мають NOT NULL і REFERENCES на первинні ключі, тому кожна позиція замовлення знаходить рівно одну пару в кожній із п'яти таблиць, і рядки не губляться й не множаться.

Логічний порядок виконання:

1. FROM і JOIN: беруться 12 позицій замовлення; до кожної приєднуються замовлення, клієнт, товар, бренд і категорія. Рядків лишається 12.
2. WHERE: умови немає, тому нічого не відкидається.
3. SELECT: з утвореного широкого рядка вибираються 12 стовпців.
4. ORDER BY і LIMIT: рядки сортуються за номером замовлення й артикулом; LIMIT не заданий, тому лишаються всі 12.

Порівняння з «поганою» таблицею роботи №1: стовпці збігаються (код замовлення, дата, статус, імʼя та email клієнта, артикул, назви товару, бренду й категорії, ціна, кількість і ціна продажу), а рядків по одному на кожну подію (позицію замовлення), як і в «поганій» таблиці. Різниця в тому, що тепер дані клієнта, товару, бренду й категорії зберігаються один раз, а в цьому запиті збираються з окремих таблиць.

### Зʼєднання 3. Рядки без пари

```sql
SELECT b.brand_id, b.brand_name
FROM brands AS b
LEFT JOIN products AS p ON p.brand_id = b.brand_id
WHERE p.product_id IS NULL;
```

Рядків: 1. Чому саме стільки: без WHERE ліве зʼєднання дає 11 рядків: 10 товарів, кожен з одним брендом, і бренд Ironlak без пари (у стовпцях товару в нього NULL). Умова `p.product_id IS NULL` лишає лише цей рядок, бо `product_id` - первинний ключ, який у справжнього товару не буває NULL.

## 6. Зміна і видалення даних

Файл: [data-changes.sql](data-changes.sql)

| Зміна | Рядків у SELECT | Повідомлення СУБД | Завершення |
|---|---|---|---|
| UPDATE: ціни товарів Montana дорожчих за 200 грн знижено на 10% | 4 | `UPDATE 4` | COMMIT |
| UPDATE: клієнтці Ірині Мельник внесено номер телефону | 1 | `UPDATE 1` | COMMIT |
| DELETE: видалено клієнтку Софію Гнатюк, яка не має замовлень | 1 | `DELETE 1` | COMMIT |

### Реакції на видалення

| Звʼязок | Реакція | Що сталося з повʼязаними рядками | Повідомлення СУБД |
|---|---|---|---|
| brands - products | RESTRICT | видалення бренду Montana відхилено, товари лишилися на місці; транзакцію завершено ROLLBACK | `update or delete on table "brands" violates RESTRICT setting of foreign key constraint "products_brand_id_fkey" on table "products"` |
| orders - order_items | CASCADE | після видалення замовлення від 2026-10-31 18:10 у `order_items` лишилося 10 рядків замість 12: дві його позиції видалено каскадом; ROLLBACK повернув усі 12 | `DELETE 1` |

## 7. Явні транзакції

Файл: [transactions.sql](transactions.sql)

Операція: оплата замовлення. Статус замовлення змінюється на «оплачене» (таблиця `orders`, один рядок), і зі складу списується куплена кількість товару (таблиця `products`, один рядок). Операція має сенс лише повністю: оплачене замовлення без списання залишку (або навпаки) дає помилку обліку.

### Частина 1. COMMIT

Замовлення клієнта 5 від 2026-11-15 13:40: 10 кепів LOP-002.

| Команда | Повідомлення СУБД |
|---|---|
| BEGIN | `BEGIN` |
| UPDATE orders SET status = 'оплачене' ... | `UPDATE 1` |
| UPDATE products SET stock_quantity = stock_quantity - 10 ... | `UPDATE 1` |
| COMMIT | `COMMIT` |

Стан після COMMIT: статус замовлення «оплачене», залишок LOP-002 - 170 (було 180). Обидві зміни збережено.

### Частина 2. ROLLBACK

Замовлення клієнта 3 від 2026-11-28 16:25: 6 одиниць MOL-011.

Усередині транзакції після двох UPDATE (`UPDATE 1`, `UPDATE 1`): статус «оплачене», залишок MOL-011 - 44. Після `ROLLBACK`: статус «нове», залишок - 50, тобто стан такий, як перед BEGIN.

### Частина 3. Помилка всередині транзакції

Те саме замовлення, але зі списанням 100 одиниць замість 6 (залишок лише 50).

| Команда | Повідомлення СУБД |
|---|---|
| BEGIN | `BEGIN` |
| перша зміна (статус «оплачене») | `UPDATE 1` |
| друга зміна (списати 100 одиниць) | `ERROR: new row for relation "products" violates check constraint "products_stock_quantity_check"` |
| SELECT | `ERROR: current transaction is aborted, commands ignored until end of transaction block` |
| COMMIT | `ROLLBACK` |

Стан даних після завершення: статус замовлення «нове», тобто першої зміни теж немає: транзакція відкотилася цілком.

## 8. Втрачене оновлення

Файл: [lost-update.sql](lost-update.sql)

Стовпець: `products.price`, товар MOL-010, початкове значення 180. Зміна сеансу А: знизити ціну на 10 %. Зміна сеансу Б: підвищити ціну на 30 грн. Очікуваний результат: 180 * 0.9 + 30 = 192.

### Дослід 1. READ COMMITTED

| Крок | Сеанс А | Сеанс Б |
|---|---|---|
| 1 | `BEGIN;` ціна 180 | |
| 2 | | `BEGIN;` ціна 180 |
| 3 | записує 162 | |
| 4 | | записує 210 і **чекає** на блокування |
| 5 | `COMMIT` | `UPDATE 1`: запис виконано |
| 6 | | `COMMIT`; у базі 210 |

Значення в базі наприкінці: 210 замість 192. Зміну сеансу А втрачено.

### Дослід 2. REPEATABLE READ

| Крок | Сеанс А | Сеанс Б |
|---|---|---|
| 1 | `BEGIN ISOLATION LEVEL REPEATABLE READ;` ціна 180 | |
| 2 | | `BEGIN ISOLATION LEVEL REPEATABLE READ;` ціна 180 |
| 3 | записує 162 | |
| 4 | | записує 210 і **чекає** на блокування |
| 5 | `COMMIT` | `ERROR: could not serialize access due to concurrent update` |
| 6 | | `ROLLBACK` |
| 7 | | нова транзакція: читає 162, записує 192, `COMMIT` |

Значення в базі наприкінці: 192, як і очікувалось.

### Дослід 3. Зміна відносно поточного значення

| Крок | Сеанс А | Сеанс Б |
|---|---|---|
| 1 | `BEGIN;` | |
| 2 | | `BEGIN;` |
| 3 | `UPDATE ... SET price = price * 0.9` | |
| 4 | | `UPDATE ... SET price = price + 30`, **чекає** на блокування |
| 5 | `COMMIT` | `UPDATE 1`: рахує від уже зміненого значення 162 |
| 6 | | `COMMIT`; у базі 192.0 |

Значення в базі наприкінці: 192.0 без помилки.

### Висновок

У досліді 1 обидва сеанси прочитали 180 і порахували нове значення кожен сам, а записали готове число. Сеанс Б дочекався COMMIT сеансу А, але все одно записав 210, обчислене від застарілого 180, тому зміна сеансу А перезаписана. У досліді 2 рівень REPEATABLE READ не дозволяє сеансу Б змінити рядок, який після його знімка змінила інша транзакція: СУБД повертає помилку, сеанс Б відкочується, заново читає 162 й записує 192. У досліді 3 нове значення обчислює сама СУБД з поточного: після COMMIT сеансу А сеанс Б бачить уже змінений рядок і рахує 162 + 30, тому результат правильний без помилки.

## 9. Повний прогін у порожній базі

| Дія в базі dbsa_check | Результат |
|---|---|
| файли `*.up.sql` за зростанням номерів (001, 002, 003) | без помилок |
| цикл down - up міграцій 002 і 003 | після down нових UNIQUE та стовпців `phone`, `shipped_at` немає, після up вони на місці |
| перший запуск `seed-data.sql` і скрипт підрахунку рядків | збігається з розділом 2 |
| другий запуск `seed-data.sql` і скрипт підрахунку рядків | той самий результат |
| запити `queries.sql` | кількість рядків збігається з розділами 4 і 5 |

Виправлені розбіжності, якщо вони були: розбіжностей не було.