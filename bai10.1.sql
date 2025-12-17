CREATE DATABASE product_trigger_db;

CREATE SCHEMA product_schema;

SET search_path TO product_schema;

CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
                          last_modified TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO products (id,name, price)
VALUES
    (1,'Laptop Dell', 1500.00),
    (2,'Chuột Logitech', 25.50),
    (3,'Bàn phím cơ', 80.00);
--Viết Function update_last_modified()
CREATE OR REPLACE FUNCTION update_last_modified()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
BEGIN
    NEW.last_modified := CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;
--Tạo Trigger trg_update_last_modified
CREATE TRIGGER trg_update_last_modified
    BEFORE UPDATE
    ON products
    FOR EACH ROW
EXECUTE FUNCTION update_last_modified();
--Kiểm tra Trigger bằng cách UPDATE một hoặc vài bản ghi
UPDATE products
SET price = 1600.00
WHERE name = 'Laptop Dell';