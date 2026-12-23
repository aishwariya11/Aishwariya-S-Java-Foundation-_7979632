USE hospital_db;

INSERT INTO department (dept_name) VALUES
('Cardiology'),
('Neurology'),
('Orthopedics'),
('Pediatrics'),
('Dermatology'),
('ENT'),
('Ophthalmology'),
('Oncology'),
('Nephrology'),
('General');

INSERT INTO doctor (doctor_name, phone, dept_id) VALUES
('Dr. Anand','9100000001',1),
('Dr. Bala','9100000002',2),
('Dr. Chitra','9100000003',3),
('Dr. Dinesh','9100000004',4),
('Dr. Esha','9100000005',5),
('Dr. Farhan','9100000006',6),
('Dr. Geetha','9100000007',7),
('Dr. Hari','9100000008',8),
('Dr. Indira','9100000009',9),
('Dr. Jagan','9100000010',10);

INSERT INTO patient (patient_name, phone, address) VALUES
('Kavin','9200000001','Coimbatore'),
('Latha','9200000002','Chennai'),
('Mohan','9200000003','Madurai'),
('Nisha','9200000004','Salem'),
('Om','9200000005','Trichy'),
('Pooja','9200000006','Erode'),
('Rahul','9200000007','Tiruppur'),
('Sneha','9200000008','Vellore'),
('Tarun','9200000009','Ooty'),
('Uma','9200000010','Karur');

INSERT INTO visit (patient_id, doctor_id, visit_date, diagnosis, prescription) VALUES
(1,1,'2026-10-05','Hypertension','Amlodipine'),
(2,2,'2026-10-18','Migraine','Pain relief tablet'),
(3,3,'2026-11-02','Knee pain','Physiotherapy'),
(4,4,'2026-11-09','Viral fever','Paracetamol'),
(5,5,'2026-11-15','Skin allergy','Antihistamine'),
(6,6,'2026-11-21','Sinusitis','Nasal spray'),
(7,7,'2026-11-28','Dry eyes','Eye drops'),
(8,8,'2026-12-01','Follow-up screening','Scan advised'),
(9,9,'2026-12-10','Kidney stone','Plenty of fluids'),
(10,10,'2026-12-18','Common cold','Rest and fluids');

INSERT INTO billing (visit_id, bill_amount) VALUES
(1,1200),
(2,1800),
(3,900),
(4,500),
(5,700),
(6,850),
(7,600),
(8,3500),
(9,2200),
(10,300);

SELECT * FROM department;
SELECT * FROM doctor;
SELECT * FROM patient;
SELECT * FROM visit;
SELECT * FROM billing;
