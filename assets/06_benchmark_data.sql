BEGIN;
SET LOCAL search_path TO repair;
-- Нагрузка отделена от демонстрационного месяца. Последовательность может иметь пропуски.
WITH added AS (
 INSERT INTO orders (device_id,staff_id,received_on,due_on,status,finished_on)
 SELECT 1+((i-1)%30),1+((i*7)%4),day,day+10,state,
        CASE WHEN state='done' THEN day+4 END
 FROM generate_series(1,12000) AS g(i)
 CROSS JOIN LATERAL (SELECT DATE '2022-01-01'+((i*31)%1201) AS day,
      (ARRAY['done','done','cancelled','working','accepted'])[1+i%5] AS state) x
 ORDER BY i RETURNING order_id
)
INSERT INTO order_items(order_id,service_id,quantity,unit_price)
SELECT a.order_id,s.service_id,1+(a.order_id%3),s.price FROM added a
JOIN services s ON s.service_id=1+a.order_id%10;
COMMIT;
