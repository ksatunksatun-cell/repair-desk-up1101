SELECT json_build_object('devices',(SELECT json_agg(json_build_array(device_id,serial_no||' · '||model) ORDER BY device_id) FROM repair.devices),
 'staff',(SELECT json_agg(json_build_array(staff_id,full_name) ORDER BY staff_id) FROM repair.staff),
 'services',(SELECT json_agg(json_build_array(service_id,title||' · '||price||' руб.') ORDER BY service_id) FROM repair.services)) AS result
