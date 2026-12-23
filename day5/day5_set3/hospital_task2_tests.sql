-- Run ONE statement at a time. The first three are meant to fail.
USE hospital_db;

-- Negative bill (error 3819)
UPDATE billing SET bill_amount = -100 WHERE bill_id = 1;

-- Future visit date (error 1644)
INSERT INTO visit (patient_id, doctor_id, visit_date, diagnosis)
VALUES (1, 1, '2035-01-01', 'Test');

-- Date too old (error 3819)
INSERT INTO visit (patient_id, doctor_id, visit_date, diagnosis)
VALUES (1, 1, '1990-01-01', 'Test');

-- Default status is OPEN
SELECT visit_id, visit_date, status FROM visit;
