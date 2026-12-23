USE hospital_db;

-- INSERT
INSERT INTO patient (patient_name, phone, address) VALUES ('Vimal', '9200000011', 'Pollachi');
SELECT * FROM patient WHERE phone = '9200000011';

-- UPDATE
UPDATE patient SET address = 'Mettupalayam' WHERE phone = '9200000011';
SELECT * FROM patient WHERE phone = '9200000011';

-- DELETE
DELETE FROM patient WHERE phone = '9200000011';
SELECT * FROM patient WHERE phone = '9200000011';

-- Patients who visited in November 2026
SELECT p.patient_name, v.visit_date, v.diagnosis
FROM visit v JOIN patient p ON v.patient_id = p.patient_id
WHERE v.visit_date >= '2026-11-01' AND v.visit_date < '2026-12-01'
ORDER BY v.visit_date;

-- Doctors by department
SELECT d.dept_name, r.doctor_name
FROM doctor r JOIN department d ON r.dept_id = d.dept_id
ORDER BY d.dept_name, r.doctor_name;

-- Doctors in one department
SELECT r.doctor_name
FROM doctor r JOIN department d ON r.dept_id = d.dept_id
WHERE d.dept_name = 'Cardiology';
