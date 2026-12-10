SELECT * FROM sp_GetClients();
SELECT * FROM sp_GetClients(p_Name => 'Ков', p_SortColumn => 'last_name', p_SortDirection => 1);
SELECT * FROM sp_GetClients(p_ClientID => 999999);

SELECT * FROM sp_GetParts(p_SortColumn => 'price', p_SortDirection => 1);
SELECT * FROM sp_GetOrders(p_Status => 'Виконано', p_PageSize => 10);
SELECT * FROM sp_GetCars(p_Brand => 'BMW', p_PageSize => 10);

CALL sp_SetClient(NULL, 'Олександр', 'Мельник', '+380671234567', 'melnyk@gmail.com');
CALL sp_SetClient(1, NULL, NULL, '+380991112233', NULL);
CALL sp_SetClient(NULL, 'Іван', 'Петренко', '123-невірний', 'test@gmail.com');
CALL sp_SetClient(NULL, 'Іван', 'Петренко', '+380679998877', 'bad-email');
CALL sp_SetClient(999999, 'Тест', 'Помилка');

CALL sp_SetPart(NULL, 'Ремінь ГРМ Contitech', 'CT-1045', 950.00);
CALL sp_SetPart(1, NULL, NULL, 550.00);
CALL sp_SetPart(NULL, 'Тест ціни', 'ERR-01', -100.00);
CALL sp_SetPart(NULL, 'Тест артикулу', '№1!', 250.00);

CALL sp_SetCar(NULL, 1, 'Audi', 'A4', 2019, 'WAUZZZ8K9AA123456');
CALL sp_SetOrder(NULL, 1, 1, 'Нове');

SELECT * FROM clients ORDER BY client_id;
SELECT * FROM parts ORDER BY part_id;
