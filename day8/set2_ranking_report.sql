-- =====================================================================
-- ranking_report.sql : run after booking_transaction.sql
-- =====================================================================
USE airlinedb;

-- TASK 3 : Rank passengers by fare within each flight
SELECT f.flight_no,
       p.passenger_name,
       b.fare,
       RANK()       OVER (PARTITION BY b.flight_id ORDER BY b.fare DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY b.flight_id ORDER BY b.fare DESC) AS fare_dense_rank
  FROM bookings b
  JOIN flights f    ON f.flight_id = b.flight_id
  JOIN passengers p ON p.passenger_id = b.passenger_id
 ORDER BY f.flight_no, b.fare DESC, b.booking_id;

-- Difference with tied fares:
--   RANK gives tied rows the same number and then SKIPS numbers (1,2,2,2,5).
--   DENSE_RANK gives tied rows the same number with NO gap (1,2,2,2,3).

-- TASK 4 : Same report as a CTE, with a running revenue total per flight
WITH fare_report AS (
    SELECT b.booking_id, b.flight_id, f.flight_no, p.passenger_name, b.fare
      FROM bookings b
      JOIN flights f    ON f.flight_id = b.flight_id
      JOIN passengers p ON p.passenger_id = b.passenger_id
)
SELECT flight_no,
       passenger_name,
       fare,
       RANK()       OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_rank,
       DENSE_RANK() OVER (PARTITION BY flight_id ORDER BY fare DESC) AS fare_dense_rank,
       -- booking_id breaks ties, so the total grows one passenger at a time
       SUM(fare)    OVER (PARTITION BY flight_id
                          ORDER BY fare DESC, booking_id
                          ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_revenue
  FROM fare_report
 ORDER BY flight_no, fare DESC, booking_id;

-- TASK 5 : Passengers paying more than the average fare of their own flight
SELECT f.flight_no,
       p.passenger_name,
       b.fare,
       (SELECT ROUND(AVG(x.fare), 2)
          FROM bookings x
         WHERE x.flight_id = b.flight_id) AS flight_average
  FROM bookings b
  JOIN flights f    ON f.flight_id = b.flight_id
  JOIN passengers p ON p.passenger_id = b.passenger_id
 WHERE b.fare > (SELECT AVG(x.fare)
                   FROM bookings x
                  WHERE x.flight_id = b.flight_id)    -- correlated to outer row
 ORDER BY f.flight_no, b.fare DESC, b.booking_id;
