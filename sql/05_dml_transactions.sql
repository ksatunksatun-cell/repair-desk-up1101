-- Выполняется в psql одним сеансом; \gset сохраняет фактически выданный ключ.
SET search_path TO repair;
-- D01. Заказ и две позиции фиксируются вместе.
BEGIN;
INSERT INTO orders (device_id,staff_id) VALUES (1,1) RETURNING order_id AS demo_id
\gset
INSERT INTO order_items(order_id,service_id,quantity,unit_price)
SELECT :demo_id,service_id,1,price FROM services WHERE service_id IN (1,2);
COMMIT;
SELECT order_id,status,count(service_id) AS positions FROM orders JOIN order_items USING(order_id)
WHERE order_id=:demo_id GROUP BY orders.order_id,order_id,status;
-- D02. Обе связанные величины меняются одновременно.
UPDATE orders SET status='done',finished_on=CURRENT_DATE WHERE order_id=:demo_id
RETURNING order_id,status,finished_on;
-- D04. Проверяем состояние до, внутри и после отмены операции.
SELECT 'before' AS phase,status FROM orders WHERE order_id=:demo_id;
BEGIN;
UPDATE orders SET status='working',finished_on=NULL WHERE order_id=:demo_id RETURNING 'inside' AS phase,status;
ROLLBACK;
SELECT 'after' AS phase,status,finished_on FROM orders WHERE order_id=:demo_id;
-- D03. Каскадное удаление затрагивает позиции только тестового заказа.
DELETE FROM orders WHERE order_id=:demo_id RETURNING order_id;
SELECT (SELECT count(*) FROM orders WHERE order_id=:demo_id) AS test_orders_left,
       (SELECT count(*) FROM order_items WHERE order_id=:demo_id) AS test_items_left;
