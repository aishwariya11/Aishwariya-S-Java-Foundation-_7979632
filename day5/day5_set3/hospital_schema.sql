-- Warning: this deletes any existing database named hospital_db
DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE department (
  dept_id   INT AUTO_INCREMENT PRIMARY KEY,
  dept_name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE doctor (
  doctor_id   INT AUTO_INCREMENT PRIMARY KEY,
  doctor_name VARCHAR(80) NOT NULL,
  phone       VARCHAR(15) NOT NULL UNIQUE,
  dept_id     INT NOT NULL,
  FOREIGN KEY (dept_id) REFERENCES department(dept_id)
) ENGINE=InnoDB;

CREATE TABLE patient (
  patient_id   INT AUTO_INCREMENT PRIMARY KEY,
  patient_name VARCHAR(80) NOT NULL,
  phone        VARCHAR(15) NOT NULL UNIQUE,
  address      VARCHAR(150) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE visit (
  visit_id     INT AUTO_INCREMENT PRIMARY KEY,
  patient_id   INT NOT NULL,
  doctor_id    INT NOT NULL,
  visit_date   DATE NOT NULL,
  diagnosis    VARCHAR(100) NOT NULL,
  prescription VARCHAR(150),
  status       VARCHAR(10) NOT NULL DEFAULT 'OPEN',
  CONSTRAINT chk_visit_date CHECK (visit_date BETWEEN '2020-01-01' AND '2035-12-31'),
  CONSTRAINT chk_status CHECK (status IN ('OPEN','CLOSED')),
  FOREIGN KEY (patient_id) REFERENCES patient(patient_id),
  FOREIGN KEY (doctor_id) REFERENCES doctor(doctor_id)
) ENGINE=InnoDB;

CREATE TABLE billing (
  bill_id     INT AUTO_INCREMENT PRIMARY KEY,
  visit_id    INT NOT NULL UNIQUE,
  bill_amount DECIMAL(10,2) NOT NULL,
  CONSTRAINT chk_bill CHECK (bill_amount >= 0),
  FOREIGN KEY (visit_id) REFERENCES visit(visit_id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- A CHECK cannot use today's date, so triggers block future visits
DELIMITER //
CREATE TRIGGER trg_visit_insert BEFORE INSERT ON visit
FOR EACH ROW
BEGIN
  IF NEW.visit_date > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Visit date cannot be in the future';
  END IF;
END //
CREATE TRIGGER trg_visit_update BEFORE UPDATE ON visit
FOR EACH ROW
BEGIN
  IF NEW.visit_date > CURDATE() THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Visit date cannot be in the future';
  END IF;
END //
DELIMITER ;

SHOW TABLES;
