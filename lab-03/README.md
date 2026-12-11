# Лабораторна робота №3. Аналітичні запити та звітність

Виконавець: Борзенков Максим СТСА-25-1.

Предметна область: Графіті шоп.

## 1. Запити на показники

Файл: [analytic-queries.sql](analytic-queries.sql)

| № | Питання замовника | Використані конструкції | Результат |
|---|---|---|---|
| 1 | Скільки замовлень не скасовано і яка їхня загальна виручка? | JOIN, WHERE, count(DISTINCT), sum | 7 замовлень, 4180.00 грн |
| 2 | Які клієнти за листопад 2026 року замовили не скасованих товарів на суму понад 500 грн? | GROUP BY, WHERE разом з HAVING, sum | Олег Коваль - 1650.00, Андрій Шевчук - 570.00 |
| 3 | Скільки замовлень зробив кожен клієнт і скільки з них ще не відправлено? | GROUP BY, CASE усередині count | 5 клієнтів: 3 і 1, 1 і 0, 2 і 2, 1 і 1, 1 і 1 |
| 4 | Які товари дорожчі за середню ціну всіх товарів? | підзапит у WHERE, avg | 5 товарів (середня ціна 194.50) |
| 5 | Яка середня сума замовлення? | підзапит у FROM, avg | 575.00 грн |
| 6 | Скільки товарів у кожного бренду, разом із брендами без товарів? | LEFT JOIN, GROUP BY, count(стовпця) | Montana 4, Loop Colors 3, Molotow 3, Ironlak 0 |

Що станеться, якщо умову з HAVING перенести у WHERE: у запиті 2 умова `sum(oi.quantity * oi.sale_price) > 500` перевіряє суму по групі клієнта. WHERE виконується раніше за GROUP BY, коли груп ще немає, а є окремі позиції замовлень, тому агрегатну функцію там записати не можна: PostgreSQL відповість помилкою `aggregate functions are not allowed in WHERE`. Умову на окремий рядок (дата і статус) лишається у WHERE, умова на суму групи - у HAVING.

Чому `count(*)` для групи без подій дає 1, а `count(стовпця)` - 0: у запиті 6 бренд Ironlak не має товарів, але лівий зʼєднання зберігає його одним рядком, де всі стовпці товару дорівнюють NULL. `count(*)` рахує рядки, тому дав би 1. `count(p.product_id)` рахує лише значення, що не є NULL, і дає 0.

## 2. Віконні функції

Файл: [window-queries.sql](window-queries.sql)

### Запит 1. Ранжування

```sql
SELECT p.article,
       sum(oi.quantity) AS units_sold,
       rank() OVER (ORDER BY sum(oi.quantity) DESC) AS rank_place,
       dense_rank() OVER (ORDER BY sum(oi.quantity) DESC) AS dense_place,
       row_number() OVER (ORDER BY sum(oi.quantity) DESC, p.article) AS row_place
FROM order_items AS oi
JOIN products AS p ON p.product_id = oi.product_id
GROUP BY p.product_id, p.article
ORDER BY rank_place, p.article;
```

Результат: 9 рядків (товар MTN-003 не продавався). Нічия: MOL-011 і MTN-001 (по 7 одиниць), MOL-012 і MTN-002 (по 2), LOP-A01 і MTN-A01 (по 1). Місця за `rank`: 1, 2, 2, 4, 5, 6, 6, 8, 8; за `dense_rank`: 1, 2, 2, 3, 4, 5, 5, 6, 6; за `row_number`: 1, 2, 3, 4, 5, 6, 7, 8, 9 (нічиї розрізнено за артикулом). Обрано функцію `rank`, бо для рейтингу товарів нічия має ділити місце, а наступне після неї місце пропускається (товари з рівним результатом не мають різних місць, як у `row_number`; чесніше за `dense_rank`, який не показує, скільки товарів стоїть вище).

### Запит 2. Накопичувальний підсумок

```sql
SELECT d.order_day,
       d.revenue_sum,
       sum(d.revenue_sum) OVER (ORDER BY d.order_day) AS running_total
FROM (SELECT CAST(o.ordered_at AS date) AS order_day,
             sum(oi.quantity * oi.sale_price) AS revenue_sum
      FROM orders AS o
      JOIN order_items AS oi ON oi.order_id = o.order_id
      WHERE o.ordered_at >= '2026-11-01' AND o.ordered_at < '2026-12-01'
        AND o.status <> 'скасоване'
      GROUP BY CAST(o.ordered_at AS date)) AS d
ORDER BY d.order_day;
```

Результат: 4 рядки - виручка за день 1530, 150, 120, 570; накопичувальний підсумок 1530, 1680, 1800, 2370 (2, 15, 20 і 28 листопада). Скасоване замовлення 8 листопада в підсумок не входить.

### Запит 3. Ковзне середнє

```sql
SELECT d.order_day,
       d.revenue_sum,
       round(avg(d.revenue_sum) OVER (ORDER BY d.order_day
                                      ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg
FROM (SELECT CAST(o.ordered_at AS date) AS order_day,
             sum(oi.quantity * oi.sale_price) AS revenue_sum
      FROM orders AS o
      JOIN order_items AS oi ON oi.order_id = o.order_id
      WHERE o.ordered_at >= '2026-11-01' AND o.ordered_at < '2026-12-01'
        AND o.status <> 'скасоване'
      GROUP BY CAST(o.ordered_at AS date)) AS d
ORDER BY d.order_day;
```

| Рядок | Значення | Дні, що ввійшли в рамку |
|---|---|---|
| 2 листопада | 1530.00 | лише 2 листопада (раніших днів немає) |
| 15 листопада | 840.00 | 2 і 15 листопада |
| 20 листопада | 600.00 | 2, 15 і 20 листопада |
| 28 листопада | 280.00 | 15, 20 і 28 листопада |

Чому це не «середнє за три календарні дні»: рамка `ROWS BETWEEN 2 PRECEDING AND CURRENT ROW` рахує рядки результату, а не календарні дні. Дні без замовлень (наприклад, 3-14 листопада) у результаті не мають рядків, тому для 28 листопада в рамку входять 15 і 20 листопада, хоча між 15 і 28 листопада 13 календарних днів. На початку періоду рамка коротша, ніж три рядки.

### Вікно проти групування

Запит 2 із вікном повертає 4 рядки: по одному на день, і в кожному поряд зі значенням дня видно накопичену суму 1530, 1680, 1800, 2370. Той самий розріз через звичайний `GROUP BY` повертає теж 4 рядки (суми за день), але нічого про накопичення в них немає. Якщо ж згорнути все до одного підсумку (`GROUP BY` без розрізу), буде один рядок 2370. Лише варіант із вікном лишає кожен день окремим рядком і водночас показує значення, що залежить від інших рядків.

## 3. Дослід з індексом

Файл генерації: [generate-data.sql](generate-data.sql)

База заміру: `dbsa_big`. Рядків у таблиці подій `order_items` після генерації: 100000.

Запит заміру (50 позицій одного товару зі ста тисяч):

```sql
EXPLAIN ANALYZE
SELECT * FROM order_items WHERE product_id = 10042;
```

| Показник | До індексу | Після індексу |
|---|---|---|
| рядок плану | `Seq Scan on order_items` | `<Seq Scan on order_items  (cost=0.00..1887.00 rows=50 width=21) (actual time=0.019..4.014 rows=50.00 loops=1)>` |
| рядків таблиці перевірено | `Rows Removed by Filter: <99950>` | `<число або: рядків не відкидалось>` |
| `Execution Time`, мс (типове з трьох запусків) | <4.032> | <4.032> |

Міграція індексу: [migrations/004_add_order_items_product_id_index.up.sql](migrations/004_add_order_items_product_id_index.up.sql), [migrations/004_add_order_items_product_id_index.down.sql](migrations/004_add_order_items_product_id_index.down.sql). Цикл up - down - up: після `down` у плані лишається `Seq Scan`, назва індексу зникла; після повторного `up` назва індексу `order_items_product_id_idx` знову в плані. Міграцію також виконано в робочій базі `dbsa`.

Ціна індексу: розмір таблиці `order_items` - <5096 kB>, розмір індексу `order_items_product_id_idx` - <712 kB> (скрипт [table-size.sql](table-size.sql)); друга складова ціни: кожна команда INSERT, UPDATE і DELETE має оновити всі індекси таблиці, тому вони виконуються повільніше.

### Запити, яким індекс не допоміг

| Запит | Очікування | План | Чому |
|---|---|---|---|
| `... WHERE product_id::text LIKE '%42'` | індекс не допоможе | `<Seq Scan on order_items  (cost=0.00..2387.00 rows=4000 width=21) (actual time=0.089..7.194 rows=1000.00 loops=1)>` | шаблон починається з `%`, тому за ним не можна знайти початок діапазону у впорядкованому індексі; до того ж умова застосована до текстового запису числа, а не до самого стовпця |
| `... WHERE product_id <> 10042` | індекс не допоможе | `<Seq Scan on order_items  (cost=0.00..1887.00 rows=99950 width=21) (actual time=0.011..5.656 rows=99950.00 loops=1)>` | умові відповідає майже кожен рядок (99 950 зі ста тисяч), тому послідовно читати таблицю дешевше, ніж обходити індекс |

## 4. Два навантаження

Файл: [workload-queries.sql](workload-queries.sql)

| Запит | План | `Execution Time`, 0.090 ms |
|---|---|---|
| пошук за зовнішнім ключем (крок 3) | `<Bitmap Heap Scan on order_items  (cost=4.68..160.53 rows=50 width=21) (actual time=0.027..0.075 rows=50.00 loops=1)>` | <мс> |
| аналітичний звіт за днями і розрізом | `<Seq Scan on order_items oi  (cost=0.00..1637.00 rows=100000 width=17) (actual time=0.003..3.806 rows=100000.00 loops=1), ->  Hash Join  (cost=3291.57..5967.52 rows=100000 width=45) (actual time=12.381..57.875 rows=100000.00 loops=1), GroupAggregate  (cost=17348.84..20598.84 rows=100000 width=76) (actual time=78.569..101.425 rows=348.00 loops=1), GroupAggregate  (cost=17348.84..20598.84 rows=100000 width=76) (actual time=78.569..101.425 rows=348.00 loops=1)>` | <Execution Time: 102.147 ms> |

Чому індекс прискорив один запит і не прискорив другий: перший запит шукає 50 позицій одного товару зі ста тисяч, і індекс дозволяє перейти одразу до потрібних рядків. Другий запит читає кожну позицію замовлення, бо кожна входить у якусь групу «день і категорія»: потрібні всі сто тисяч рядків, а не окремі. Для такого читання послідовний прохід по таблиці дешевший за обхід індексу, тому планувальник його й обирає, а час визначає обсяг даних і обчислення (з'єднання, групування, сортування), а не пошук.

### Робоча база і сховище

| Питання | Тип питання | Скільки рядків читає запит | Як часто виконується | Якщо дані застаріли на годину |
|---|---|---|---|---|
| Скільки зараз на складі товару MTN-001? | про «зараз» | 1 рядок товару | під час кожного перегляду та кожного замовлення, постійно | можна продати товар, якого вже немає, або відмовити, хоча він є |
| На якому етапі зараз замовлення клієнта? | про «зараз» | кілька замовлень одного клієнта | щоразу, коли клієнт відкриває статус, постійно | клієнт бачить старий статус і дзвонить у підтримку |
| Яка виручка за кожен день і кожну категорію за листопад? | за період | усі позиції замовлень за період (у dbsa_big - 100 000) | раз на день або на тиждень | майже ніяк: звіт будують за повні дні |
| Які товари найкраще продавалися за квартал? | за період | усі позиції замовлень за квартал | раз на місяць або на квартал | майже ніяк: вплив години на квартальний підсумок непомітний |

Частота завантаження сховища: раз на добу, вночі, після закриття магазину. Обґрунтування: обидва питання за період (виручка за днями й категоріями, найпопулярніші товари за квартал) задають раз на добу або рідше і про повні дні, тому добова затримка їм не шкодить, а годинна нічого не змінює. Нічне завантаження не забирає ресурси в робочих запитів «про зараз» (залишок на складі, статус замовлення), які від застарілих даних страждають найбільше і тому лишаються в робочій базі, а не переносяться в сховище.

## 5. Схема «зірка»

Зерно таблиці фактів (одним реченням): один рядок - це одна позиція замовлення, тобто один товар в одному замовленні.

| Показник | Чому його осмислено додавати або усереднювати |
|---|---|
| `quantity` (кількість штук) | це кількість проданих одиниць, тому її можна додавати за будь-яким розрізом (за товаром, категорією, днем) і усереднювати (середня кількість у позиції) |
| `line_revenue` (виручка позиції = кількість × ціна продажу) | це гроші, отримані за позицію, тому суму можна брати за будь-яким розрізом, а середнє дає середню виручку позиції |

| Вимір | Ключ | Чому такий ключ | Описові стовпці |
|---|---|---|---|
| `dim_products` | сурогатний (`product_key`, стовпець ідентичності); природний ключ `article` з обмеженням UNIQUE | сурогатний ключ не залежить від робочої таблиці; на UNIQUE-артикулі триматиметься повторне завантаження | `article`, `product_name`, `brand_name`, `category_name` |
| `dim_dates` | природний (сама дата) | дата вже однозначно визначає день, а окремий номер тільки ускладнив би запити | `year_number`, `month_number`, `month_label`, `day_of_week`, `is_weekend` |

Стовпці таблиці подій, які не стали ні показником, ні атрибутом виміру: `order_item_id` у сховище не переноситься (його замінює природний ключ події `(order_id, product_id)`); `sale_price` не переноситься окремо, бо в `line_revenue` він уже врахований; `order_status` лишається у таблиці фактів як є, щоб у звітах можна було відокремити скасовані замовлення.

```mermaid
erDiagram
    dim_products ||--o{ fact_order_items : "має позиції"
    dim_dates ||--o{ fact_order_items : "містить позиції"
    dim_products {
        integer product_key PK
        text article
        text product_name
        text brand_name
        text category_name
    }
    dim_dates {
        date date_key PK
        integer year_number
        integer month_number
        text month_label
        integer day_of_week
        boolean is_weekend
    }
    fact_order_items {
        integer order_id PK
        integer product_id PK
        integer product_key FK
        date date_key FK
        text order_status
        integer quantity
        numeric line_revenue
    }
```

Денормалізація виміру: у рядках `dim_products` повторюються назва бренду й назва категорії: усі товари одного бренду мають однакове `brand_name`, а всі товари однієї категорії - однакове `category_name`. Аномалій оновлення це не загрожує, бо вимір не оновлюють по рядках у ході роботи магазину: його перезавантажують із робочої бази цілком, і узгодженість забезпечує процес завантаження. У робочій базі та сама назва бренду зберігається один раз, а товари посилаються на неї ключем, тому перейменування бренду - це одна зміна; у сховищі натомість запит не потребує з'єднань з двома додатковими таблицями (`brands` і `categories`), і це прискорює читання.

## 6. Міграція зірки

Файли: [migrations/005_create_star_schema.up.sql](migrations/005_create_star_schema.up.sql), [migrations/005_create_star_schema.down.sql](migrations/005_create_star_schema.down.sql)

Результат скрипта перевірки схеми для таблиць сховища:

```text
<"dim_dates"  "стовпець"  "date_key"  "date NOT NULL"
"dim_dates"  "стовпець"  "year_number"  "integer NOT NULL"
"dim_dates"  "стовпець"  "month_number"  "integer NOT NULL"
"dim_dates"  "стовпець"  "month_label"  "text NOT NULL"
"dim_dates"  "стовпець"  "day_of_week"  "integer NOT NULL"
"dim_dates"  "стовпець"  "is_weekend"  "boolean NOT NULL"
"dim_dates"  "PRIMARY KEY"  "dim_dates_pkey"  "PRIMARY KEY (date_key)"
"dim_products"  "стовпець"  "product_key"  "integer NOT NULL GENERATED AS IDENTITY"
"dim_products"  "стовпець"  "article"  "text NOT NULL"
"dim_products"  "стовпець"  "product_name"  "text NOT NULL"
"dim_products"  "стовпець"  "brand_name"  "text NOT NULL"
"dim_products"  "стовпець"  "category_name"  "text NOT NULL"
"dim_products"  "PRIMARY KEY"  "dim_products_pkey"  "PRIMARY KEY (product_key)"
"dim_products"  "UNIQUE"  "dim_products_article_key"  "UNIQUE (article)"
"fact_order_items"  "стовпець"  "order_id"  "integer NOT NULL"
"fact_order_items"  "стовпець"  "product_id"  "integer NOT NULL"
"fact_order_items"  "стовпець"  "product_key"  "integer NOT NULL"
"fact_order_items"  "стовпець"  "date_key"  "date NOT NULL"
"fact_order_items"  "стовпець"  "order_status"  "text NOT NULL"
"fact_order_items"  "стовпець"  "quantity"  "integer NOT NULL"
"fact_order_items"  "стовпець"  "line_revenue"  "numeric NOT NULL"
"fact_order_items"  "PRIMARY KEY"  "fact_order_items_pkey"  "PRIMARY KEY (order_id, product_id)"
"fact_order_items"  "FOREIGN KEY"  "fact_order_items_date_key_fkey"  "FOREIGN KEY (date_key) REFERENCES dim_dates(date_key) ON DELETE RESTRICT"
"fact_order_items"  "FOREIGN KEY"  "fact_order_items_product_key_fkey"  "FOREIGN KEY (product_key) REFERENCES dim_products(product_key) ON DELETE RESTRICT">
```

Цикл up - down - up: після up у результаті скрипта перевірки є три нові таблиці `dim_products`, `dim_dates` і `fact_order_items` з ключами (`product_key` і UNIQUE на `article`; `date_key`; складений ключ `(order_id, product_id)` та два зовнішні ключі); після down цих таблиць немає; після повторного up вони знову на місці з тими самими ключами. Робочі таблиці цикл не зачіпає.

## 7. Завантаження

Файл: [load-star.sql](load-star.sql)

Порядок команд і чому саме такий: спершу вимір товарів, потім вимір дат і лише потім таблиця фактів, бо зовнішні ключі `product_key` і `date_key` факту не пустять рядок, поки у вимірах немає відповідних рядків. Кожна команда має ON CONFLICT на ключі, який робить повторний запуск безпечним: вимір товарів - на природному ключі `article`, вимір дат - на `date_key`, факт - на складеному ключі події `(order_id, product_id)`. Вимір дат охоплює період даних від першого до останнього замовлення.

| Таблиця / показник | До першого запуску | Після першого | Після другого |
|---|---|---|---|
| `dim_products`, рядків | 0 | 10 | 10 |
| `dim_dates`, рядків | 0 | 48 | 48 |
| `fact_order_items`, рядків | 0 | 12 | 12 |
| сума головного показника (`line_revenue`) | 0 | 4600 | 4600 |

Повідомлення СУБД після першого запуску: `INSERT 0 10` (товари), `INSERT 0 48` (дати), `INSERT 0 12` (факт). Після другого запуску: `INSERT 0 10`, `INSERT 0 0`, `INSERT 0 12`. Повідомлення не є доказом: для ON CONFLICT DO UPDATE воно рахує й оновлені рядки, тому у вимірі товарів і в факті воно однакове обидва рази; доказ - однакові кількість рядків і сума показника.

Дослід з оновленням рядка: у робочій таблиці `order_items` кількість позиції замовлення від 2026-10-31 18:10 (товар MTN-002) виправлено з 2 на 3. Після третього запуску кількість рядків факту лишилася 12, а в цьому рядку значення стали новими: `quantity` = 3, `line_revenue` = 660, сума показника по всій таблиці - 4820. Після цього початкове значення повернуто й завантаження виконано знову.

## 8. Брудні дані

Файли: [stage-source.sql](stage-source.sql), [stage-load.sql](stage-load.sql); міграції [migrations/006_create_staging.up.sql](migrations/006_create_staging.up.sql), [migrations/006_create_staging.down.sql](migrations/006_create_staging.down.sql), [migrations/007_add_orders_shipped_check.up.sql](migrations/007_add_orders_shipped_check.up.sql), [migrations/007_add_orders_shipped_check.down.sql](migrations/007_add_orders_shipped_check.down.sql)

Джерело: вивантаження оптового відділу, який вів облік в електронній таблиці, без обмежень схеми.

| Рядок файлу | Проблема | Відбраковано до / після перетворення типів | Обмеження робочої схеми, яке не пустило б рядок |
|---|---|---|---|
| 3 | пропуск обовʼязкового значення (кількість не заповнена) | до | NOT NULL на `order_items.quantity` |
| 4 | повний дублікат рядка 1 | після (DISTINCT) | унікальне обмеження `order_items_order_id_product_id_key` на `(order_id, product_id)` |
| 5 | значення не того формату (дати 31.11.2026 не існує) | до | тип стовпця `orders.ordered_at` (timestamp) |
| 6 | суперечність між стовпцями (відправлення раніше за оформлення) | після | CHECK `orders_shipped_after_ordered_check` (додано міграцією 007) |

Рядків у файлі: 8. Відбраковано: 2 (рядок 3 - кількість не заповнена, рядок 5 - такої дати не існує). Прибрав DISTINCT: 1 (рядок 4). Відсіяла перевірка суперечностей: 1 (рядок 6). Додано до таблиці фактів: 4 (рядки 1, 2, 7, 8).

Як у вимір потрапило значення розрізу нового джерела: рядки 2 посилаються на товар MOL-020, якого не було в робочій базі. Його додано рядком у робочу таблицю `products` (команда на початку `stage-source.sql`), після чого ще раз виконано команду виміру товарів з `load-star.sql`, і в `dim_products` зʼявився одинадцятий рядок.

Повторний запуск `stage-load.sql`: рядків у таблиці фактів до і після: 16 і 16.

## 9. Показники і дашборд

Файл: [dashboard-queries.sql](dashboard-queries.sql)

| Елемент дашборду | Показник і розріз | Результат запиту |
|---|---|---|
| картка | ... | ... |
| стовпчикова діаграма | ... | ... |
| часовий ряд | ... | ... |

![Дашборд](dashboard.png)

Дані вивантажено в CSV на момент: ... Частота завантаження сховища: ...

Чому перелік груп у запиті показника 2 бере на себе вимір, а в запиті 6 розділу 1 його довелося здобувати лівим зʼєднанням: ...

Чому дашборд побудовано на вивантаженні CSV, а не прямим підключенням до бази: ...

## 10. Повний прогін у порожній базі

| Дія в базі dbsa_check | Результат |
|---|---|
| файли `*.up.sql` робіт №1-3 за зростанням номерів і скрипт перевірки схеми | без помилок / помилка |
| файли `*.down.sql` роботи №3 за спаданням номерів і скрипт перевірки схеми | таблиць сховища і проміжного шару немає / інше |
| повторний up і скрипт перевірки схеми | результат збігається з першим / відрізняється |
| `seed-data.sql` роботи №2, `load-star.sql` і скрипт підрахунку рядків | збігається з розділом 7 / відрізняється |
| другий запуск `load-star.sql` і скрипт підрахунку рядків | той самий результат / відрізняється |
| запити `analytic-queries.sql`, `window-queries.sql`, `dashboard-queries.sql` | результати збігаються зі звітом / відрізняються |

Виправлені розбіжності, якщо вони були: ...
