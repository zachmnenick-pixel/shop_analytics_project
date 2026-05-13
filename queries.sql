

-- Запрос 1: Вывести все товары
SELECT *
FROM products;

-- Запрос 2: Вывести названия всех категорий
SELECT name AS category_name
FROM categories;

-- Запрос 3: Найти самый дорогой товар
SELECT *
FROM products
ORDER BY price DESC
LIMIT 1;

-- Запрос 4: Найти самый дешевый товар
SELECT *
FROM products
ORDER BY price ASC
LIMIT 1;

-- Запрос 5: Вывести товары стоимостью дороже 50 000
SELECT *
FROM products
WHERE price > 50000;

-- Запрос 6: Вывести первые 10 продаж (по дате)
SELECT *
FROM sales
ORDER BY sale_date ASC
LIMIT 10;

-- Запрос 7: Вывести продажи, где количество купленного товара больше 3
SELECT *
FROM sales
WHERE quantity > 3;

-- Запрос 8: Найти все чеки (total_amount) на сумму свыше 100 000
SELECT *
FROM sales
WHERE total_amount > 100000;

-- Запрос 9: Вывести товары, в названии которых есть слово "Книга"
SELECT *
FROM products
WHERE name ILIKE '%Книга%';

-- Запрос 10: Вывести продажи за конкретную дату (например, 2023-05-15)
SELECT *
FROM sales
WHERE sale_date::date = '2023-05-15';




-- Запрос 11: Посчитать общее количество категорий
SELECT COUNT(*) AS total_categories
FROM categories;

-- Запрос 12: Посчитать общее количество товаров в базе
SELECT COUNT(*) AS total_products
FROM products;

-- Запрос 13: Найти среднюю цену всех товаров
SELECT ROUND(AVG(price), 2) AS avg_price
FROM products;

-- Запрос 14: Посчитать общую сумму выручки (total_amount) за всё время
SELECT SUM(total_amount) AS total_revenue
FROM sales;

-- Запрос 15: Найти максимальную сумму одного чека
SELECT MAX(total_amount) AS max_check
FROM sales;

-- Запрос 16: Найти минимальную сумму одного чека
SELECT MIN(total_amount) AS min_check
FROM sales;

-- Запрос 17: Посчитать общее количество проданных штук (quantity) за всё время
SELECT SUM(quantity) AS total_units_sold
FROM sales;



-- Запрос 18: Вывести ID товара и количество его продаж (в штуках)
SELECT
    product_id,
    SUM(quantity) AS total_units_sold
FROM sales
GROUP BY product_id
ORDER BY total_units_sold DESC;

-- Запрос 19: Вывести ID товара и общую сумму выручки по нему
SELECT
    product_id,
    SUM(total_amount) AS total_revenue
FROM sales
GROUP BY product_id
ORDER BY total_revenue DESC;

-- Запрос 20: Вывести ID товаров, общая выручка которых превысила 1 000 000
SELECT
    product_id,
    SUM(total_amount) AS total_revenue
FROM sales
GROUP BY product_id
HAVING SUM(total_amount) > 1000000
ORDER BY total_revenue DESC;

-- Запрос 21: Посчитать количество продаж по дням
SELECT
    sale_date::date AS sale_day,
    COUNT(*)        AS num_sales,
    SUM(quantity)   AS units_sold,
    SUM(total_amount) AS daily_revenue
FROM sales
GROUP BY sale_day
ORDER BY sale_day;

-- Запрос 22: Найти день с максимальной выручкой
SELECT
    sale_date::date   AS sale_day,
    SUM(total_amount) AS daily_revenue
FROM sales
GROUP BY sale_day
ORDER BY daily_revenue DESC
LIMIT 1;




-- Запрос 23: Вывести название товара и название его категории
SELECT
    p.name          AS product_name,
    c.name          AS category_name
FROM products p
JOIN categories c ON p.category_id = c.category_id;

-- Запрос 24: Вывести список продаж с названием товара (не ID)
SELECT
    s.sale_id,
    s.sale_date,
    p.name          AS product_name,
    s.quantity,
    s.total_amount
FROM sales s
JOIN products p ON s.product_id = p.product_id
ORDER BY s.sale_date;

-- Запрос 25: Вывести названия категорий и общую выручку по каждой из них
SELECT
    c.name            AS category_name,
    SUM(s.total_amount) AS total_revenue
FROM sales s
JOIN products  p ON s.product_id  = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY total_revenue DESC;

-- Запрос 26: Вывести название категории с самым дорогим средним чеком
SELECT
    c.name             AS category_name,
    ROUND(AVG(s.total_amount), 2) AS avg_check
FROM sales s
JOIN products  p ON s.product_id  = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY avg_check DESC
LIMIT 1;

-- Запрос 27: Вывести информацию о продажах (Дата, Название товара, Категория, Сумма)
SELECT
    s.sale_date::date  AS sale_date,
    p.name             AS product_name,
    c.name             AS category_name,
    s.total_amount
FROM sales s
JOIN products  p ON s.product_id  = p.product_id
JOIN categories c ON p.category_id = c.category_id
ORDER BY s.sale_date;

-- Запрос 28: Найти названия товаров, которые ни разу не продавались (LEFT JOIN)
SELECT
    p.product_id,
    p.name AS product_name
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.sale_id IS NULL;




-- Запрос 29: Вывести товары, цена которых выше средней цены всех товаров
SELECT *
FROM products
WHERE price > (
    SELECT AVG(price)
    FROM products
)
ORDER BY price DESC;

-- Запрос 30: Топ-3 самых продаваемых товара по выручке (с названием и категорией)
SELECT
    p.name              AS product_name,
    c.name              AS category_name,
    SUM(s.total_amount) AS total_revenue
FROM sales s
JOIN products  p ON s.product_id  = p.product_id
JOIN categories c ON p.category_id = c.category_id
GROUP BY p.product_id, p.name, c.category_id, c.name
ORDER BY total_revenue DESC
LIMIT 3;
