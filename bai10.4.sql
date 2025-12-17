CREATE DATABASE inventory_trigger_db;

CREATE SCHEMA inventory_schema4;

SET search_path TO inventory_schema4;

CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100) NOT NULL,
                          stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        product_id INT NOT NULL,
                        quantity INT NOT NULL CHECK (quantity > 0),

                        CONSTRAINT fk_orders_products
                            FOREIGN KEY (product_id)
                                REFERENCES products(id)
                                ON DELETE CASCADE
);

CREATE OR REPLACE FUNCTION update_product_stock()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
BEGIN
    -- INSERT: trừ tồn kho
    IF TG_OP = 'INSERT' THEN
        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;

        -- UPDATE: điều chỉnh tồn kho theo chênh lệch
    ELSIF TG_OP = 'UPDATE' THEN
        UPDATE products
        SET stock = stock + OLD.quantity - NEW.quantity
        WHERE id = NEW.product_id;

        RETURN NEW;

        -- DELETE: trả lại tồn kho
    ELSIF TG_OP = 'DELETE' THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;

        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$;

CREATE TRIGGER trg_update_product_stock
    AFTER INSERT OR UPDATE OR DELETE
    ON orders
    FOR EACH ROW
EXECUTE FUNCTION update_product_stock();

INSERT INTO products (id,name, stock)
VALUES
    (1,'Laptop Dell', 10),
    (2,'Chuột Logitech', 50);
--
SELECT * FROM products;
--
INSERT INTO orders (product_id, quantity)
VALUES (1, 3);
--
SELECT * FROM products WHERE id = 1;
--
UPDATE orders
SET quantity = 5
WHERE id = 1;
--
SELECT * FROM products WHERE id = 1;
--
DELETE FROM orders WHERE id = 1;
--
SELECT * FROM products WHERE id = 1;
