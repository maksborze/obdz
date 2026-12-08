-- lost-update.sql
-- Втрачене оновлення. Стовпець: products.price, товар MOL-010, початкове значення 180.
-- Менеджер А знижує ціну на 10 %, менеджер Б підвищує на 30 грн. Має вийти 180 * 0.9 + 30 = 192.
-- Два вікна Query Tool до бази dbsa: сеанс А і сеанс Б.
-- Команди виконують по одній, строго в порядку кроків, перемикаючись між вікнами.


-- ==================== Повернення початкового значення (перед кожним дослідом) ====================
UPDATE products SET price = 180 WHERE article = 'MOL-010';


-- ==================== Дослід 1. READ COMMITTED ====================
-- Ціна MOL-010 перед дослідом - 180. Має бути 192.

-- Крок 1. Сеанс А
BEGIN;
SELECT price FROM products WHERE article = 'MOL-010';      -- 180

-- Крок 2. Сеанс Б
BEGIN;
SELECT price FROM products WHERE article = 'MOL-010';      -- 180

-- Крок 3. Сеанс А: 180 - 10 % = 162
UPDATE products SET price = 162 WHERE article = 'MOL-010';

-- Крок 4. Сеанс Б: 180 + 30 = 210; команда чекає
UPDATE products SET price = 210 WHERE article = 'MOL-010';

-- Крок 5. Сеанс А
COMMIT;                                                    -- у вікні сеансу Б зʼявляється UPDATE 1

-- Крок 6. Сеанс Б
COMMIT;
SELECT price FROM products WHERE article = 'MOL-010';      -- 210 замість 192


-- ==================== Повернення початкового значення ====================
UPDATE products SET price = 180 WHERE article = 'MOL-010';


-- ==================== Дослід 2. REPEATABLE READ ====================

-- Крок 1. Сеанс А
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT price FROM products WHERE article = 'MOL-010';      -- 180

-- Крок 2. Сеанс Б
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT price FROM products WHERE article = 'MOL-010';      -- 180

-- Крок 3. Сеанс А
UPDATE products SET price = 162 WHERE article = 'MOL-010';

-- Крок 4. Сеанс Б: команда чекає
UPDATE products SET price = 210 WHERE article = 'MOL-010';

-- Крок 5. Сеанс А
COMMIT;                                                    -- у сеансі Б: ERROR: could not serialize access due to concurrent update

-- Крок 6. Сеанс Б
ROLLBACK;

-- Крок 7. Сеанс Б: повтор транзакції з початку
BEGIN ISOLATION LEVEL REPEATABLE READ;
SELECT price FROM products WHERE article = 'MOL-010';      -- 162
UPDATE products SET price = 192 WHERE article = 'MOL-010'; -- 162 + 30 = 192
COMMIT;
SELECT price FROM products WHERE article = 'MOL-010';      -- 192


-- ==================== Повернення початкового значення ====================
UPDATE products SET price = 180 WHERE article = 'MOL-010';


-- ==================== Дослід 3. Зміна відносно поточного значення (READ COMMITTED) ====================

-- Крок 1. Сеанс А
BEGIN;

-- Крок 2. Сеанс Б
BEGIN;

-- Крок 3. Сеанс А
UPDATE products SET price = price * 0.9 WHERE article = 'MOL-010';

-- Крок 4. Сеанс Б: команда чекає
UPDATE products SET price = price + 30 WHERE article = 'MOL-010';

-- Крок 5. Сеанс А
COMMIT;                                                    -- у вікні сеансу Б зʼявляється UPDATE 1

-- Крок 6. Сеанс Б
COMMIT;
SELECT price FROM products WHERE article = 'MOL-010';      -- 192.0 без помилки
