CREATE DATABASE bank_credit;
USE bank_credit;
CREATE TABLE branches (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    branch_code VARCHAR(20) UNIQUE NOT NULL
);
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,
    city VARCHAR(50) NOT NULL
);
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    loan_amount DECIMAL(12,2) NOT NULL,
    total_installments INT NOT NULL,
    installment_amount DECIMAL(10,2) NOT NULL,
    loan_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);
CREATE TABLE repayments (
    repayment_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    installment_no INT NOT NULL,
    due_date DATE NOT NULL,
    paid_date DATE,
    amount_paid DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    UNIQUE (loan_id, installment_no)
);
CREATE TABLE guarantors (
    guarantor_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    customer_id INT NOT NULL,
    relationship VARCHAR(50),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
INSERT INTO branches
(branch_name, city, branch_code)
VALUES
('Chennai Central', 'Chennai', 'CHN001'),
('Chennai South', 'Chennai', 'CHN002'),
('Mumbai Main', 'Mumbai', 'MUM001'),
('Bangalore City', 'Bangalore', 'BLR001'),
('Delhi Central', 'Delhi', 'DEL001');
INSERT INTO customers
(customer_name, phone_number, city)
VALUES
('Asha', '9876501001', 'Chennai'),
('Bala', '9876501002', 'Chennai'),
('Charan', '9876501003', 'Mumbai'),
('Deepa', '9876501004', 'Bangalore'),
('Eshan', '9876501005', 'Mumbai'),
('Farah', '9876501006', 'Delhi'),
('Gokul', '9876501007', 'Chennai'),
('Hari', '9876501008', 'Bangalore'),
('Isha', '9876501009', 'Mumbai'),
('Jeeva', '9876501010', 'Delhi');
INSERT INTO loans
(customer_id, branch_id, loan_amount,
 total_installments, installment_amount, loan_date)
VALUES
(1, 1, 500000, 12, 50000, '2026-01-10'),
(2, 1, 300000, 10, 30000, '2026-02-15'),
(1, 2, 200000, 8, 25000, '2026-03-05'),
(3, 3, 800000, 16, 50000, '2026-01-20'),
(4, 4, 600000, 12, 50000, '2026-02-10'),
(5, 3, 150000, 6, 25000, '2026-04-01'),
(6, 4, 400000, 10, 40000, '2026-03-15'),
(7, 2, 100000, 5, 20000, '2026-05-01'),
(8, 1, 700000, 14, 50000, '2026-02-20'),
(9, 3, 250000, 10, 25000, '2026-04-10');
INSERT INTO guarantors
(loan_id, customer_id, relationship)
VALUES
(1, 2, 'Friend'),
(2, 1, 'Friend'),
(3, 3, 'Relative'),
(4, 5, 'Sibling'),
(5, 6, 'Friend'),
(6, 4, 'Relative'),
(7, 8, 'Friend'),
(8, 9, 'Sibling');
INSERT INTO repayments
(loan_id, installment_no, due_date, paid_date, amount_paid)
VALUES
(1, 1, '2026-07-10', NULL, 0),
(1, 2, '2026-08-10', NULL, 0),
(1, 3, '2026-09-10', NULL, 0),
(1, 4, '2026-10-10', NULL, 0),
(2, 1, '2026-10-15', '2026-10-14', 30000),
(2, 2, '2026-11-15', '2026-11-14', 30000),
(2, 3, '2026-12-15', '2026-12-14', 30000),
(3, 1, '2026-06-05', '2026-06-04', 25000),
(3, 2, '2026-07-05', NULL, 0),
(3, 3, '2026-08-05', NULL, 0),
(4, 1, '2026-10-20', '2026-10-18', 50000),
(4, 2, '2026-11-20', '2026-11-19', 50000),
(5, 1, '2026-10-10', NULL, 0),
(5, 2, '2026-11-10', NULL, 0),
(6, 1, '2026-12-01', '2026-11-30', 25000),
(7, 1, '2026-07-15', '2026-07-14', 40000),
(9, 1, '2026-12-10', '2026-12-09', 50000);
-- Find loans overdue by more than three instalments
SELECT
    l.loan_id,
    c.customer_name,
    COUNT(r.repayment_id) AS overdue_installments
FROM loans l
JOIN customers c
    ON l.customer_id = c.customer_id
JOIN repayments r
    ON l.loan_id = r.loan_id
WHERE r.paid_date IS NULL
AND r.due_date < CURDATE()
GROUP BY l.loan_id, c.customer_name
HAVING COUNT(r.repayment_id) > 3;
-- Find customers who have loans in more than one branch
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT l.branch_id) AS total_branches
FROM customers c
JOIN loans l
    ON c.customer_id = l.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;
-- Find guarantors who are also borrowers (Self Join)
SELECT DISTINCT
    c.customer_id,
    c.customer_name
FROM customers c
JOIN loans l
    ON c.customer_id = l.customer_id
JOIN guarantors g
    ON c.customer_id = g.customer_id;
-- Find branches with no loans
SELECT
    b.branch_id,
    b.branch_name,
    b.city
FROM branches b
LEFT JOIN loans l
    ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;
-- Find the total loan amount for each customer
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(l.loan_id) AS total_loans,
    SUM(l.loan_amount) AS total_loan_amount
FROM customers c
JOIN loans l
    ON c.customer_id = l.customer_id
GROUP BY
    c.customer_id,
    c.customer_name
ORDER BY total_loan_amount DESC;
-- Find branches with their total loan amount
SELECT
    b.branch_id,
    b.branch_name,
    COUNT(l.loan_id) AS total_loans,
    COALESCE(SUM(l.loan_amount), 0) AS total_loan_amount
FROM branches b
LEFT JOIN loans l
    ON b.branch_id = l.branch_id
GROUP BY
    b.branch_id,
    b.branch_name
ORDER BY total_loan_amount DESC;
-- Find loans with no repayment records
SELECT
    l.loan_id,
    c.customer_name,
    l.loan_amount
FROM loans l
JOIN customers c
    ON l.customer_id = c.customer_id
LEFT JOIN repayments r
    ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;
-- Find customers whose loan amount is greater than the average loan amount
SELECT
    c.customer_id,
    c.customer_name,
    l.loan_amount
FROM customers c
JOIN loans l
    ON c.customer_id = l.customer_id
WHERE l.loan_amount > (
    SELECT AVG(loan_amount)
    FROM loans
);
-- Find customers whose total loan exposure exceeds their branch average
SELECT
    c.customer_id,
    c.customer_name,
    l.branch_id,
    SUM(l.loan_amount) AS total_loan_exposure
FROM customers c
JOIN loans l
    ON c.customer_id = l.customer_id
GROUP BY
    c.customer_id,
    c.customer_name,
    l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(customer_total)
    FROM (
        SELECT SUM(l2.loan_amount) AS customer_total
        FROM loans l2
        WHERE l2.branch_id = l.branch_id
        GROUP BY l2.customer_id
    ) AS branch_customers
);
-- Find customers with loans but no repayment in the last 60 days
SELECT
    c.customer_id,
    c.customer_name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM loans l
    JOIN repayments r
        ON l.loan_id = r.loan_id
    WHERE l.customer_id = c.customer_id
    AND r.paid_date >= DATE_SUB(CURDATE(), INTERVAL 60 DAY)
    AND r.paid_date <= CURDATE()
);
-- Nested Subquery: Find branches whose highest loan is greater than 
-- the average of all branch maximums
SELECT
    b.branch_id,
    b.branch_name,
    MAX(l.loan_amount) AS highest_loan
FROM branches b
JOIN loans l
    ON b.branch_id = l.branch_id
GROUP BY
    b.branch_id,
    b.branch_name
HAVING MAX(l.loan_amount) > (
    SELECT AVG(branch_maximum)
    FROM (
        SELECT MAX(loan_amount) AS branch_maximum
        FROM loans
        GROUP BY branch_id
    ) AS branch_averages
);