-- create database `gsss`;
use gsss;
-- CREATE TABLE products (
--   id INT AUTO_INCREMENT PRIMARY KEY,
--   details JSON
-- );
-- INSERT INTO products(details) VALUES
-- ('{"name":"Laptop","price":75000,"specs":{"ram":"16GB","storage":"512GB"}}'),
-- ('{"name":"Phone","price":30000,"specs":{"ram":"8GB","storage":"128GB"}}');
-- fetch RAM alone
-- SELECT JSON_EXTRACT(details, '$.specs.ram') AS RAM FROM products;
-- fetch by name of the product
-- SELECT *
-- FROM products
-- WHERE JSON_UNQUOTE(JSON_EXTRACT(details, '$.name')) LIKE 'L%';
-- fetch by price between range
-- SELECT *
-- FROM products
-- WHERE CAST(JSON_EXTRACT(details, '$.price') AS UNSIGNED) 
--       BETWEEN 20000 AND 80000;
-- fetch by RAM between range
-- SELECT *
-- FROM products
-- WHERE CAST(REPLACE(JSON_UNQUOTE(JSON_EXTRACT(details, '$.specs.ram')), 'GB', '') AS UNSIGNED) 
--       BETWEEN 8 AND 16;
-- fetch by all three filters at same time
-- Example: name starts with 'L', price between 20000 and 80000, RAM between 8 and 16 GB
-- SELECT *
-- FROM products
-- WHERE JSON_UNQUOTE(JSON_EXTRACT(details, '$.name')) LIKE 'L%'
--   AND CAST(JSON_EXTRACT(details, '$.price') AS UNSIGNED) BETWEEN 20000 AND 80000
--   AND CAST(REPLACE(JSON_UNQUOTE(JSON_EXTRACT(details, '$.specs.ram')), 'GB', '') AS UNSIGNED)
--       BETWEEN 8 AND 16;



-- ACID
-- CREATE TABLE `accounts` (
--   `balance` double NOT NULL,
--   `id` bigint NOT NULL,
--   `holder` varchar(255) DEFAULT NULL,
--   PRIMARY KEY (`id`)
-- ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Create orders table
-- CREATE TABLE orders (
--     id INT PRIMARY KEY AUTO_INCREMENT,
--     product_id INT,
--     qty INT,
--     status VARCHAR(20)
-- );

-- -- Insert sample data
-- INSERT INTO orders (product_id, qty, status) VALUES
-- (101, 2, 'Confirmed'),
-- (102, 7, 'Confirmed');

-- CREATE TABLE merchants (
--   merchant_id INT PRIMARY KEY,
--   balance INT
-- );

-- INSERT INTO accounts VALUES ('1234', 1000);
-- INSERT INTO merchants VALUES (77, 500);

-- successful Automicity
-- START TRANSACTION;
-- UPDATE accounts SET balance = balance - 100 WHERE id = 1;
-- UPDATE accounts SET balance = balance + 100 WHERE id = 2;
-- -- If both succeed:
-- COMMIT;
-- -- If any fails:
-- ROLLBACK;

-- Failure Automicity
-- START TRANSACTION;
-- UPDATE accounts SET balance = balance - 500 WHERE id = 1;
-- UPDATE accounts SET balance = balance + 500 WHERE id = 2;
-- -- If any fails:
-- ROLLBACK;


-- ACID Saga Pattern
-- Hands-on steps:
-- Run Step 1 successfully.
-- Fail Step 2 intentionally.
-- Trigger Step 3 compensation.
-- Discuss how Saga restores eventual consistency.

-- step1
-- Deduct balance
-- START TRANSACTION;
-- UPDATE accounts SET balance=balance-500 WHERE id='2';
-- COMMIT;

-- step2
-- Credit merchant
-- START TRANSACTION;
-- UPDATE merchants SET balance=balance+500 WHERE merchant_id=77;
-- -- Simulate failure (wrong merchant_id)
-- ROLLBACK; -- but Payment already committed

-- -- step3
-- -- Undo Payment Service deduction
-- START TRANSACTION;
-- UPDATE accounts SET balance=balance+500 WHERE id='2';
-- COMMIT;

-- now we can combine/wrap all into procedure
-- DELIMITER $$

-- CREATE PROCEDURE process_payment_saga(
--     IN p_id VARCHAR(20),
--     IN merchantId INT,
--     IN amount INT
-- )
-- BEGIN
--     DECLARE rows_affected INT DEFAULT 0;

--     -- Step 1: Deduct from card
--     START TRANSACTION;
--     UPDATE accounts SET balance = balance - amount WHERE id = p_id;
--     COMMIT;
--     -- Step 2: Credit merchant
--     START TRANSACTION;
--     UPDATE merchants SET balance = balance + amount WHERE merchant_id = merchantId;
--     SET rows_affected = ROW_COUNT();

--     IF rows_affected = 0 THEN
--         -- Compensation: undo card deduction
--         ROLLBACK;
--         UPDATE accounts SET balance = balance + amount WHERE id = p_id;
--         COMMIT;
--         SELECT 'Merchant not found. Compensation applied.' AS message;
--     ELSE
--         COMMIT;
--         SELECT 'Payment processed successfully.' AS message;
--     END IF;
-- END$$
-- DELIMITER ;
-- merchant not dound
-- CALL process_payment_saga('2', 77, 500);
-- merchant found
-- CALL process_payment_saga('2', 1, 500);



-- Normal Forms
-- joins


-- Indexing
-- CREATE TABLE stock_trades (
--   trade_id INT PRIMARY KEY,
--   stock_symbol VARCHAR(10),
--   trade_date DATE,
--   trade_price DECIMAL(10,2),
--   trade_volume INT
-- );
-- INSERT INTO stock_trades VALUES (1,'AAPL','2026-05-01',175.50,100);
-- INSERT INTO stock_trades VALUES (2,'AAPL','2026-05-02',176.20,150);
-- INSERT INTO stock_trades VALUES (3,'MSFT','2026-05-02',310.00,200);
-- INSERT INTO stock_trades VALUES (4,'MSFT','2026-05-03',312.50,250);
-- INSERT INTO stock_trades VALUES (5,'GOOG','2026-05-03',2800.00,50);
-- CREATE INDEX idx_trade_date ON stock_trades (trade_date);
-- SELECT * FROM stock_trades
-- WHERE trade_date BETWEEN '2026-05-01' AND '2026-05-03';


-- Common Table Expressions
-- CREATE TABLE insurance_claims (
--   claim_id INT PRIMARY KEY,
--   policy_type VARCHAR(20),
--   claim_date DATE,
--   claim_amount DECIMAL(10,2)
-- );
-- INSERT INTO insurance_claims VALUES (101,'Health','2026-05-01',20000);
-- INSERT INTO insurance_claims VALUES (102,'Auto','2026-05-02',15000);
-- INSERT INTO insurance_claims VALUES (103,'Health','2026-05-03',30000);
-- INSERT INTO insurance_claims VALUES (104,'Life','2026-05-04',50000);

-- group by month/ monthly claims
-- WITH monthly_claims AS (
--   SELECT policy_type,
--          DATE_FORMAT(claim_date, '%Y-%m') AS month,
--          SUM(claim_amount) AS total_amount
--   FROM insurance_claims
--   GROUP BY policy_type, DATE_FORMAT(claim_date, '%Y-%m')
-- )
-- SELECT policy_type, month, total_amount
-- FROM monthly_claims
-- ORDER BY month;

-- -- Filter high claims
-- WITH monthly_claims AS (
--   SELECT policy_type,
--          DATE_FORMAT(claim_date, '%Y-%m') AS month,
--          SUM(claim_amount) AS total_amount
--   FROM insurance_claims
--   GROUP BY policy_type, DATE_FORMAT(claim_date, '%Y-%m')
-- )
-- SELECT * FROM monthly_claims WHERE total_amount > 20000;



-- Loan Repayments — Window Functions
-- CREATE TABLE loan_repayments (
--   repayment_id INT PRIMARY KEY,
--   loan_id INT,
--   repayment_date DATE,
--   repayment_amount DECIMAL(10,2)
-- );
-- INSERT INTO loan_repayments VALUES
-- (201,1,'2026-05-01',5000),
-- (202,1,'2026-05-05',3000),
-- (203,2,'2026-05-03',7000),
-- (204,2,'2026-05-06',2000),
-- (205,3,'2026-05-04',4000);

-- Running total per loan
-- SELECT loan_id, repayment_date, repayment_amount,
--        SUM(repayment_amount) OVER (
--          PARTITION BY loan_id ORDER BY repayment_date
--        ) AS running_total
-- FROM loan_repayments;

-- Rank loans by repayment
-- SELECT loan_id, SUM(repayment_amount) AS total_repaid,
--        RANK() OVER (ORDER BY SUM(repayment_amount) DESC) AS ranks
-- FROM loan_repayments
-- GROUP BY loan_id;

-- Dense rank comparison
-- SELECT loan_id, SUM(repayment_amount) AS total_repaid,
--        DENSE_RANK() OVER (ORDER BY SUM(repayment_amount) DESC) AS dense_ranks
-- FROM loan_repayments
-- GROUP BY loan_id;

