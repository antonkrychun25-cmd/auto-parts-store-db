INSERT INTO categories (category_name, description) VALUES
('Фільтри', 'Масляні та повітряні фільтри'),
('Гальмівна система', 'Гальмівні диски та колодки'),
('Двигун', 'Свічки запалювання');

INSERT INTO manufacturers (manufacturer_name, country, contact_info) VALUES
('Bosch', 'Німеччина', 'support@bosch.com'),
('Brembo', 'Італія', 'info@brembo.com'),
('MANN-FILTER', 'Німеччина', 'contact@mann-filter.com');

INSERT INTO parts (part_name, article_number, price, description, category_id, manufacturer_id) VALUES
('Фільтр масляний', 'HU711/51X', 450.00, 'Масляний фільтр', 1, 3),
('Колодки гальмівні', 'P85075', 1850.00, 'Комплект колодок', 2, 2),
('Свічка запалювання', '0242236577', 320.00, 'Свічка запалювання', 3, 1);

INSERT INTO warehouses (warehouse_name, address) VALUES
('Центральний склад', 'м. Київ, вул. Промислова, 10'),
('Західний склад', 'м. Львів, вул. Городоцька, 25');

INSERT INTO suppliers (supplier_name, phone, email, address) VALUES
('АвтоДистриб’юшн XXI', '+380441112233', 'sales@ad21.ua', 'м. Київ, вул. Лугова, 9'),
('Еліт-Україна', '+380444445566', 'order@elit.ua', 'м. Київ, вул. Пирогівський шлях, 34');

INSERT INTO employees (last_name, first_name, middle_name, phone, position) VALUES
('Коваленко', 'Олексій', 'Миколайович', '+380501234567', 'Менеджер'),
('Сидоренко', 'Марія', 'Вікторівна', '+380679876543', 'Продавець');

INSERT INTO clients (last_name, first_name, middle_name, phone, email, address) VALUES
('Шевченко', 'Тарас', 'Григорович', '+380931111111', 'taras@email.com', 'м. Київ, вул. Хрещатик, 15'),
('Мельник', 'Андрій', 'Сергійович', '+380502222222', 'andriy@email.com', 'м. Київ, вул. Лесі Українки, 8');

INSERT INTO cars (client_id, brand, model, year_issued, vin_code, engine_type) VALUES
(1, 'Volkswagen', 'Passat B8', 2018, 'WVWZZZ3CZJE123456', '2.0 TDI'),
(2, 'BMW', '530i', 2020, 'WBAJA51000G987654', '2.0 Petrol');

INSERT INTO orders (client_id, employee_id, status, total_amount) VALUES
(1, 1, 'Виконано', 2300.00),
(2, 2, 'В обробці', 320.00);

INSERT INTO order_items (order_id, part_id, quantity, price) VALUES
(1, 1, 1, 450.00),
(1, 2, 1, 1850.00),
(2, 3, 1, 320.00);

INSERT INTO payments (order_id, amount, payment_method, status) VALUES
(1, 2300.00, 'Картка', 'Оплачено');

INSERT INTO shipments (supplier_id, warehouse_id, status) VALUES
(1, 1, 'Прийнято'),
(2, 2, 'В дорозі');

INSERT INTO shipment_items (shipment_id, part_id, quantity, purchase_price) VALUES
(1, 1, 50, 300.00),
(1, 2, 20, 1300.00),
(2, 3, 100, 200.00);

INSERT INTO warehouse_stock (warehouse_id, part_id, quantity) VALUES
(1, 1, 49),
(1, 2, 19),
(2, 3, 100);

INSERT INTO clients (last_name, first_name, middle_name, phone, email, address)
SELECT
    (ARRAY['Бондар', 'Ткачук', 'Ковальчук', 'Олійник', 'Шевчук', 'Поліщук', 'Бойко', 'Савченко', 'Руденко', 'Мороз'])[1 + (g % 10)],
    (ARRAY['Олександр', 'Максим', 'Артем', 'Дмитро', 'Богдан', 'Назар', 'Іван', 'Сергій', 'Юрій', 'Роман'])[1 + ((g * 3) % 10)],
    (ARRAY['Олександрович', 'Іванович', 'Васильович', 'Миколайович', 'Петрович'])[1 + ((g * 7) % 5)],
    '+380' || LPAD((700000000 + g)::TEXT, 9, '0'),
    'client' || g || '@gmail.com',
    'м. Івано-Франківськ, вул. Галицька, ' || (g % 200 + 1)
FROM generate_series(1, 5000) AS g
ON CONFLICT DO NOTHING;

INSERT INTO cars (client_id, brand, model, year_issued, vin_code, engine_type)
SELECT
    (SELECT client_id FROM clients ORDER BY client_id LIMIT 1 OFFSET (g % 5000)),
    (ARRAY['Volkswagen', 'BMW', 'Audi', 'Skoda', 'Toyota', 'Renault'])[1 + (g % 6)],
    (ARRAY['Passat B7', '320d F30', 'A4 B8', 'Octavia A7', 'Camry XV50', 'Megane 3'])[1 + (g % 6)],
    2005 + (g % 20),
    'WVWZZZ' || LPAD(g::TEXT, 11, '0'),
    (ARRAY['2.0 TDI', '1.6 MPI', '2.0 Petrol', '1.5 dCi'])[1 + (g % 4)]
FROM generate_series(1, 5000) AS g
ON CONFLICT DO NOTHING;

INSERT INTO parts (part_name, article_number, price, description, category_id, manufacturer_id)
SELECT
    (ARRAY[
        'Фільтр масляний', 'Фільтр повітряний', 'Фільтр салону вугільний', 'Фільтр паливний',
        'Колодки гальмівні передні', 'Колодки гальмівні задні', 'Диск гальмівний вентильований',
        'Амортизатор передній газовий', 'Амортизатор задній', 'Важіль підвіски нижній',
        'Кульова опора', 'Сайлентблок переднього важеля', 'Стійка стабілізатора',
        'Ремінь ГРМ комплект з роликами', 'Помпа водяна', 'Термостат системи охолодження',
        'Радіатор основний', 'Комплект зчеплення', 'ШРУС зовнішній комплект',
        'Підшипник маточини передній', 'Свічка запалювання іридієва', 'Котушка запалювання',
        'Датчик положення колінвала', 'Датчик ABS передній', 'Олива моторна синтетична 5W-30 4л'
    ])[1 + FLOOR(RANDOM() * 25)::INT] || ' (' || (ARRAY['Bosch', 'Mann', 'Sachs', 'KYB', 'TRW', 'Lemforder', 'Contitech', 'Denso', 'Valeo', 'Castrol'])[1 + FLOOR(RANDOM() * 10)::INT] || ')',
    'PART-' || LPAD(g::TEXT, 6, '0'),
    ROUND((120 + RANDOM() * 4800)::NUMERIC, 2),
    'Оригінальна або аналогова автозапчастина високої якості, серія ' || (100 + FLOOR(RANDOM() * 900)::INT) || ', гарантія 12 міс.',
    (SELECT category_id FROM categories ORDER BY category_id LIMIT 1 OFFSET (g % 3)),
    (SELECT manufacturer_id FROM manufacturers ORDER BY manufacturer_id LIMIT 1 OFFSET (g % 3))
FROM generate_series(1, 5000) AS g
ON CONFLICT DO NOTHING;

UPDATE parts
SET
    part_name = (ARRAY[
        'Фільтр масляний', 'Фільтр повітряний', 'Фільтр салону вугільний', 'Фільтр паливний',
        'Колодки гальмівні передні', 'Колодки гальмівні задні', 'Диск гальмівний вентильований',
        'Амортизатор передній газовий', 'Амортизатор задній', 'Важіль підвіски нижній',
        'Кульова опора', 'Сайлентблок переднього важеля', 'Стійка стабілізатора',
        'Ремінь ГРМ комплект з роликами', 'Помпа водяна', 'Термостат системи охолодження',
        'Радіатор основний', 'Комплект зчеплення', 'ШРУС зовнішній комплект',
        'Підшипник маточини передній', 'Свічка запалювання іридієва', 'Котушка запалювання',
        'Датчик положення колінвала', 'Датчик ABS передній', 'Олива моторна синтетична 5W-30 4л'
    ])[1 + FLOOR(RANDOM() * 25)::INT] || ' (' || (ARRAY['Bosch', 'Mann', 'Sachs', 'KYB', 'TRW', 'Lemforder', 'Contitech', 'Denso', 'Valeo', 'Castrol'])[1 + FLOOR(RANDOM() * 10)::INT] || ')',
    price = ROUND((120 + RANDOM() * 4800)::NUMERIC, 2),
    description = 'Оригінальна або аналогова автозапчастина високої якості, серія ' || (100 + FLOOR(RANDOM() * 900)::INT) || ', гарантія 12 міс.'
WHERE article_number LIKE 'PART-%';

UPDATE cars
SET
    model = CASE brand
        WHEN 'Volkswagen' THEN (ARRAY['Passat B7', 'Golf 7', 'Tiguan', 'Jetta', 'Transporter T5'])[1 + FLOOR(RANDOM() * 5)::INT]
        WHEN 'BMW'        THEN (ARRAY['320d F30', '520d G30', 'X5 E70', '318i E90', 'X3 F25'])[1 + FLOOR(RANDOM() * 5)::INT]
        WHEN 'Audi'       THEN (ARRAY['A4 B8', 'A6 C7', 'Q5', 'A3 8V', 'Q7'])[1 + FLOOR(RANDOM() * 5)::INT]
        WHEN 'Skoda'      THEN (ARRAY['Octavia A7', 'Superb B8', 'Fabia', 'Kodiaq', 'Rapid'])[1 + FLOOR(RANDOM() * 5)::INT]
        WHEN 'Toyota'     THEN (ARRAY['Camry XV50', 'Corolla', 'RAV4', 'Land Cruiser Prado', 'Avensis'])[1 + FLOOR(RANDOM() * 5)::INT]
        ELSE                   (ARRAY['Megane 3', 'Scenic', 'Logan', 'Duster', 'Kangoo'])[1 + FLOOR(RANDOM() * 5)::INT]
    END
WHERE model LIKE 'Model %';

INSERT INTO orders (client_id, employee_id, order_date, status, total_amount)
SELECT
    (SELECT client_id FROM clients ORDER BY client_id LIMIT 1 OFFSET (g % 5000)),
    (SELECT employee_id FROM employees ORDER BY employee_id LIMIT 1 OFFSET (g % 2)),
    CURRENT_TIMESTAMP - ((g % 365) || ' days')::INTERVAL,
    (ARRAY['Нове', 'В обробці', 'Виконано', 'Скасовано'])[1 + (g % 4)],
    ROUND((300 + RANDOM() * 8000)::NUMERIC, 2)
FROM generate_series(1, 5000) AS g;

INSERT INTO order_items (order_id, part_id, quantity, price)
SELECT
    (SELECT order_id FROM orders ORDER BY order_id DESC LIMIT 1 OFFSET (g % 5000)),
    (SELECT part_id FROM parts ORDER BY part_id DESC LIMIT 1 OFFSET (g % 5000)),
    1 + (g % 4),
    ROUND((150 + RANDOM() * 3000)::NUMERIC, 2)
FROM generate_series(1, 5000) AS g;

INSERT INTO payments (order_id, amount, payment_method, status)
SELECT
    o.order_id,
    o.total_amount,
    (ARRAY['Картка', 'Готівка'])[1 + (o.order_id % 2)],
    CASE WHEN o.status = 'Виконано' THEN 'Оплачено' ELSE 'Очікує' END
FROM orders o
WHERE o.total_amount > 0
ORDER BY o.order_id DESC
LIMIT 5000;

INSERT INTO shipments (supplier_id, warehouse_id, status)
SELECT
    (SELECT supplier_id FROM suppliers ORDER BY supplier_id LIMIT 1 OFFSET (g % 2)),
    (SELECT warehouse_id FROM warehouses ORDER BY warehouse_id LIMIT 1 OFFSET (g % 2)),
    (ARRAY['Заплановано', 'В дорозі', 'Прийнято'])[1 + (g % 3)]
FROM generate_series(1, 5000) AS g;

INSERT INTO shipment_items (shipment_id, part_id, quantity, purchase_price)
SELECT
    (SELECT shipment_id FROM shipments ORDER BY shipment_id DESC LIMIT 1 OFFSET (g % 5000)),
    (SELECT part_id FROM parts ORDER BY part_id DESC LIMIT 1 OFFSET (g % 5000)),
    10 + (g % 50),
    ROUND((100 + RANDOM() * 2000)::NUMERIC, 2)
FROM generate_series(1, 5000) AS g;

INSERT INTO warehouse_stock (warehouse_id, part_id, quantity)
SELECT
    w.warehouse_id,
    p.part_id,
    5 + FLOOR(RANDOM() * 100)::INT
FROM parts p
CROSS JOIN warehouses w
ON CONFLICT (warehouse_id, part_id) DO NOTHING;
