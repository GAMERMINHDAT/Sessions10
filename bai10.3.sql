CREATE DATABASE employee_audit_db;

CREATE SCHEMA audit_schema;

SET search_path TO audit_schema;

CREATE TABLE employees (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           position VARCHAR(100),
                           salary NUMERIC(12,2)
);

CREATE TABLE employees_log (
                               log_id SERIAL PRIMARY KEY,
                               employee_id INT,
                               operation VARCHAR(10), -- INSERT / UPDATE / DELETE
                               old_data JSONB,
                               new_data JSONB,
                               change_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_employee_changes()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO employees_log (
            employee_id,
            operation,
            old_data,
            new_data
        )
        VALUES (
                   NEW.id,
                   TG_OP,
                   NULL,
                   to_jsonb(NEW)
               );
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO employees_log (
            employee_id,
            operation,
            old_data,
            new_data
        )
        VALUES (
                   NEW.id,
                   TG_OP,
                   to_jsonb(OLD),
                   to_jsonb(NEW)
               );
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO employees_log (
            employee_id,
            operation,
            old_data,
            new_data
        )
        VALUES (
                   OLD.id,
                   TG_OP,
                   to_jsonb(OLD),
                   NULL
               );
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_employees_audit
    AFTER INSERT OR UPDATE OR DELETE
    ON employees
    FOR EACH ROW
EXECUTE FUNCTION log_employee_changes();

--Thực hành INSERT (Thêm mới)
INSERT INTO employees (name, position, salary)
VALUES
    ('Nguyễn Văn A', 'Developer', 1500),
    ('Trần Thị B', 'Tester', 1200);

--Thực hành UPDATE (Cập nhật)
UPDATE employees
SET salary = 1800, position = 'Senior Developer'
WHERE name = 'Nguyễn Văn A';

--Thực hành DELETE (Xóa)
DELETE FROM employees
WHERE name = 'Trần Thị B';

--Kiểm tra bảng log
SELECT
    employee_id,
    operation,
    old_data,
    new_data,
    change_time
FROM employees_log
ORDER BY change_time;