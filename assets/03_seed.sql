-- Детерминированный демонстрационный набор в новой базе; имена вымышлены.
BEGIN;
SET LOCAL search_path TO repair;
INSERT INTO clients (full_name,email)
SELECT (ARRAY['Ирина','Вера','Анна','Мария'])[1+(i-1)%4] || ' ' ||
       (ARRAY['Лунова','Ветрова','Речная','Полянская','Лесова'])[1+(i-1)/4],
       'client'||i||'@example.invalid'
FROM generate_series(1,20) AS g(i) ORDER BY i;
INSERT INTO devices (client_id,model,serial_no)
SELECT 1+(i-1)%19, (ARRAY['Ноутбук Север','Планшет Луч','Монитор Вега','Моноблок Мир'])[1+(i-1)%4],
       'TEST-'||lpad(i::text,4,'0')
FROM generate_series(1,30) AS g(i) ORDER BY i;
INSERT INTO staff (full_name) VALUES ('Лев Мирный'),('Нина Ветрова'),('Олег Речной'),('Вера Росина'),('Иван Лунный');
INSERT INTO services (title,price) VALUES
('Диагностика',500),('Чистка системы охлаждения',1450),('Замена разъёма',1800),
('Настройка системы',900),('Замена экрана',3600),('Установка накопителя',1000),
('Ремонт клавиатуры',2100),('Обновление прошивки',750),('Замена вентилятора',1250),
('Проверка блока питания',650);
INSERT INTO orders (device_id,staff_id,received_on,due_on,status,finished_on)
SELECT 1+(i-1)%30, 1+(i-1)%4, day, CASE WHEN i%7<>0 THEN day+5 END, state,
       CASE WHEN state='done' THEN day+2 END
FROM generate_series(1,50) AS g(i)
CROSS JOIN LATERAL (SELECT date '2026-11-01'+((i-1)*7%36) AS day,
  (ARRAY['accepted','working','done','done','cancelled'])[1+(i-1)%5] AS state) x
ORDER BY i;
-- Принятый заказ № 46 оставим без услуг: итог должен быть нулевым.
-- Две услуги для 49 заказов и ещё по одной для первых двух.
INSERT INTO order_items (order_id,service_id,quantity,unit_price)
SELECT o.order_id,s.service_id,1+(o.order_id+k)%3,
       CASE WHEN o.order_id%5=0 THEN s.price-50 ELSE s.price END
FROM orders o CROSS JOIN generate_series(0,2) AS n(k)
JOIN services s ON true
WHERE o.order_id<>46 AND (k<2 OR o.order_id<=2)
  AND s.service_id=1+(o.order_id+k)%10;
COMMIT;
