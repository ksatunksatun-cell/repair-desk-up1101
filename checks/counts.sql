SELECT 'clients' AS object,count(*) FROM repair.clients
UNION ALL SELECT 'devices',count(*) FROM repair.devices
UNION ALL SELECT 'staff',count(*) FROM repair.staff
UNION ALL SELECT 'services',count(*) FROM repair.services
UNION ALL SELECT 'orders',count(*) FROM repair.orders
UNION ALL SELECT 'order_items',count(*) FROM repair.order_items;
SELECT status,count(*) FROM repair.orders GROUP BY status ORDER BY status;
SELECT staff_id FROM repair.staff s WHERE NOT EXISTS (SELECT FROM repair.orders o WHERE o.staff_id=s.staff_id);
SELECT c.client_id FROM repair.clients c WHERE NOT EXISTS (
SELECT FROM repair.devices d JOIN repair.orders o USING(device_id) WHERE d.client_id=c.client_id);
