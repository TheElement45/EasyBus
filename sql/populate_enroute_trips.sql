-- Non-destructive seed script for existing EasyBus MySQL databases
-- Run this in phpMyAdmin (SQL tab) to add more fleet buses, drivers, routes,
-- and live En Route trips without dropping tables or removing existing users/bookings.

USE easybus_db;

-- 1. Additional Drivers (safe to re-run)
INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum)
SELECT 'Farid', 'LIC-1004', '019-4455667' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM driver WHERE Driver_LicenseNum = 'LIC-1004');

INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum)
SELECT 'Suresh', 'LIC-1005', '017-6677889' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM driver WHERE Driver_LicenseNum = 'LIC-1005');

INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum)
SELECT 'Hafiz', 'LIC-1006', '014-3344556' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM driver WHERE Driver_LicenseNum = 'LIC-1006');

INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum)
SELECT 'Daniel Tan', 'LIC-1007', '018-7788990' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM driver WHERE Driver_LicenseNum = 'LIC-1007');

INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum)
SELECT 'Nadia', 'LIC-1008', '011-5566778' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM driver WHERE Driver_LicenseNum = 'LIC-1008');

-- 2. Additional 22-Seat VIP Buses (safe to re-run)
INSERT INTO bus (Bus_Number, Total_Seat)
SELECT 'WQA 7712', 22 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM bus WHERE Bus_Number = 'WQA 7712');

INSERT INTO bus (Bus_Number, Total_Seat)
SELECT 'JRT 4408', 22 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM bus WHERE Bus_Number = 'JRT 4408');

INSERT INTO bus (Bus_Number, Total_Seat)
SELECT 'PKN 8821', 22 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM bus WHERE Bus_Number = 'PKN 8821');

INSERT INTO bus (Bus_Number, Total_Seat)
SELECT 'MCG 3105', 22 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM bus WHERE Bus_Number = 'MCG 3105');

INSERT INTO bus (Bus_Number, Total_Seat)
SELECT 'BKL 6590', 22 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM bus WHERE Bus_Number = 'BKL 6590');

INSERT INTO bus (Bus_Number, Total_Seat)
SELECT 'CEH 2049', 22 FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM bus WHERE Bus_Number = 'CEH 2049');

-- 3. Populate 22 VIP Coach Seats for any newly added bus that has no seats yet
INSERT INTO seat (Seat_Number, Seat_Status, Bus_ID)
SELECT s.Seat_Number, 'Available', b.Bus_ID
FROM bus b
CROSS JOIN (
    SELECT '1A' AS Seat_Number UNION ALL SELECT '1B' UNION ALL SELECT '1C'
    UNION ALL SELECT '2A' UNION ALL SELECT '2B' UNION ALL SELECT '2C'
    UNION ALL SELECT '3A' UNION ALL SELECT '3B' UNION ALL SELECT '3C'
    UNION ALL SELECT '4A' UNION ALL SELECT '4B' UNION ALL SELECT '4C'
    UNION ALL SELECT '5A' UNION ALL SELECT '5B' UNION ALL SELECT '5C'
    UNION ALL SELECT '6A' UNION ALL SELECT '6B' UNION ALL SELECT '6C'
    UNION ALL SELECT '7A' UNION ALL SELECT '7B' UNION ALL SELECT '7C' UNION ALL SELECT '7D'
) s
WHERE b.Bus_Number IN ('WQA 7712', 'JRT 4408', 'PKN 8821', 'MCG 3105', 'BKL 6590', 'CEH 2049')
  AND NOT EXISTS (SELECT 1 FROM seat existing WHERE existing.Bus_ID = b.Bus_ID);

-- 4. Additional Routes (safe to re-run)
INSERT INTO route (Departure_City, Arrival_City, Estimate_Time)
SELECT 'Johor Bahru', 'Kuala Lumpur', '4 Hours' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE LOWER(Departure_City) = 'johor bahru' AND LOWER(Arrival_City) = 'kuala lumpur');

INSERT INTO route (Departure_City, Arrival_City, Estimate_Time)
SELECT 'Penang', 'Kuala Lumpur', '5 Hours' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE LOWER(Departure_City) = 'penang' AND LOWER(Arrival_City) = 'kuala lumpur');

INSERT INTO route (Departure_City, Arrival_City, Estimate_Time)
SELECT 'Kuala Lumpur', 'Melaka', '2 Hours' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE LOWER(Departure_City) = 'kuala lumpur' AND LOWER(Arrival_City) = 'melaka');

INSERT INTO route (Departure_City, Arrival_City, Estimate_Time)
SELECT 'Kuala Lumpur', 'Ipoh', '2h 30m' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE LOWER(Departure_City) = 'kuala lumpur' AND LOWER(Arrival_City) = 'ipoh');

INSERT INTO route (Departure_City, Arrival_City, Estimate_Time)
SELECT 'Kuala Lumpur', 'Kuantan', '3h 30m' FROM DUAL
WHERE NOT EXISTS (SELECT 1 FROM route WHERE LOWER(Departure_City) = 'kuala lumpur' AND LOWER(Arrival_City) = 'kuantan');

-- 5. Live En Route Trips (computed relative to NOW() so they are actively mid-journey)
INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT TIME(DATE_SUB(NOW(), INTERVAL 108 MINUTE)),
       TIME(DATE_ADD(NOW(), INTERVAL 132 MINUTE)),
       35.00,
       DATE(DATE_SUB(NOW(), INTERVAL 108 MINUTE)),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'johor bahru'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1004'
WHERE b.Bus_Number = 'WQA 7712'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE(DATE_SUB(NOW(), INTERVAL 108 MINUTE)) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT TIME(DATE_SUB(NOW(), INTERVAL 186 MINUTE)),
       TIME(DATE_ADD(NOW(), INTERVAL 114 MINUTE)),
       45.00,
       DATE(DATE_SUB(NOW(), INTERVAL 186 MINUTE)),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'penang'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1005'
WHERE b.Bus_Number = 'JRT 4408'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE(DATE_SUB(NOW(), INTERVAL 186 MINUTE)) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT TIME(DATE_SUB(NOW(), INTERVAL 63 MINUTE)),
       TIME(DATE_ADD(NOW(), INTERVAL 117 MINUTE)),
       18.00,
       DATE(DATE_SUB(NOW(), INTERVAL 63 MINUTE)),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Delayed'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'melaka' AND LOWER(r.Arrival_City) = 'johor bahru'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1006'
WHERE b.Bus_Number = 'PKN 8821'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE(DATE_SUB(NOW(), INTERVAL 63 MINUTE)) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT TIME(DATE_SUB(NOW(), INTERVAL 173 MINUTE)),
       TIME(DATE_ADD(NOW(), INTERVAL 67 MINUTE)),
       35.00,
       DATE(DATE_SUB(NOW(), INTERVAL 173 MINUTE)),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'johor bahru' AND LOWER(r.Arrival_City) = 'kuala lumpur'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1007'
WHERE b.Bus_Number = 'MCG 3105'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE(DATE_SUB(NOW(), INTERVAL 173 MINUTE)) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT TIME(DATE_SUB(NOW(), INTERVAL 109 MINUTE)),
       TIME(DATE_ADD(NOW(), INTERVAL 101 MINUTE)),
       28.00,
       DATE(DATE_SUB(NOW(), INTERVAL 109 MINUTE)),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'kuantan'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1008'
WHERE b.Bus_Number = 'BKL 6590'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE(DATE_SUB(NOW(), INTERVAL 109 MINUTE)) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

-- 6. Upcoming Scheduled Trips & 1 Completed Trip
INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT '09:00:00', '11:00:00', 16.00, DATE_ADD(CURDATE(), INTERVAL 1 DAY),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'melaka'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1004'
WHERE b.Bus_Number = 'CEH 2049'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE_ADD(CURDATE(), INTERVAL 1 DAY) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT '08:30:00', '11:00:00', 25.00, DATE_ADD(CURDATE(), INTERVAL 2 DAY),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'ipoh'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1005'
WHERE b.Bus_Number = 'WQA 7712'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE_ADD(CURDATE(), INTERVAL 2 DAY) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT '15:00:00', '20:00:00', 45.00, DATE_ADD(CURDATE(), INTERVAL 3 DAY),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'penang' AND LOWER(r.Arrival_City) = 'kuala lumpur'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1006'
WHERE b.Bus_Number = 'JRT 4408'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE_ADD(CURDATE(), INTERVAL 3 DAY) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT '13:30:00', '17:00:00', 28.00, DATE_ADD(CURDATE(), INTERVAL 4 DAY),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'kuantan'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1008'
WHERE b.Bus_Number = 'BKL 6590'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE_ADD(CURDATE(), INTERVAL 4 DAY) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;

INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status)
SELECT '07:30:00', '10:00:00', 25.00, DATE_SUB(CURDATE(), INTERVAL 1 DAY),
       b.Bus_ID, r.Route_ID, d.Driver_ID, 'Available'
FROM bus b
JOIN route r ON LOWER(r.Departure_City) = 'kuala lumpur' AND LOWER(r.Arrival_City) = 'ipoh'
JOIN driver d ON d.Driver_LicenseNum = 'LIC-1007'
WHERE b.Bus_Number = 'CEH 2049'
  AND NOT EXISTS (
      SELECT 1 FROM trip t
      WHERE t.Date = DATE_SUB(CURDATE(), INTERVAL 1 DAY) AND t.Bus_ID = b.Bus_ID AND t.Route_ID = r.Route_ID
  )
LIMIT 1;
