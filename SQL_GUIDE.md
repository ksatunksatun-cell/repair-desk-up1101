# База данных сервисного центра
Пастухов Юрий Олегович · группа 24/9-3 п · УП.11.01 · АНПОО «Сургутский институт экономики, управления и права». Период по графику 8–14 декабря 2026 г.

Проект обслуживает приём техники, назначение мастеров, учёт услуг и расчёт стоимости ремонта. Демонстрационные имена, модели и адреса вымышлены. **СУБД и инструменты проверки:** PostgreSQL 17.12, psql, pg_dump и pg_restore той же версии. ER-схема отрисована с помощью ReportLab. Итоговый архив PostgreSQL создан после подгрузки 12 000 дополнительных заказов.

## Запуск с нуля
Нужен локальный учебный PostgreSQL 17 с утилитами командной строки в PATH. Команды выполнять из распакованного корневого каталога. Подключение в примере: localhost, порт 5432, UTF-8. Укажите свою административную роль вместо sc_owner; ей нужны LOGIN, CREATEDB и CREATEROLE, права владельца рабочей базы и объектов. При отсутствии этих полномочий административные шаги выполняет администратор. Пароли в файлах проекта не хранятся. На Windows команды работают в PowerShell или cmd при доступных утилитах. Для русскоязычного вывода в PowerShell можно задать `$env:PGCLIENTENCODING="UTF8"` и выполнить `chcp 65001`.

Файлы 01–08 рассчитаны на новое учебное окружение, в котором имена базы и прикладных ролей свободны. На общем сервере согласуйте с администратором префикс up1101_pastukhov и имя базы. Чтобы провести повторное развёртывание без конфликта имён, используйте отдельный чистый экземпляр. Пароль владельца вводите по запросу клиента. Если локальный сервер использует иной порт, добавьте его через ключ -p или переменную PGPORT.
```text
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d postgres -f sql/01_create_database.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/02_schema.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/03_seed.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f checks/counts.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/04_queries.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/05_dml_transactions.sql
```
Первая команда выполняется вне транзакции. Пользовательская схема называется repair. Даты периода Q01 и Q10, фрагмент модели Q02 и порог Q06 находятся прямо в соответствующих SELECT. Q08 использует календарную дату сервера; результаты в отчёте получены 08.12.2026. Справочник цен и согласованные цены позиций хранятся раздельно. Для нового заказа копируйте действующий тариф, как в D01. D03 удаляет только специально созданный заказ. Пропуски в номерах identity после удаления или отката допустимы.

## Замеры и индексы
```text
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/06_benchmark_data.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f checks/benchmark.sql -o before_local.txt
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/07_indexes.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f checks/benchmark.sql -o after_local.txt
```
B1 выбирает активные заказы за 15.01.2023, B2 — задания сотрудника № 2 за 01–03.02.2023. Сравните результаты SELECT и затем узлы планов, Execution Time и Buffers. Полные контрольные выводы лежат в evidence/plans_before.txt и evidence/plans_after.txt. Вероятны отличия времени и плана из-за платформы, кэша и статистики. Нагрузочный скрипт запускайте однократно.

## Настройка доступа
```text
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov -f sql/08_roles.sql
psql -X -h localhost -U sc_owner -d sc_pastukhov
```
В открытом интерактивном psql назначьте два отдельных локальных пароля без вывода текста пароля на экран:
```text
\password up1101_pastukhov_op
\password up1101_pastukhov_ro
\q
```
Проверка отдельными подключениями:
```text
psql -X -h localhost -U up1101_pastukhov_op -d sc_pastukhov -c "SELECT current_user, count(*) FROM repair.orders"
psql -X -h localhost -U up1101_pastukhov_ro -d sc_pastukhov -c "UPDATE repair.services SET price=price WHERE false"
```
Вторая команда должна получить SQLSTATE 42501. Полный сценарий изолированных проверок находится в checks/verify.py (Python 3, без зависимостей). Установите PGHOST, PGPORT, PGUSER (владелец), PGDATABASE и при необходимости PGPASSFILE с локальными данными для всех трёх ролей по правилам PostgreSQL. Затем выполните `python checks/verify.py`. Каждая проба открывает отдельное подключение. Ошибки сверяются по SQLSTATE; изменения откатываются. Последовательности могут получать новые номера при отмене вставки. Проверки проводить до снятия копии, чтобы последующее сравнение состояния последовательностей было точным.

## Резервная копия и проверка восстановления
В backup/database.dump лежит готовая копия в формате custom. Для собственного снимка используйте другое имя:
```text
pg_dump -h localhost -U sc_owner -Fc -d sc_pastukhov -f local_copy.dump
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d postgres -c "CREATE DATABASE sc_pastukhov_restore TEMPLATE template0"
pg_restore -h localhost -U sc_owner --exit-on-error --single-transaction --no-owner --no-acl -d sc_pastukhov_restore backup/database.dump
psql -X -1 -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov_restore -f checks/grants.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov_restore -f checks/counts.sql
psql -X -v ON_ERROR_STOP=1 -h localhost -U sc_owner -d sc_pastukhov_restore -f checks/inventory.sql -o restored_local.txt
```
Имя базы восстановления должно быть свободно. Команд удаления базы в комплекте нет. На другом экземпляре, где прикладные роли ещё не созданы, после pg_restore выполните **sql/08_roles.sql** в восстановленной базе вместо checks/grants.sql и задайте пароли. Владелец при восстановлении — пользователь, выполняющий pg_restore. Дамп базы не содержит паролей ролей. Права базы, схем и таблиц применяются к текущей базе с помощью checks/grants.sql.

Для сверки свежей копии выполните checks/inventory.sql также на её источнике. Сравните файлы, например `fc.exe /N original_local.txt restored_local.txt` в Windows или `diff -u original_local.txt restored_local.txt` в Linux. Сверка включает столбцы, определения ограничений и индексов, количество строк и MD5 упорядоченных строк каждой таблицы, состояние последовательностей. Файлы evidence/original.txt и evidence/restored.txt совпадают для приложенного дампа.

## Навигация
- design/erd.pdf и design/data_dictionary.md — схема и словарь всех полей.
- sql/ — восемь стадий развёртывания; checks/ — вспомогательные SQL и отдельные проверки.
- evidence/acceptance.md — критерии A01–A13, ожидаемые и полученные результаты, ссылки на первичные выводы psql.
- report/ — отчёт в DOCX и PDF.

Для показа на защите откройте ER-диаграмму, запустите Q04, Q05 и Q10 на демонстрационном наборе, покажите D01–D04, два замера, проверку прав и сверку восстановления. В готовом дампе присутствует нагрузка: Q04 и Q05 по всей базе дадут другие числа, чем в демонстрационном выводе. Для точного повтора исходных результатов пройдите шаги 01–05 на чистой базе.

### Короткие ответы для защиты
1. **Почему шесть таблиц?** Заказ относится к устройству, устройство — к клиенту, а мастер назначается на заказ. Отдельная таблица позиций связывает заказы с каталогом услуг и позволяет одной услуге входить в разные заказы.
2. **Почему две цены?** Каталог задаёт сегодняшнюю цену. Позиция хранит цену, согласованную при оформлении. Для заказа № 1 расчёт по трём строкам даёт 2 × 1 450 + 3 × 1 800 + 1 × 900 = 9 200 рублей.
3. **Зачем LEFT JOIN в Q04 и Q05?** У клиента № 20 нет заказов, а у заказа № 46 нет позиций. LEFT JOIN сохраняет эти строки. Q04 считает только непустые номера заказов, Q05 преобразует пустой результат SUM в ноль.
4. **Что дал индекс?** B1 оставил четыре строки, как и до индексации. Обращений к буферам стало 12 вместо 89. Для B2 — 9 вместо 89, при тех же семи строках. Время меняется между запусками; план показывает способ чтения.
5. **Как доказать корректность восстановления?** Войти в отдельную восстановленную базу, получить её имя и количество заказов. Затем сравнить полные описи всех шести таблиц, определения ограничений и индексов и состояния последовательностей.
