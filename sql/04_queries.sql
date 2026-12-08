SET search_path TO repair;
-- Q01. Активные заказы, принятые в ноябре. Правая граница исключена.
SELECT order_id, received_on, status FROM orders
WHERE status IN ('accepted','working')
  AND received_on >= DATE '2026-11-01' AND received_on < DATE '2026-12-01'
ORDER BY received_on, order_id;

-- Q02. Поиск по фрагменту модели без учёта регистра.
SELECT device_id, model, serial_no FROM devices
WHERE model ILIKE '%луч%' ORDER BY device_id;

-- Q03. Карточка заказа с владельцем, устройством и исполнителем.
SELECT o.order_id, c.full_name AS client, d.model, d.serial_no, s.full_name AS technician
FROM orders o JOIN devices d USING (device_id) JOIN clients c USING (client_id)
JOIN staff s USING (staff_id) ORDER BY o.order_id;

-- Q04. Количество заказов каждого клиента, включая нулевые значения.
SELECT c.client_id, c.full_name, count(o.order_id) AS orders_count
FROM clients c LEFT JOIN devices d USING (client_id) LEFT JOIN orders o USING (device_id)
GROUP BY c.client_id ORDER BY orders_count DESC, c.client_id;

-- Q05. Стоимость по зафиксированной цене каждой позиции, в рублях.
SELECT o.order_id, coalesce(sum(i.quantity*i.unit_price),0) AS total
FROM orders o LEFT JOIN order_items i USING (order_id)
GROUP BY o.order_id ORDER BY o.order_id;

-- Q06. Мастера, завершившие хотя бы три заказа.
SELECT s.staff_id,s.full_name,count(*) AS finished
FROM staff s JOIN orders o USING (staff_id) WHERE o.status='done'
GROUP BY s.staff_id HAVING count(*)>=3 ORDER BY finished DESC,s.staff_id;

-- Q07. Заказы дороже среднего среди заказов с позициями.
WITH totals AS (
    SELECT order_id,sum(quantity*unit_price) AS total FROM order_items GROUP BY order_id
)
SELECT order_id,total FROM totals WHERE total>(SELECT avg(total) FROM totals)
ORDER BY total DESC,order_id;

-- Q08. Активные заказы с истёкшим сроком на дату запуска.
SELECT order_id,status,due_on FROM orders
WHERE status IN ('accepted','working') AND due_on<CURRENT_DATE
ORDER BY due_on,order_id;

-- Q09. Пять востребованных услуг по количеству заказанных единиц. Отмены исключены.
SELECT s.service_id,s.title,sum(i.quantity) AS units
FROM services s JOIN order_items i USING (service_id) JOIN orders o USING (order_id)
WHERE o.status<>'cancelled' GROUP BY s.service_id
ORDER BY units DESC,s.service_id LIMIT 5;

-- Q10. Заказы по месяцу приёма: разбивка по статусам и стоимость завершённых.
WITH per_order AS (
    SELECT o.order_id,o.status,coalesce(sum(i.quantity*i.unit_price),0) AS total
    FROM orders o LEFT JOIN order_items i USING (order_id)
    WHERE o.received_on>=DATE '2026-11-01' AND o.received_on<DATE '2026-12-01'
    GROUP BY o.order_id
)
SELECT count(*) AS all_orders, count(*) FILTER (WHERE status='accepted') AS accepted,
       count(*) FILTER (WHERE status='working') AS working,
       count(*) FILTER (WHERE status='done') AS done,
       count(*) FILTER (WHERE status='cancelled') AS cancelled,
       coalesce(sum(total) FILTER (WHERE status='done'),0) AS done_total FROM per_order;
