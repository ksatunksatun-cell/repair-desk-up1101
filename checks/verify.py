"""Проверка из отдельных подключений psql. PGHOST, PGPORT, PGDATABASE и PGUSER задаёт владелец.
Пароли при необходимости задаются в локальном файле паролей PostgreSQL (PGPASSFILE)."""
import os
import subprocess

OWNER = os.environ.get("PGUSER")
OP = "up1101_pastukhov_op"
RO = "up1101_pastukhov_ro"

def check(user, label, query, expected=None):
    cmd = ["psql", "-X", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
    if user:
        cmd += ["-U", user]
    # Закрытие соединения при ожидаемой ошибке также откатывает транзакцию.
    res = subprocess.run(cmd, input="BEGIN;\nSET LOCAL search_path=repair;\n"+query+"\nROLLBACK;\n",
                         text=True, capture_output=True)
    print(label, "|", user, "|", expected or "успех")
    print((res.stdout + res.stderr).strip())
    if expected:
        assert res.returncode and expected+":" in res.stderr, label
    else:
        assert res.returncode == 0, label

if __name__ == "__main__":
    check(OWNER,"A03 / несуществующее устройство","INSERT INTO orders(device_id,staff_id) VALUES (-1,1);","23503")
    check(OWNER,"A04 / дубликат","INSERT INTO services(title,price) VALUES ('Диагностика',1);","23505")
    check(OWNER,"A04 / NULL","INSERT INTO staff(full_name) VALUES (NULL);","23502")
    check(OWNER,"A04 / количество","UPDATE order_items SET quantity=0 WHERE order_id=1;","23514")
    check(OWNER,"A04 / завершение без даты","UPDATE orders SET status='done',finished_on=NULL WHERE order_id=1;","23514")
    check(OWNER,"A04 / срок до приёма","UPDATE orders SET due_on=received_on-1 WHERE order_id=1;","23514")
    check(OWNER,"A07 / ошибочная вторая позиция",
          "INSERT INTO orders(device_id,staff_id) VALUES (1,1) RETURNING order_id AS k \\gset\n"
          "INSERT INTO order_items VALUES (:k,1,1,100),(:k,2,0,100);","23514")
    read = "SELECT current_user,(SELECT count(*) FROM orders) AS orders, (SELECT count(*) FROM order_items) AS items;"
    check(OP,"A10 / чтение и ввод",read+"""
        INSERT INTO orders(device_id,staff_id) VALUES(1,1) RETURNING order_id AS k \\gset
        INSERT INTO order_items VALUES (:k,1,1,500);
        UPDATE order_items SET quantity=2 WHERE order_id=:k RETURNING quantity;
        UPDATE orders SET status='working' WHERE order_id=:k RETURNING status;""")
    check(RO,"A11 / чтение",read)
    for role in [OP,RO]:
        for label,sql in [
            ("DELETE","DELETE FROM orders WHERE false;"),
            ("справочник","UPDATE services SET price=price WHERE false;"),
            ("DDL","CREATE TABLE repair.test_denied(x int);"),
            ("DDL public","CREATE TABLE public.test_denied(x int);"),
            ("TEMP","CREATE TEMP TABLE test_denied(x int);"),
            ("роль","CREATE ROLE up1101_pastukhov_denied_probe;")]:
            check(role,label,sql,"42501")
        check(role,"атрибуты роли и членство","""SELECT rolname,rolsuper,rolcreatedb,rolcreaterole,rolinherit,
        EXISTS(SELECT FROM pg_auth_members WHERE member=r.oid) AS has_membership
        FROM pg_roles r WHERE rolname=current_user;""")
    for sql in ["INSERT INTO orders(device_id,staff_id) VALUES (1,1);",
                "UPDATE orders SET status='working' WHERE false;",
                "INSERT INTO order_items VALUES (1,1,1,500);"]:
        check(RO,"A11 / запись запрещена",sql,"42501")
