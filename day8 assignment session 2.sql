-- Set READ COMMITTED isolation level
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT balance
FROM accounts
WHERE account_id = 104;
-- Update Divya's balance in Session 2
UPDATE accounts
SET balance = balance + 500
WHERE account_id = 104;
SELECT balance
FROM accounts
WHERE account_id = 104;
COMMIT;
UPDATE accounts
SET balance = balance + 500
WHERE account_id = 104;
SELECT balance
FROM accounts
WHERE account_id = 104;
UPDATE accounts
SET balance = balance + 500
WHERE account_id = 104;
SELECT CONNECTION_ID();