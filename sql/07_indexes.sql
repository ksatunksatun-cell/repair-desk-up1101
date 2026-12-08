BEGIN;
-- I01. История ремонтов одного устройства, дополнение к карточке Q03.
CREATE INDEX ix_orders_device ON repair.orders(device_id);
-- I02. Выборка за узкий интервал приёма (вариант Q01; месячная сводка Q10).
CREATE INDEX ix_orders_received ON repair.orders(received_on);
-- I03. Список задач сотрудника за период с сортировкой по дате и номеру.
CREATE INDEX ix_orders_staff_received ON repair.orders(staff_id,received_on,order_id);
COMMIT;
