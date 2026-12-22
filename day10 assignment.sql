CREATE DATABASE hospital_triggers;
USE hospital_triggers;
CREATE TABLE wards (
    ward_id INT AUTO_INCREMENT PRIMARY KEY,
    ward_name VARCHAR(100) NOT NULL,
    capacity INT NOT NULL,
    occupied_beds INT DEFAULT 0
);
CREATE TABLE admissions (
    admission_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    ward_id INT NOT NULL,
    admission_date DATE NOT NULL,
    FOREIGN KEY (ward_id) REFERENCES wards(ward_id)
);
CREATE TABLE admission_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    admission_id INT NOT NULL,
    patient_name VARCHAR(100),
    ward_id INT,
    action_type VARCHAR(20) NOT NULL,
    action_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO wards
(ward_name, capacity, occupied_beds)
VALUES
('General Ward', 2, 0),
('ICU Ward', 3, 0),
('Emergency Ward', 1, 0);
DELIMITER //

CREATE TRIGGER before_admission_insert
BEFORE INSERT ON admissions
FOR EACH ROW
BEGIN
    DECLARE ward_capacity INT;
    DECLARE current_occupied INT;

    SELECT capacity, occupied_beds
    INTO ward_capacity, current_occupied
    FROM wards
    WHERE ward_id = NEW.ward_id
    FOR UPDATE;

    IF current_occupied >= ward_capacity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Admission rejected: Ward is full!';
    END IF;
END //

DELIMITER ;
DELIMITER //

CREATE TRIGGER after_admission_insert
AFTER INSERT ON admissions
FOR EACH ROW
BEGIN
    UPDATE wards
    SET occupied_beds = occupied_beds + 1
    WHERE ward_id = NEW.ward_id;

    INSERT INTO admission_audit
    (admission_id, patient_name, ward_id, action_type)
    VALUES
    (NEW.admission_id, NEW.patient_name, NEW.ward_id, 'INSERT');
END //

DELIMITER ;
DELIMITER //

CREATE TRIGGER after_admission_update
AFTER UPDATE ON admissions
FOR EACH ROW
BEGIN
    IF OLD.ward_id <> NEW.ward_id THEN
        UPDATE wards
        SET occupied_beds = occupied_beds - 1
        WHERE ward_id = OLD.ward_id;

        UPDATE wards
        SET occupied_beds = occupied_beds + 1
        WHERE ward_id = NEW.ward_id;
    END IF; 

    INSERT INTO admission_audit
    (admission_id, patient_name, ward_id, action_type)
    VALUES
    (NEW.admission_id, NEW.patient_name, NEW.ward_id, 'UPDATE');
END //

DELIMITER ;
DELIMITER //

CREATE TRIGGER after_admission_delete
AFTER DELETE ON admissions
FOR EACH ROW
BEGIN
    UPDATE wards
    SET occupied_beds = occupied_beds - 1
    WHERE ward_id = OLD.ward_id;

    INSERT INTO admission_audit
    (admission_id, patient_name, ward_id, action_type)
    VALUES
    (OLD.admission_id, OLD.patient_name, OLD.ward_id, 'DELETE');
END //

DELIMITER ;
SELECT * FROM wards;
INSERT INTO admissions
(patient_name, ward_id, admission_date)
VALUES
('Arun', 1, '2026-12-22');
INSERT INTO admissions
(patient_name, ward_id, admission_date)
VALUES
('Priya', 1, '2026-12-22');
SELECT ward_name, capacity, occupied_beds
FROM wards
WHERE ward_id = 1;
-- Try inserting a third patient -- error
INSERT INTO admissions
(patient_name, ward_id, admission_date)
VALUES
('Karthik', 1, '2026-12-22');
SELECT * FROM admission_audit;
UPDATE admissions
SET patient_name = 'Arun Kumar'
WHERE admission_id = 1;
DELETE FROM admissions
WHERE admission_id = 1;
SELECT ward_name, capacity, occupied_beds
FROM wards
WHERE ward_id = 1;
SELECT * FROM admission_audit
ORDER BY audit_id;
-- multi row insert testing -- error
INSERT INTO admissions
(patient_name, ward_id, admission_date)
VALUES
('Divya', 1, '2026-12-22'),
('Rahul', 1, '2026-12-22');
SELECT * FROM admissions;
SELECT ward_name, capacity, occupied_beds
FROM wards;

