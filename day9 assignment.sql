USE bank_transfer;
SELECT @@autocommit;
UPDATE accounts
SET balance = balance + 100
WHERE account_id = 104;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
SET autocommit = 0;
UPDATE accounts
SET balance = balance + 100
WHERE account_id = 104;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
rollback;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
SELECT account_id, balance
FROM accounts
WHERE account_id = 104;
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
COMMIT;
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
SELECT account_id, account_holder, balance
FROM accounts
WHERE account_id = 104;
commit;
SELECT @@transaction_isolation;
