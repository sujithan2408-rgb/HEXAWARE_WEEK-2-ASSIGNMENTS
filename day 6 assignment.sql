CREATE DATABASE telecom_billing;
USE telecom_billing;
SELECT DATABASE();
CREATE TABLE plans (
    plan_id INT AUTO_INCREMENT PRIMARY KEY,
    plan_name VARCHAR(100) NOT NULL UNIQUE,
    monthly_fee DECIMAL(10,2) NOT NULL,
    data_limit_gb DECIMAL(10,2) NOT NULL
);
CREATE TABLE subscribers (
    subscriber_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    circle VARCHAR(50) NOT NULL,
    plan_id INT NOT NULL,

    FOREIGN KEY (plan_id)
    REFERENCES plans(plan_id)
);
CREATE TABLE call_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    call_minutes INT DEFAULT 0,
    data_used_gb DECIMAL(10,2) DEFAULT 0,
    usage_date DATE NOT NULL,

    FOREIGN KEY (subscriber_id)
    REFERENCES subscribers(subscriber_id)
);
CREATE TABLE invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    invoice_date DATE NOT NULL,
    due_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) DEFAULT 'Unpaid',

    FOREIGN KEY (subscriber_id)
    REFERENCES subscribers(subscriber_id)
);
INSERT INTO plans
(plan_name, monthly_fee, data_limit_gb)
VALUES
('Basic', 199.00, 2.00),
('Standard', 399.00, 5.00),
('Premium', 599.00, 10.00),
('Unlimited', 999.00, 30.00),
('Family', 799.00, 20.00);
INSERT INTO subscribers
(subscriber_name, phone_number, circle, plan_id)
VALUES
('Arun', '9876500001', 'Chennai', 1),
('Priya', '9876500002', 'Mumbai', 2),
('Karthik', '9876500003', 'Chennai', 3),
('Divya', '9876500004', 'Bangalore', 4),
('Rahul', '9876500005', 'Hyderabad', 2),
('Meena', '9876500006', 'Mumbai', 5),
('Vijay', '9876500007', 'Chennai', 1),
('Sneha', '9876500008', 'Bangalore', 3),
('Ajay', '9876500009', 'Hyderabad', 4),
('Nisha', '9876500010', 'Delhi', 5);
INSERT INTO call_records
(subscriber_id, call_minutes, data_used_gb, usage_date)
VALUES
(1, 120, 1.50, '2026-11-01'),
(1, 90, 1.00, '2026-11-10'),
(2, 200, 3.00, '2026-11-05'),
(2, 150, 2.50, '2026-11-15'),
(3, 300, 6.00, '2026-11-08'),
(3, 180, 5.00, '2026-11-18'),
(4, 250, 12.00, '2026-11-12'),
(5, 100, 2.00, '2026-11-14'),
(5, 80, 1.50, '2026-11-20'),
(6, 160, 8.00, '2026-11-16'),
(7, 60, 1.00, '2026-11-17'),
(7, 70, 1.50, '2026-11-22'),
(8, 220, 6.00, '2026-11-19'),
(9, 400, 35.00, '2026-11-21');
INSERT INTO invoices
(subscriber_id, invoice_date, due_date, amount, payment_status)
VALUES
(1, '2026-11-01', '2026-11-15', 199.00, 'Paid'),
(2, '2026-11-02', '2026-11-16', 399.00, 'Unpaid'),
(3, '2026-11-03', '2026-11-17', 599.00, 'Paid'),
(4, '2026-11-04', '2026-11-18', 999.00, 'Unpaid'),
(5, '2026-11-05', '2026-11-19', 399.00, 'Paid'),
(6, '2026-12-01', '2026-12-15', 799.00, 'Unpaid'),
(7, '2026-12-02', '2026-12-16', 199.00, 'Paid'),
(8, '2026-12-03', '2026-12-17', 599.00, 'Unpaid'),
(9, '2026-12-04', '2026-12-18', 999.00, 'Unpaid'),
(10, '2026-12-05', '2026-12-19', 799.00, 'Paid');
-- Total call minutes per plan
SELECT
    p.plan_name,
    SUM(cr.call_minutes) AS total_call_minutes
FROM plans p
JOIN subscribers s
    ON p.plan_id = s.plan_id
JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY p.plan_id, p.plan_name;
-- subscribers exceeding their data limit
SELECT
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb,
    SUM(cr.data_used_gb) AS total_data_used
FROM subscribers s
JOIN plans p
    ON s.plan_id = p.plan_id
JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb
  HAVING SUM(cr.data_used_gb) > p.data_limit_gb;
-- Month-wise revenue
SELECT
    DATE_FORMAT(invoice_date, '%Y-%m') AS billing_month,
    SUM(amount) AS total_revenue
FROM invoices
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY billing_month;
-- Invoices overdue by more than 15 days
SELECT
    invoice_id,
    subscriber_id,
    invoice_date,
    due_date,
    amount,
    payment_status,
    DATEDIFF(CURDATE(), due_date) AS overdue_days
FROM invoices
WHERE payment_status = 'Unpaid'
AND DATEDIFF(CURDATE(), due_date) > 15;
-- Subscribers with no usage
SELECT
    s.subscriber_id,
    s.subscriber_name,
    s.phone_number,
    s.circle
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
WHERE cr.record_id IS NULL;
-- Calculate ARPU by circle
SELECT
    s.circle,
    ROUND(SUM(i.amount) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM subscribers s
JOIN invoices i
    ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle
ORDER BY s.circle;
-- Plan popularity 
SELECT
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s
    ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC;
-- Top 10 data consumers
SELECT
    s.subscriber_id,
    s.subscriber_name,
    COALESCE(SUM(cr.data_used_gb), 0) AS total_data_used_gb
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name
ORDER BY
    total_data_used_gb DESC,
    s.subscriber_id;
    -- Format invoice numbers and calculate due-date status
    SELECT
    invoice_id,
    CONCAT(
        'INV-',
        DATE_FORMAT(invoice_date, '%Y%m'),
        '-',
        LPAD(invoice_id, 4, '0')
    ) AS formatted_invoice_no,

    DATE_FORMAT(invoice_date, '%d-%b-%Y') AS invoice_date,
    DATE_FORMAT(due_date, '%d-%b-%Y') AS due_date,

    CASE
        WHEN payment_status = 'Paid' THEN 'Paid'
        WHEN due_date < CURDATE() THEN
            CONCAT('Overdue by ', DATEDIFF(CURDATE(), due_date), ' days')
        WHEN due_date = CURDATE() THEN 'Due today'
        ELSE
            CONCAT('Due in ', DATEDIFF(due_date, CURDATE()), ' days')
    END AS due_date_status

FROM invoices;
-- Demonstrate the effect of NULL on SUM() and AVG().
SELECT
    s.subscriber_name,
    SUM(cr.data_used_gb) AS total_data,
    AVG(cr.data_used_gb) AS average_data
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name;
    -- ifnull() and coalesce()
    SELECT
    s.subscriber_name,
    IFNULL(SUM(cr.data_used_gb), 0) AS total_data,
    COALESCE(AVG(cr.data_used_gb), 0) AS average_data
FROM subscribers s
LEFT JOIN call_records cr
    ON s.subscriber_id = cr.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name;
    -- Revenue per plan and circle
    -- Display the total revenue generated by each plan in each telecom circle.
    SELECT
    p.plan_name,
    s.circle,
    SUM(i.amount) AS total_revenue
FROM invoices i
JOIN subscribers s
    ON i.subscriber_id = s.subscriber_id
JOIN plans p
    ON s.plan_id = p.plan_id
GROUP BY
    p.plan_id,
    p.plan_name,
    s.circle
ORDER BY
    p.plan_name,
    s.circle;