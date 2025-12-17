CREATE DATABASE customer_audit_db;

CREATE SCHEMA audit_schema5;

SET search_path TO audit_schema5;

CREATE TABLE customers (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           email VARCHAR(150),
                           phone VARCHAR(20),
                           address TEXT
);

CREATE TABLE customers_log (
                               log_id SERIAL PRIMARY KEY,
                               customer_id INT,
                               operation VARCHAR(10),        -- INSERT / UPDATE / DELETE
                               old_data JSONB,
                               new_data JSONB,
                               changed_by TEXT,
                               change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_customer_changes()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO customers_log (
            customer_id,
            operation,
            old_data,
            new_data,
            changed_by
        )
        VALUES (
                   NEW.id,
                   TG_OP,
                   NULL,
                   to_jsonb(NEW),
                   current_user
               );
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO customers_log (
            customer_id,
            operation,
            old_data,
            new_data,
            changed_by
        )
        VALUES (
                   NEW.id,
                   TG_OP,
                   to_jsonb(OLD),
                   to_jsonb(NEW),
                   current_user
               );
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO customers_log (
            customer_id,
            operation,
            old_data,
            new_data,
            changed_by
        )
        VALUES (
                   OLD.id,
                   TG_OP,
                   to_jsonb(OLD),
                   NULL,
                   current_user
               );
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_customers_audit
    AFTER INSERT OR UPDATE OR DELETE
    ON customers
    FOR EACH ROW
EXECUTE FUNCTION log_customer_changes();

INSERT INTO customers (id,name, email, phone, address)
VALUES
    (1,'Nguyễn Văn A', 'a@gmail.com', '0901111111', 'Hà Nội'),
    (2,'Trần Thị B', 'b@gmail.com', '0902222222', 'TP HCM');

UPDATE customers
SET phone = '0988888888', address = 'Đà Nẵng'
WHERE name = 'Nguyễn Văn A';

DELETE FROM customers
WHERE name = 'Trần Thị B';

SELECT
    customer_id,
    operation,
    old_data,
    new_data,
    changed_by,
    change_time
FROM customers_log
ORDER BY change_time;

