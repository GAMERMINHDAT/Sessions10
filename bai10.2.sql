CREATE DATABASE credit_limit_db;

CREATE SCHEMA sales_schema5;

-- Đặt schema mặc định
SET search_path TO sales_schema5;

CREATE TABLE customers (
                           id SERIAL PRIMARY KEY,
                           name VARCHAR(100) NOT NULL,
                           credit_limit NUMERIC(12,2) NOT NULL CHECK (credit_limit >= 0)
);

CREATE TABLE orders (
                        id SERIAL PRIMARY KEY,
                        customer_id INT NOT NULL,
                        order_amount NUMERIC(12,2) NOT NULL CHECK (order_amount > 0),

                        CONSTRAINT fk_orders_customer
                            FOREIGN KEY (customer_id)
                                REFERENCES customers(id)
                                ON DELETE CASCADE
);

--Viết Function check_credit_limit()
CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    total_orders NUMERIC(12,2);
    credit NUMERIC(12,2);
BEGIN
-- Lấy tổng đơn hàng hiện tại của khách hàng
    SELECT COALESCE(SUM(order_amount), 0)
    INTO total_orders
    FROM orders
    WHERE customer_id = NEW.customer_id;
-- Lấy hạn mức tín dụng
    SELECT credit_limit
    INTO credit
    FROM customers
    WHERE id = NEW.customer_id;

    -- Kiểm tra hạn mức
    IF total_orders + NEW.order_amount > credit THEN
        RAISE EXCEPTION
            'Vượt hạn mức tín dụng! Tổng hiện tại: %, Đơn mới: %, Hạn mức: %',
            total_orders, NEW.order_amount, credit;
    END IF;

    RETURN NEW;
END;
$$;

--Tạo Trigger trg_check_credit
CREATE TRIGGER trg_check_credit
    BEFORE INSERT
    ON orders
    FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();
--Chèn dữ liệu mẫu vào customers
INSERT INTO customers (id,name, credit_limit)
VALUES
    (1,'Nguyễn Văn A', 5000),
    (2,'Trần Thị B', 3000);

-- Đơn hàng 1 (hợp lệ)
INSERT INTO orders (customer_id, order_amount)
VALUES (1, 2000);

-- Đơn hàng 2 (vẫn hợp lệ)
INSERT INTO orders (customer_id, order_amount)
VALUES (1, 2500);
-- Đơn hàng vượt hạn mức
INSERT INTO orders (customer_id, order_amount)
VALUES (1, 1000);

SELECT * FROM orders WHERE customer_id = 1;