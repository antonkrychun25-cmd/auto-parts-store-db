ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS cars_client_id_fkey,
    DROP CONSTRAINT IF EXISTS FK_cars_client_id_clients_client_id;
ALTER TABLE cars
    ADD CONSTRAINT FK_cars_client_id_clients_client_id
    FOREIGN KEY (client_id)
    REFERENCES clients (client_id);

ALTER TABLE orders
    DROP CONSTRAINT IF EXISTS orders_client_id_fkey,
    DROP CONSTRAINT IF EXISTS FK_orders_client_id_clients_client_id;
ALTER TABLE orders
    ADD CONSTRAINT FK_orders_client_id_clients_client_id
    FOREIGN KEY (client_id)
    REFERENCES clients (client_id);

ALTER TABLE orders
    DROP CONSTRAINT IF EXISTS orders_employee_id_fkey,
    DROP CONSTRAINT IF EXISTS FK_orders_employee_id_employees_employee_id;
ALTER TABLE orders
    ADD CONSTRAINT FK_orders_employee_id_employees_employee_id
    FOREIGN KEY (employee_id)
    REFERENCES employees (employee_id);

ALTER TABLE order_items
    DROP CONSTRAINT IF EXISTS order_items_order_id_fkey,
    DROP CONSTRAINT IF EXISTS FK_order_items_order_id_orders_order_id;
ALTER TABLE order_items
    ADD CONSTRAINT FK_order_items_order_id_orders_order_id
    FOREIGN KEY (order_id)
    REFERENCES orders (order_id);

ALTER TABLE order_items
    DROP CONSTRAINT IF EXISTS order_items_part_id_fkey,
    DROP CONSTRAINT IF EXISTS FK_order_items_part_id_parts_part_id;
ALTER TABLE order_items
    ADD CONSTRAINT FK_order_items_part_id_parts_part_id
    FOREIGN KEY (part_id)
    REFERENCES parts (part_id);

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS CK_clients_last_name_format;
ALTER TABLE clients
    ADD CONSTRAINT CK_clients_last_name_format
    CHECK (last_name ~ '^[А-ЯІЇЄҐA-Z][а-яіїєґa-z''-]{1,49}$') NOT VALID;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS CK_clients_first_name_format;
ALTER TABLE clients
    ADD CONSTRAINT CK_clients_first_name_format
    CHECK (first_name ~ '^[А-ЯІЇЄҐA-Z][а-яіїєґa-z''-]{1,49}$') NOT VALID;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS CK_clients_middle_name_format;
ALTER TABLE clients
    ADD CONSTRAINT CK_clients_middle_name_format
    CHECK (middle_name IS NULL OR middle_name ~ '^[А-ЯІЇЄҐA-Z][а-яіїєґa-z''-]{1,49}$') NOT VALID;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS CK_clients_phone_strict_format;
ALTER TABLE clients
    ADD CONSTRAINT CK_clients_phone_strict_format
    CHECK (phone ~ '^(\+380|0)[0-9]{9}$') NOT VALID;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS CK_clients_email_regex;
ALTER TABLE clients
    ADD CONSTRAINT CK_clients_email_regex
    CHECK (email IS NULL OR email ~* '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$') NOT VALID;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS CK_clients_address_length;
ALTER TABLE clients
    ADD CONSTRAINT CK_clients_address_length
    CHECK (address IS NULL OR LENGTH(TRIM(address)) >= 5) NOT VALID;

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS UQ_clients_email;
ALTER TABLE clients
    ADD CONSTRAINT UQ_clients_email
    UNIQUE (email);

ALTER TABLE clients
    DROP CONSTRAINT IF EXISTS UQ_clients_phone;
ALTER TABLE clients
    ADD CONSTRAINT UQ_clients_phone
    UNIQUE (phone);

ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS CK_cars_vin_length;
ALTER TABLE cars
    ADD CONSTRAINT CK_cars_vin_length
    CHECK (vin_code IS NULL OR LENGTH(vin_code) = 17) NOT VALID;

ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS CK_cars_brand_length;
ALTER TABLE cars
    ADD CONSTRAINT CK_cars_brand_length
    CHECK (LENGTH(TRIM(brand)) >= 2) NOT VALID;

ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS CK_cars_model_length;
ALTER TABLE cars
    ADD CONSTRAINT CK_cars_model_length
    CHECK (LENGTH(TRIM(model)) >= 1) NOT VALID;

ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS CK_cars_engine_type_length;
ALTER TABLE cars
    ADD CONSTRAINT CK_cars_engine_type_length
    CHECK (engine_type IS NULL OR LENGTH(TRIM(engine_type)) >= 2) NOT VALID;

ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS CK_cars_year_issued_range;
ALTER TABLE cars
    ADD CONSTRAINT CK_cars_year_issued_range
    CHECK (year_issued >= 1950 AND year_issued <= EXTRACT(YEAR FROM CURRENT_DATE)) NOT VALID;

ALTER TABLE cars
    DROP CONSTRAINT IF EXISTS UQ_cars_client_brand_model_year;
ALTER TABLE cars
    ADD CONSTRAINT UQ_cars_client_brand_model_year
    UNIQUE (client_id, brand, model, year_issued);

ALTER TABLE categories
    DROP CONSTRAINT IF EXISTS CK_categories_name_length;
ALTER TABLE categories
    ADD CONSTRAINT CK_categories_name_length
    CHECK (LENGTH(TRIM(category_name)) >= 2) NOT VALID;

ALTER TABLE categories
    DROP CONSTRAINT IF EXISTS UQ_categories_name;
ALTER TABLE categories
    ADD CONSTRAINT UQ_categories_name
    UNIQUE (category_name);

ALTER TABLE manufacturers
    DROP CONSTRAINT IF EXISTS CK_manufacturers_name_length;
ALTER TABLE manufacturers
    ADD CONSTRAINT CK_manufacturers_name_length
    CHECK (LENGTH(TRIM(manufacturer_name)) >= 2) NOT VALID;

ALTER TABLE manufacturers
    DROP CONSTRAINT IF EXISTS CK_manufacturers_country_length;
ALTER TABLE manufacturers
    ADD CONSTRAINT CK_manufacturers_country_length
    CHECK (country IS NULL OR LENGTH(TRIM(country)) >= 2) NOT VALID;

ALTER TABLE manufacturers
    DROP CONSTRAINT IF EXISTS UQ_manufacturers_name;
ALTER TABLE manufacturers
    ADD CONSTRAINT UQ_manufacturers_name
    UNIQUE (manufacturer_name);

ALTER TABLE parts
    DROP CONSTRAINT IF EXISTS CK_parts_name_length;
ALTER TABLE parts
    ADD CONSTRAINT CK_parts_name_length
    CHECK (LENGTH(TRIM(part_name)) >= 3) NOT VALID;

ALTER TABLE parts
    DROP CONSTRAINT IF EXISTS CK_parts_price_range;
ALTER TABLE parts
    ADD CONSTRAINT CK_parts_price_range
    CHECK (price > 0 AND price <= 1000000.00) NOT VALID;

ALTER TABLE parts
    DROP CONSTRAINT IF EXISTS CK_parts_article_number_format;
ALTER TABLE parts
    ADD CONSTRAINT CK_parts_article_number_format
    CHECK (article_number ~ '^[A-Z0-9-]{3,20}$') NOT VALID;

ALTER TABLE parts
    DROP CONSTRAINT IF EXISTS CK_parts_article_slash;
ALTER TABLE parts
    ADD CONSTRAINT CK_parts_article_slash
    CHECK (article_number ~ '^[A-Z0-9/-]{3,20}$') NOT VALID;

ALTER TABLE parts
    DROP CONSTRAINT IF EXISTS UQ_parts_article_number;
ALTER TABLE parts
    ADD CONSTRAINT UQ_parts_article_number
    UNIQUE (article_number);

ALTER TABLE suppliers
    DROP CONSTRAINT IF EXISTS CK_suppliers_name_length;
ALTER TABLE suppliers
    ADD CONSTRAINT CK_suppliers_name_length
    CHECK (LENGTH(TRIM(supplier_name)) >= 2) NOT VALID;

ALTER TABLE suppliers
    DROP CONSTRAINT IF EXISTS CK_suppliers_phone_format;
ALTER TABLE suppliers
    ADD CONSTRAINT CK_suppliers_phone_format
    CHECK (phone IS NULL OR phone ~ '^(\+380|0)[0-9]{9}$') NOT VALID;

ALTER TABLE suppliers
    DROP CONSTRAINT IF EXISTS CK_suppliers_email_regex;
ALTER TABLE suppliers
    ADD CONSTRAINT CK_suppliers_email_regex
    CHECK (email IS NULL OR email ~* '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$') NOT VALID;

ALTER TABLE employees
    DROP CONSTRAINT IF EXISTS CK_employees_last_name_format;
ALTER TABLE employees
    ADD CONSTRAINT CK_employees_last_name_format
    CHECK (last_name ~ '^[А-ЯІЇЄҐA-Z][а-яіїєґa-z''-]{1,49}$') NOT VALID;

ALTER TABLE employees
    DROP CONSTRAINT IF EXISTS CK_employees_first_name_format;
ALTER TABLE employees
    ADD CONSTRAINT CK_employees_first_name_format
    CHECK (first_name ~ '^[А-ЯІЇЄҐA-Z][а-яіїєґa-z''-]{1,49}$') NOT VALID;

ALTER TABLE employees
    DROP CONSTRAINT IF EXISTS CK_employees_middle_name_format;
ALTER TABLE employees
    ADD CONSTRAINT CK_employees_middle_name_format
    CHECK (middle_name IS NULL OR middle_name ~ '^[А-ЯІЇЄҐA-Z][а-яіїєґa-z''-]{1,49}$') NOT VALID;

ALTER TABLE employees
    DROP CONSTRAINT IF EXISTS CK_employees_phone_strict_format;
ALTER TABLE employees
    ADD CONSTRAINT CK_employees_phone_strict_format
    CHECK (phone ~ '^(\+380|0)[0-9]{9}$') NOT VALID;

ALTER TABLE employees
    DROP CONSTRAINT IF EXISTS CK_employees_position_allowed;
ALTER TABLE employees
    ADD CONSTRAINT CK_employees_position_allowed
    CHECK (position IN ('Менеджер', 'Продавець', 'Комірник', 'Адміністратор', 'Старший менеджер')) NOT VALID;

ALTER TABLE orders
    DROP CONSTRAINT IF EXISTS CK_orders_total_amount_non_negative;
ALTER TABLE orders
    ADD CONSTRAINT CK_orders_total_amount_non_negative
    CHECK (total_amount >= 0) NOT VALID;

ALTER TABLE orders
    DROP CONSTRAINT IF EXISTS CK_orders_order_date_range;
ALTER TABLE orders
    ADD CONSTRAINT CK_orders_order_date_range
    CHECK (order_date >= '2020-01-01' AND order_date <= CURRENT_TIMESTAMP) NOT VALID;

ALTER TABLE orders
    DROP CONSTRAINT IF EXISTS CK_orders_status_allowed;
ALTER TABLE orders
    ADD CONSTRAINT CK_orders_status_allowed
    CHECK (status IN ('Нове', 'В обробці', 'Виконано', 'Скасовано')) NOT VALID;

ALTER TABLE order_items
    DROP CONSTRAINT IF EXISTS CK_order_items_quantity_max;
ALTER TABLE order_items
    ADD CONSTRAINT CK_order_items_quantity_max
    CHECK (quantity > 0 AND quantity <= 1000) NOT VALID;

ALTER TABLE order_items
    DROP CONSTRAINT IF EXISTS CK_order_items_price_positive;
ALTER TABLE order_items
    ADD CONSTRAINT CK_order_items_price_positive
    CHECK (price > 0) NOT VALID;

ALTER TABLE payments
    DROP CONSTRAINT IF EXISTS CK_payments_amount_positive;
ALTER TABLE payments
    ADD CONSTRAINT CK_payments_amount_positive
    CHECK (amount > 0) NOT VALID;

ALTER TABLE payments
    DROP CONSTRAINT IF EXISTS CK_payments_method_allowed;
ALTER TABLE payments
    ADD CONSTRAINT CK_payments_method_allowed
    CHECK (payment_method IN ('Картка', 'Готівка', 'Безготівковий розрахунок', 'Післяплата')) NOT VALID;

ALTER TABLE payments
    DROP CONSTRAINT IF EXISTS CK_payments_status_allowed;
ALTER TABLE payments
    ADD CONSTRAINT CK_payments_status_allowed
    CHECK (status IN ('Очікує', 'Оплачено', 'Скасовано')) NOT VALID;

ALTER TABLE payments
    DROP CONSTRAINT IF EXISTS CK_payments_date_range;
ALTER TABLE payments
    ADD CONSTRAINT CK_payments_date_range
    CHECK (payment_date >= '2020-01-01') NOT VALID;

ALTER TABLE warehouses
    DROP CONSTRAINT IF EXISTS CK_warehouses_name_length;
ALTER TABLE warehouses
    ADD CONSTRAINT CK_warehouses_name_length
    CHECK (LENGTH(TRIM(warehouse_name)) >= 3) NOT VALID;

ALTER TABLE warehouses
    DROP CONSTRAINT IF EXISTS UQ_warehouses_name;
ALTER TABLE warehouses
    ADD CONSTRAINT UQ_warehouses_name
    UNIQUE (warehouse_name);

ALTER TABLE shipments
    DROP CONSTRAINT IF EXISTS CK_shipments_status_allowed;
ALTER TABLE shipments
    ADD CONSTRAINT CK_shipments_status_allowed
    CHECK (status IN ('Заплановано', 'В дорозі', 'Прийнято')) NOT VALID;

ALTER TABLE shipments
    DROP CONSTRAINT IF EXISTS CK_shipments_date_range;
ALTER TABLE shipments
    ADD CONSTRAINT CK_shipments_date_range
    CHECK (shipment_date >= '2020-01-01') NOT VALID;

ALTER TABLE shipment_items
    DROP CONSTRAINT IF EXISTS CK_shipment_items_quantity_positive;
ALTER TABLE shipment_items
    ADD CONSTRAINT CK_shipment_items_quantity_positive
    CHECK (quantity > 0 AND quantity <= 10000) NOT VALID;

ALTER TABLE shipment_items
    DROP CONSTRAINT IF EXISTS CK_shipment_items_price_positive;
ALTER TABLE shipment_items
    ADD CONSTRAINT CK_shipment_items_price_positive
    CHECK (purchase_price > 0) NOT VALID;

ALTER TABLE warehouse_stock
    DROP CONSTRAINT IF EXISTS CK_warehouse_stock_quantity_max;
ALTER TABLE warehouse_stock
    ADD CONSTRAINT CK_warehouse_stock_quantity_max
    CHECK (quantity >= 0 AND quantity <= 100000) NOT VALID;

ALTER TABLE orders
    ALTER COLUMN total_amount
    SET DEFAULT 0.00;

ALTER TABLE orders
    ALTER COLUMN status
    SET DEFAULT 'Нове';

ALTER TABLE orders
    ALTER COLUMN order_date
    SET DEFAULT CURRENT_TIMESTAMP;
