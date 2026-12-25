-- =====================================================================
-- booking_transaction.sql : Atomic seat booking (MySQL 8.0, InnoDB)
-- Run the whole file first. It drops and recreates "airlinedb".
-- =====================================================================
DROP DATABASE IF EXISTS airlinedb;
CREATE DATABASE airlinedb;
USE airlinedb;

CREATE TABLE flights (
    flight_id    INT          PRIMARY KEY,
    flight_no    VARCHAR(10)  NOT NULL UNIQUE,
    origin       VARCHAR(30)  NOT NULL,
    destination  VARCHAR(30)  NOT NULL
) ENGINE=InnoDB;

CREATE TABLE passengers (
    passenger_id    INT          PRIMARY KEY,
    passenger_name  VARCHAR(50)  NOT NULL
) ENGINE=InnoDB;

CREATE TABLE seats (
    flight_id  INT         NOT NULL,
    seat_no    VARCHAR(5)  NOT NULL,
    status     ENUM('AVAILABLE','BOOKED') NOT NULL DEFAULT 'AVAILABLE',
    PRIMARY KEY (flight_id, seat_no),
    FOREIGN KEY (flight_id) REFERENCES flights(flight_id)
) ENGINE=InnoDB;

CREATE TABLE bookings (
    booking_id    INT           AUTO_INCREMENT PRIMARY KEY,
    flight_id     INT           NOT NULL,
    seat_no       VARCHAR(5)    NOT NULL,
    passenger_id  INT           NOT NULL,
    fare          DECIMAL(10,2) NOT NULL CHECK (fare > 0),
    booked_at     DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uq_flight_seat (flight_id, seat_no),   -- second safety net
    FOREIGN KEY (flight_id, seat_no) REFERENCES seats(flight_id, seat_no),
    FOREIGN KEY (passenger_id) REFERENCES passengers(passenger_id)
) ENGINE=InnoDB;

INSERT INTO flights VALUES
    (1, 'AI101', 'Chennai', 'Delhi'),
    (2, 'AI202', 'Mumbai',  'Kolkata');

INSERT INTO passengers VALUES
    (1,'Asha'), (2,'Ravi'), (3,'Meena'), (4,'John'), (5,'Sara'),
    (6,'Neha'), (7,'Arjun'), (8,'Priya'),
    (9,'Kiran'), (10,'Latha'), (11,'Imran'), (12,'Divya');

INSERT INTO seats (flight_id, seat_no, status) VALUES
    (1,'10A','BOOKED'), (1,'10B','BOOKED'), (1,'11A','BOOKED'), (1,'11B','BOOKED'),
    (1,'11C','BOOKED'), (1,'12A','AVAILABLE'), (1,'12B','AVAILABLE'),
    (2,'1A','BOOKED'),  (2,'1B','BOOKED'),  (2,'2A','BOOKED'),  (2,'2B','BOOKED');

INSERT INTO bookings (flight_id, seat_no, passenger_id, fare) VALUES
    (1,'10A',1,6500), (1,'10B',2,5500), (1,'11A',3,5500),
    (1,'11B',4,4500), (1,'11C',5,4000),
    (2,'1A',9,8000),  (2,'1B',10,8000), (2,'2A',11,7000), (2,'2B',12,6000);

-- =====================================================================
-- TASK 1 : Booking transaction
-- =====================================================================
DELIMITER $$
CREATE PROCEDURE book_seat(
    IN p_flight    INT,
    IN p_seat      VARCHAR(5),
    IN p_passenger INT,
    IN p_fare      DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(10) DEFAULT NULL;
    DECLARE v_msg    VARCHAR(255);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        ROLLBACK;
        SELECT 'ROLLED BACK' AS result, v_msg AS reason;
    END;

    START TRANSACTION;

    -- Lock the seat row until COMMIT or ROLLBACK
    SELECT status INTO v_status
      FROM seats
     WHERE flight_id = p_flight AND seat_no = p_seat
       FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat not found';
    END IF;
    IF v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Seat already booked';
    END IF;

    INSERT INTO bookings (flight_id, seat_no, passenger_id, fare)
    VALUES (p_flight, p_seat, p_passenger, p_fare);

    UPDATE seats SET status = 'BOOKED'
     WHERE flight_id = p_flight AND seat_no = p_seat;

    COMMIT;
    SELECT 'COMMITTED' AS result,
           CONCAT('Seat ', p_seat, ' booked for passenger ', p_passenger) AS reason;
END$$
DELIMITER ;

CALL book_seat(1, '12A', 6, 5500);    -- succeeds
CALL book_seat(1, '12A', 7, 5000);    -- rejected: already booked

SELECT * FROM seats WHERE flight_id = 1 ORDER BY seat_no;
SELECT * FROM bookings WHERE flight_id = 1 ORDER BY booking_id;
