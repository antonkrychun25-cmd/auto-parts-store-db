SELECT 
    tc.table_name AS "Таблиця", 
    tc.constraint_name AS "Назва обмеження", 
    tc.constraint_type AS "Тип обмеження"
FROM 
    information_schema.table_constraints AS tc
WHERE 
    tc.table_schema = 'public'
ORDER BY 
    tc.table_name, 
    tc.constraint_type;

SELECT 
    c.client_id AS "ID",
    c.last_name || ' ' || c.first_name AS "ПІБ Клієнта",
    c.phone AS "Телефон",
    COALESCE(c.email, 'Не вказано') AS "Пошта",
    COALESCE(car.brand || ' ' || car.model, 'Немає авто') AS "Автомобіль",
    COALESCE(car.vin_code, '—') AS "VIN-код"
FROM 
    clients c
LEFT JOIN 
    cars car ON c.client_id = car.client_id;

SELECT 
    o.order_id AS "№ Замовлення",
    TO_CHAR(o.order_date, 'DD.MM.YYYY HH24:MI') AS "Дата та час",
    c.last_name || ' ' || c.first_name AS "Покупець",
    e.last_name || ' ' || e.first_name AS "Продавець",
    o.status AS "Статус",
    o.total_amount || ' грн' AS "Сума"
FROM 
    orders o
JOIN 
    clients c ON o.client_id = c.client_id
JOIN 
    employees e ON o.employee_id = e.employee_id;

SELECT 
    w.warehouse_name AS "Склад",
    p.part_name AS "Деталь",
    p.article_number AS "Артикул",
    p.price || ' грн' AS "Ціна за 1 шт",
    ws.quantity AS "Кількість (шт)",
    (p.price * ws.quantity) || ' грн' AS "Загальна вартість товару"
FROM 
    parts p
JOIN 
    warehouse_stock ws ON p.part_id = ws.part_id
JOIN 
    warehouses w ON ws.warehouse_id = w.warehouse_id;

SELECT 
    c.client_id AS "ID Клієнта",
    c.last_name || ' ' || c.first_name AS "ПІБ Клієнта",
    COUNT(o.order_id) AS "Кількість замовлень",
    SUM(o.total_amount) || ' грн' AS "Всього витрачено"
FROM 
    clients c
LEFT JOIN 
    orders o ON c.client_id = o.client_id
GROUP BY 
    c.client_id, 
    c.last_name, 
    c.first_name;

SELECT 
    e.employee_id AS "ID Працівника",
    e.last_name || ' ' || e.first_name AS "Співробітник",
    e.position AS "Посада",
    COUNT(o.order_id) AS "Оброблено замовлень"
FROM 
    employees e
LEFT JOIN 
    orders o ON e.employee_id = o.employee_id
GROUP BY 
    e.employee_id, 
    e.last_name, 
    e.first_name, 
    e.position;

SELECT
    p.part_id AS "ID",
    p.part_name AS "Назва",
    p.article_number AS "Артикул",
    c.category_name AS "Категорія",
    m.manufacturer_name AS "Виробник",
    p.price AS "Ціна"
FROM parts p
LEFT JOIN categories c ON p.category_id = c.category_id
LEFT JOIN manufacturers m ON p.manufacturer_id = m.manufacturer_id
LIMIT 20;

SELECT
    o.order_id AS "№ Замовлення",
    c.last_name || ' ' || c.first_name AS "Клієнт",
    p.amount AS "Сума оплати",
    p.payment_method AS "Спосіб оплати",
    p.status AS "Статус оплати"
FROM orders o
JOIN clients c ON o.client_id = c.client_id
JOIN payments p ON o.order_id = p.order_id
LIMIT 20;

SELECT
    s.supplier_name AS "Постачальник",
    w.warehouse_name AS "Склад",
    COUNT(sh.shipment_id) AS "Кількість поставок"
FROM shipments sh
JOIN suppliers s ON sh.supplier_id = s.supplier_id
JOIN warehouses w ON sh.warehouse_id = w.warehouse_id
GROUP BY s.supplier_name, w.warehouse_name;

SELECT
    car.car_id AS "ID Авто",
    c.last_name || ' ' || c.first_name AS "Власник",
    c.phone AS "Телефон",
    car.brand AS "Марка",
    car.model AS "Модель",
    car.year_issued AS "Рік випуску",
    car.vin_code AS "VIN-код",
    car.engine_type AS "Двигун"
FROM cars car
JOIN clients c ON car.client_id = c.client_id
WHERE car.year_issued >= 2015
ORDER BY car.year_issued DESC
LIMIT 25;

SELECT
    o.order_id AS "№ Замовлення",
    TO_CHAR(o.order_date, 'DD.MM.YYYY') AS "Дата",
    c.last_name || ' ' || c.first_name AS "Клієнт",
    p.part_name AS "Запчастина",
    p.article_number AS "Артикул",
    oi.quantity AS "Кількість",
    oi.price AS "Ціна за шт",
    (oi.quantity * oi.price) AS "Сума позиції"
FROM orders o
JOIN clients c ON o.client_id = c.client_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN parts p ON oi.part_id = p.part_id
ORDER BY o.order_id DESC
LIMIT 30;

SELECT
    cat.category_name AS "Категорія",
    COUNT(p.part_id) AS "Кількість найменувань",
    MIN(p.price) AS "Мінімальна ціна",
    MAX(p.price) AS "Максимальна ціна",
    ROUND(AVG(p.price), 2) AS "Середня ціна"
FROM categories cat
LEFT JOIN parts p ON cat.category_id = p.category_id
GROUP BY cat.category_name
ORDER BY "Кількість найменувань" DESC;

SELECT
    m.manufacturer_name AS "Виробник",
    m.country AS "Країна",
    COUNT(p.part_id) AS "Кількість запчастин",
    ROUND(AVG(p.price), 2) AS "Середня ціна"
FROM manufacturers m
LEFT JOIN parts p ON m.manufacturer_id = p.manufacturer_id
GROUP BY m.manufacturer_name, m.country
ORDER BY "Кількість запчастин" DESC;

SELECT
    p.article_number AS "Артикул",
    p.part_name AS "Назва запчастини",
    SUM(oi.quantity) AS "Продано шт",
    SUM(oi.quantity * oi.price) AS "Загальна виручка"
FROM order_items oi
JOIN parts p ON oi.part_id = p.part_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status = 'Виконано'
GROUP BY p.article_number, p.part_name
ORDER BY "Продано шт" DESC
LIMIT 15;

SELECT
    w.warehouse_name AS "Склад",
    p.part_name AS "Запчастина",
    p.article_number AS "Артикул",
    ws.quantity AS "Залишок на складі"
FROM warehouse_stock ws
JOIN warehouses w ON ws.warehouse_id = w.warehouse_id
JOIN parts p ON ws.part_id = p.part_id
WHERE ws.quantity < 10
ORDER BY ws.quantity ASC
LIMIT 25;

SELECT
    sh.shipment_id AS "№ Поставки",
    TO_CHAR(sh.shipment_date, 'DD.MM.YYYY') AS "Дата поставки",
    s.supplier_name AS "Постачальник",
    w.warehouse_name AS "Склад призначення",
    sh.status AS "Статус",
    COUNT(si.shipment_item_id) AS "Позицій у поставці",
    COALESCE(SUM(si.quantity * si.purchase_price), 0) AS "Закупівельна вартість"
FROM shipments sh
JOIN suppliers s ON sh.supplier_id = s.supplier_id
JOIN warehouses w ON sh.warehouse_id = w.warehouse_id
LEFT JOIN shipment_items si ON sh.shipment_id = si.shipment_id
GROUP BY sh.shipment_id, sh.shipment_date, s.supplier_name, w.warehouse_name, sh.status
ORDER BY sh.shipment_id DESC
LIMIT 25;

SELECT
    payment_method AS "Спосіб оплати",
    status AS "Статус платежу",
    COUNT(payment_id) AS "Кількість оплат",
    SUM(amount) AS "Загальна сума"
FROM payments
GROUP BY payment_method, status
ORDER BY payment_method, status;

SELECT
    status AS "Статус замовлення",
    COUNT(order_id) AS "Кількість замовлень",
    SUM(total_amount) AS "Загальна сума",
    ROUND(AVG(total_amount), 2) AS "Середній чек"
FROM orders
GROUP BY status
ORDER BY "Кількість замовлень" DESC;

SELECT
    c.client_id AS "ID",
    c.last_name || ' ' || c.first_name AS "Клієнт",
    c.phone AS "Телефон",
    COUNT(DISTINCT car.car_id) AS "Кількість авто",
    COUNT(DISTINCT o.order_id) AS "Кількість замовлень",
    COALESCE(SUM(o.total_amount), 0) AS "Сума замовлень"
FROM clients c
LEFT JOIN cars car ON c.client_id = car.client_id
LEFT JOIN orders o ON c.client_id = o.client_id
GROUP BY c.client_id, c.last_name, c.first_name, c.phone
HAVING COUNT(DISTINCT o.order_id) >= 2
ORDER BY "Сума замовлень" DESC
LIMIT 25;
