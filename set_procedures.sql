CREATE OR REPLACE PROCEDURE sp_SetClient(
    INOUT p_client_id  INT          DEFAULT NULL,
    IN    p_first_name VARCHAR(50)  DEFAULT NULL,
    IN    p_last_name  VARCHAR(50)  DEFAULT NULL,
    IN    p_phone      VARCHAR(20)  DEFAULT NULL,
    IN    p_email      VARCHAR(100) DEFAULT NULL
)
LANGUAGE plpgsql
AS '
BEGIN
    IF p_phone IS NOT NULL AND TRIM(p_phone) <> '''' AND p_phone !~ ''^\+?[0-9]{10,15}$'' THEN
        RAISE EXCEPTION ''Некоректний формат телефону: %. Очікується 10-15 цифр (наприклад, +380671234567)'', p_phone;
    END IF;

    IF p_email IS NOT NULL AND TRIM(p_email) <> '''' AND p_email !~ ''^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$'' THEN
        RAISE EXCEPTION ''Некоректний формат електронної пошти: %'', p_email;
    END IF;

    IF p_client_id IS NULL THEN
        IF p_first_name IS NULL OR TRIM(p_first_name) = '''' THEN
            RAISE EXCEPTION ''Помилка створення: ім''''я клієнта не може бути порожнім'';
        END IF;

        IF p_last_name IS NULL OR TRIM(p_last_name) = '''' THEN
            RAISE EXCEPTION ''Помилка створення: прізвище клієнта не може бути порожнім'';
        END IF;

        IF p_phone IS NULL OR TRIM(p_phone) = '''' THEN
            RAISE EXCEPTION ''Помилка створення: телефон клієнта є обов''''язковим'';
        END IF;

        INSERT INTO clients (first_name, last_name, phone, email)
        VALUES (TRIM(p_first_name), TRIM(p_last_name), TRIM(p_phone), NULLIF(TRIM(p_email), ''''))
        RETURNING client_id INTO p_client_id;

        RAISE NOTICE ''Успішно додано нового клієнта з ID = %'', p_client_id;
    ELSE
        IF p_client_id <= 0 THEN
            RAISE EXCEPTION ''ID клієнта (%) має бути додатним числом'', p_client_id;
        END IF;

        IF NOT EXISTS (SELECT 1 FROM clients WHERE client_id = p_client_id) THEN
            RAISE EXCEPTION ''Клієнта з ID = % не знайдено для оновлення'', p_client_id;
        END IF;

        IF p_first_name IS NULL AND p_last_name IS NULL AND p_phone IS NULL AND p_email IS NULL THEN
            RAISE EXCEPTION ''Не передано жодного поля для оновлення клієнта з ID = %'', p_client_id;
        END IF;

        UPDATE clients
        SET first_name = COALESCE(NULLIF(TRIM(p_first_name), ''''), first_name),
            last_name  = COALESCE(NULLIF(TRIM(p_last_name), ''''), last_name),
            phone      = COALESCE(NULLIF(TRIM(p_phone), ''''), phone),
            email      = COALESCE(NULLIF(TRIM(p_email), ''''), email)
        WHERE client_id = p_client_id;

        RAISE NOTICE ''Дані клієнта з ID = % успішно оновлено'', p_client_id;
    END IF;

EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE ''Помилка унікальності: клієнт із таким телефоном або email вже існує (%)'', SQLERRM;
    WHEN check_violation THEN
        RAISE NOTICE ''Помилка обмеження таблиці: перевірте коректність даних (%)'', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE ''Помилка виконання sp_SetClient: %'', SQLERRM;
END;
';

CREATE OR REPLACE PROCEDURE sp_SetPart(
    INOUT p_part_id        INT            DEFAULT NULL,
    IN    p_part_name      VARCHAR(100)   DEFAULT NULL,
    IN    p_article_number VARCHAR(20)    DEFAULT NULL,
    IN    p_price          NUMERIC(10, 2) DEFAULT NULL
)
LANGUAGE plpgsql
AS '
BEGIN
    IF p_price IS NOT NULL AND p_price <= 0 THEN
        RAISE EXCEPTION ''Ціна запчастини (%) має бути більшою за 0'', p_price;
    END IF;

    IF p_article_number IS NOT NULL AND TRIM(p_article_number) <> '''' 
       AND UPPER(TRIM(p_article_number)) !~ ''^[A-Z0-9/-]{3,20}$'' THEN
        RAISE EXCEPTION ''Некоректний формат артикулу: %. Дозволено 3-20 символів (латинські літери, цифри, дефіс або слеш)'', p_article_number;
    END IF;

    IF p_part_id IS NULL THEN
        IF p_part_name IS NULL OR TRIM(p_part_name) = '''' THEN
            RAISE EXCEPTION ''Помилка створення: назва запчастини є обов''''язковою'';
        END IF;

        IF p_article_number IS NULL OR TRIM(p_article_number) = '''' THEN
            RAISE EXCEPTION ''Помилка створення: артикул запчастини є обов''''язковим'';
        END IF;

        IF p_price IS NULL THEN
            RAISE EXCEPTION ''Помилка створення: ціна запчастини є обов''''язковою'';
        END IF;

        INSERT INTO parts (part_name, article_number, price)
        VALUES (TRIM(p_part_name), UPPER(TRIM(p_article_number)), p_price)
        RETURNING part_id INTO p_part_id;

        RAISE NOTICE ''Успішно додано нову запчастину з ID = %'', p_part_id;
    ELSE
        IF p_part_id <= 0 THEN
            RAISE EXCEPTION ''ID запчастини (%) має бути додатним числом'', p_part_id;
        END IF;

        IF NOT EXISTS (SELECT 1 FROM parts WHERE part_id = p_part_id) THEN
            RAISE EXCEPTION ''Запчастину з ID = % не знайдено для оновлення'', p_part_id;
        END IF;

        IF p_part_name IS NULL AND p_article_number IS NULL AND p_price IS NULL THEN
            RAISE EXCEPTION ''Не передано жодного поля для оновлення запчастини з ID = %'', p_part_id;
        END IF;

        UPDATE parts
        SET part_name      = COALESCE(NULLIF(TRIM(p_part_name), ''''), part_name),
            article_number = COALESCE(NULLIF(UPPER(TRIM(p_article_number)), ''''), article_number),
            price          = COALESCE(p_price, price)
        WHERE part_id = p_part_id;

        RAISE NOTICE ''Запчастину з ID = % успішно оновлено'', p_part_id;
    END IF;

EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE ''Помилка унікальності: запчастина з артикулом % вже існує'', p_article_number;
    WHEN check_violation THEN
        RAISE NOTICE ''Помилка обмеження таблиці: перевірте дані запчастини (%)'', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE ''Помилка виконання sp_SetPart: %'', SQLERRM;
END;
';

CREATE OR REPLACE PROCEDURE sp_SetCar(
    INOUT p_car_id      INT         DEFAULT NULL,
    IN    p_client_id   INT         DEFAULT NULL,
    IN    p_brand       VARCHAR(50) DEFAULT NULL,
    IN    p_model       VARCHAR(50) DEFAULT NULL,
    IN    p_year_issued INT         DEFAULT NULL,
    IN    p_vin_code    VARCHAR(17) DEFAULT NULL
)
LANGUAGE plpgsql
AS '
BEGIN
    IF p_car_id IS NULL THEN
        IF p_client_id IS NULL THEN
            RAISE EXCEPTION ''Помилка створення: client_id є обов''''язковим'';
        END IF;

        IF p_brand IS NULL OR TRIM(p_brand) = '''' THEN
            RAISE EXCEPTION ''Помилка створення: марка авто не може бути порожньою'';
        END IF;

        INSERT INTO cars (client_id, brand, model, year_issued, vin_code)
        VALUES (p_client_id, TRIM(p_brand), TRIM(p_model), p_year_issued, TRIM(p_vin_code))
        RETURNING car_id INTO p_car_id;

        RAISE NOTICE ''Успішно додано автомобіль з ID = %'', p_car_id;
    ELSE
        IF NOT EXISTS (SELECT 1 FROM cars WHERE car_id = p_car_id) THEN
            RAISE EXCEPTION ''Автомобіль з ID = % не знайдено'', p_car_id;
        END IF;

        UPDATE cars
        SET brand       = COALESCE(NULLIF(TRIM(p_brand), ''''), brand),
            model       = COALESCE(NULLIF(TRIM(p_model), ''''), model),
            year_issued = COALESCE(p_year_issued, year_issued),
            vin_code    = COALESCE(NULLIF(TRIM(p_vin_code), ''''), vin_code)
        WHERE car_id = p_car_id;

        RAISE NOTICE ''Дані автомобіля з ID = % оновлено'', p_car_id;
    END IF;

EXCEPTION
    WHEN unique_violation THEN
        RAISE NOTICE ''Помилка унікальності VIN-коду: %'', SQLERRM;
    WHEN check_violation THEN
        RAISE NOTICE ''Помилка обмеження таблиці: %'', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE ''Помилка виконання sp_SetCar: %'', SQLERRM;
END;
';

CREATE OR REPLACE PROCEDURE sp_SetOrder(
    INOUT p_order_id    INT         DEFAULT NULL,
    IN    p_client_id   INT         DEFAULT NULL,
    IN    p_employee_id INT         DEFAULT NULL,
    IN    p_status      VARCHAR(50) DEFAULT NULL
)
LANGUAGE plpgsql
AS '
BEGIN
    IF p_order_id IS NULL THEN
        IF p_client_id IS NULL OR p_employee_id IS NULL THEN
            RAISE EXCEPTION ''Помилка створення: client_id та employee_id є обов''''язковими'';
        END IF;

        INSERT INTO orders (client_id, employee_id, status)
        VALUES (p_client_id, p_employee_id, COALESCE(p_status, ''Нове''))
        RETURNING order_id INTO p_order_id;

        RAISE NOTICE ''Успішно створено замовлення з ID = %'', p_order_id;
    ELSE
        IF NOT EXISTS (SELECT 1 FROM orders WHERE order_id = p_order_id) THEN
            RAISE EXCEPTION ''Замовлення з ID = % не знайдено'', p_order_id;
        END IF;

        UPDATE orders
        SET status = COALESCE(NULLIF(TRIM(p_status), ''''), status)
        WHERE order_id = p_order_id;

        RAISE NOTICE ''Статус замовлення з ID = % оновлено'', p_order_id;
    END IF;

EXCEPTION
    WHEN check_violation THEN
        RAISE NOTICE ''Некоректний статус замовлення: %'', SQLERRM;
    WHEN OTHERS THEN
        RAISE NOTICE ''Помилка виконання sp_SetOrder: %'', SQLERRM;
END;
';
