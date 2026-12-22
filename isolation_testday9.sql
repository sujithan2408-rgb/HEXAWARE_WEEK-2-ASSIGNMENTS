-- Add the Autocommit queries
USE bank_transfer;

-- 1. Check autocommit
SELECT @@autocommit;

-- 2. Enable autocommit
SET autocommit = 1;

-- 3. Update account with autocommit ON
UPDATE accounts
SET balance = balance + 100
WHERE account_id = 104;

-- 4. Verify the balance
SELECT * FROM accounts WHERE account_id = 104;

-- 5. Disable autocommit
SET autocommit = 0;

-- 6. Update account with autocommit OFF
UPDATE accounts
SET balance = balance + 100
WHERE account_id = 104;

-- 7. Verify the pending update
SELECT * FROM accounts WHERE account_id = 104;

-- 8. Rollback the pending update
ROLLBACK;

-- 9. Verify rollback
SELECT * FROM accounts WHERE account_id = 104;
-- Add READ COMMITTED queries
-- 10. READ COMMITTED isolation level
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;

COMMIT;
-- Add REPEATABLE READ queries
-- 11. REPEATABLE READ isolation level
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;

START TRANSACTION;

-- First read
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;

-- Second read
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;

COMMIT;

-- Verify isolation level
SELECT @@transaction_isolation;


