BEGIN;
CREATE SCHEMA repair;
SET LOCAL search_path TO repair;
CREATE TABLE clients (
    client_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL CHECK (btrim(full_name) <> ''),
    email text NOT NULL UNIQUE CHECK (email = lower(email) AND position('@' IN email) > 1)
);
CREATE TABLE devices (
    device_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id integer NOT NULL REFERENCES clients ON UPDATE RESTRICT ON DELETE RESTRICT,
    model text NOT NULL CHECK (btrim(model) <> ''),
    serial_no text NOT NULL UNIQUE CHECK (btrim(serial_no) <> '')
);
CREATE TABLE staff (
    staff_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL CHECK (btrim(full_name) <> '')
);
CREATE TABLE services (
    service_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL UNIQUE CHECK (btrim(title) <> ''),
    price numeric(10,2) NOT NULL CHECK (price >= 0)
);
CREATE TABLE orders (
    order_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id integer NOT NULL REFERENCES devices ON UPDATE RESTRICT ON DELETE RESTRICT,
    staff_id integer NOT NULL REFERENCES staff ON UPDATE RESTRICT ON DELETE RESTRICT,
    received_on date NOT NULL DEFAULT CURRENT_DATE,
    due_on date CHECK (due_on >= received_on),
    status text NOT NULL DEFAULT 'accepted'
        CHECK (status IN ('accepted','working','done','cancelled')),
    finished_on date CHECK (finished_on >= received_on),
    CHECK ((status = 'done') = (finished_on IS NOT NULL))
);
CREATE TABLE order_items (
    order_id integer NOT NULL REFERENCES orders ON UPDATE RESTRICT ON DELETE CASCADE,
    service_id integer NOT NULL REFERENCES services ON UPDATE RESTRICT ON DELETE RESTRICT,
    quantity integer NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price numeric(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, service_id)
);
COMMIT;
