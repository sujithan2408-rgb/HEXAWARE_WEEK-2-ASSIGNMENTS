CREATE DATABASE bank_transfer;
USE bank_transfer;
CREATE TABLE accounts (
    account_id INT PRIMARY KEY,
    account_holder VARCHAR(100) NOT NULL,
    balance DECIMAL(12,2) NOT NULL,
    account_status VARCHAR(20) NOT NULL
);
INSERT INTO accounts
(account_id, account_holder, balance, account_status)
VALUES
(101, 'Arun', 10000.00, 'ACTIVE'),
(102, 'Priya', 5000.00, 'ACTIVE'),
(103, 'Karthik', 3000.00, 'INACTIVE'),
(104, 'Divya', 8000.00, 'ACTIVE');
CREATE TABLE transactions (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    from_account INT NOT NULL,
    to_account INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transaction_type VARCHAR(30),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (from_account) REFERENCES accounts(account_id),
    FOREIGN KEY (to_account) REFERENCES accounts(account_id)
);
SELECT * FROM accounts;
START TRANSACTION;
SELECT account_id, account_holder, balance, account_status
FROM accounts
WHERE account_id IN (101, 102)
FOR UPDATE;
UPDATE accounts
SET balance = balance - 1000
WHERE account_id = 101
AND account_status = 'ACTIVE'
AND balance >= 1000;
UPDATE accounts
SET balance = balance + 1000
WHERE account_id = 102
AND account_status = 'ACTIVE';
INSERT INTO transactions
(from_account, to_account, amount, transaction_type)
VALUES
(101, 102, 1000, 'TRANSFER');
COMMIT;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id IN (101, 102);
-- Check the current balances
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id IN (101, 102);
START TRANSACTION;
-- Perform the debit
UPDATE accounts
SET balance = balance - 2000
WHERE account_id = 101
AND account_status = 'ACTIVE'
AND balance >= 2000;
UPDATE accounts
SET balance = balance + 2000
WHERE account_id = 999;
-- duplicate key error
INSERT INTO transactions
(transaction_id, from_account, to_account, amount, transaction_type)
VALUES
(1, 101, 102, 2000, 'TRANSFER');
ROLLBACK;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id IN (101, 102);
START TRANSACTION;
CREATE TABLE transfer_fees (
    fee_id INT AUTO_INCREMENT PRIMARY KEY,
    transaction_id INT,
    fee_amount DECIMAL(10,2),
    fee_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
START TRANSACTION;
SELECT account_id, account_holder, balance, account_status
FROM accounts
WHERE account_id IN (101, 102)
FOR UPDATE;
UPDATE accounts
SET balance = balance - 500
WHERE account_id = 101
AND account_status = 'ACTIVE'
AND balance >= 500;
UPDATE accounts
SET balance = balance + 500
WHERE account_id = 102
AND account_status = 'ACTIVE';
INSERT INTO transactions
(from_account, to_account, amount, transaction_type)
VALUES
(101, 102, 500, 'TRANSFER');
SAVEPOINT before_fee;
INSERT INTO transfer_fees
(transaction_id, fee_amount)
VALUES
(2, 50);
ROLLBACK TO SAVEPOINT before_fee;
COMMIT;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id IN (101, 102);
SELECT * FROM transfer_fees;
-- Monthly Statement using CTE and Window Functions.
SELECT * FROM transactions;
WITH monthly_transactions AS (
    SELECT
        transaction_id,
        transaction_date,
        transaction_type,
        -amount AS transaction_amount,
        10000.00 AS opening_balance
    FROM transactions
    WHERE from_account = 101
      AND MONTH(transaction_date) = MONTH(CURDATE())
      AND YEAR(transaction_date) = YEAR(CURDATE())

    UNION ALL

    SELECT
        transaction_id,
        transaction_date,
        transaction_type,
        amount AS transaction_amount,
        10000.00 AS opening_balance
    FROM transactions
    WHERE to_account = 101
      AND MONTH(transaction_date) = MONTH(CURDATE())
      AND YEAR(transaction_date) = YEAR(CURDATE())
),
running_statement AS (
    SELECT *,
        opening_balance +
        SUM(transaction_amount) OVER (
            ORDER BY transaction_date, transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS balance_after
    FROM monthly_transactions
)
SELECT
    ROW_NUMBER() OVER (
        ORDER BY transaction_date, transaction_id
    ) AS row_num,
    transaction_id,
    transaction_type,
    transaction_amount,
    COALESCE(
        LAG(balance_after) OVER (
            ORDER BY transaction_date, transaction_id
        ),
        opening_balance
    ) AS previous_balance,
    balance_after
FROM running_statement
ORDER BY transaction_date, transaction_id;
SELECT @@autocommit;
UPDATE accounts
SET balance = balance + 100
WHERE account_id = 104;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT balance
FROM accounts
WHERE account_id = 104;
SELECT @@transaction_isolation;
COMMIT;
START TRANSACTION;
SELECT balance
FROM accounts
WHERE account_id = 104;
SELECT balance
FROM accounts
WHERE account_id = 104;
SELECT CONNECTION_ID();