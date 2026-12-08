SELECT coalesce(json_agg(row_to_json(q)), '[]') AS result FROM (
 SELECT o.order_id AS id,d.model AS model,c.full_name AS client,s.full_name AS master,o.status,
 coalesce((SELECT sum(quantity*unit_price) FROM repair.order_items i WHERE i.order_id=o.order_id),0) AS total
 FROM repair.orders o JOIN repair.devices d USING(device_id) JOIN repair.clients c USING(client_id)
 JOIN repair.staff s USING(staff_id) 
 WHERE ($1::jsonb->>'search' IS NULL OR concat_ws(' ',o.order_id,d.model,c.full_name,d.serial_no) ILIKE '%'||($1::jsonb->>'search')||'%')
 ORDER BY o.order_id DESC LIMIT 60) q
