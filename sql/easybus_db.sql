-- EasyBus Database Schema (XAMPP / MySQL)
-- Strictly matches Section 5: DATABASE DESIGN (ERD on Page 19)

CREATE DATABASE IF NOT EXISTS easybus_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE easybus_db;

DROP TABLE IF EXISTS booking;
DROP TABLE IF EXISTS trip;
DROP TABLE IF EXISTS seat;
DROP TABLE IF EXISTS route;
DROP TABLE IF EXISTS bus;
DROP TABLE IF EXISTS driver;
DROP TABLE IF EXISTS passenger;
DROP TABLE IF EXISTS admin;

-- 1. PASSENGER
CREATE TABLE passenger (
    Passenger_ID INT AUTO_INCREMENT PRIMARY KEY,
    Passenger_Name VARCHAR(100) NOT NULL,
    Passenger_Email VARCHAR(100) NOT NULL,
    Passenger_PhoneNum VARCHAR(20),
    Passenger_Password VARCHAR(100) NOT NULL,
    UNIQUE KEY uq_passenger_email (Passenger_Email)
);

-- 2. DRIVER
CREATE TABLE driver (
    Driver_ID INT AUTO_INCREMENT PRIMARY KEY,
    Driver_Name VARCHAR(100) NOT NULL,
    Driver_LicenseNum VARCHAR(50),
    Driver_PhoneNum VARCHAR(20)
);

-- 3. BUS (22-Seat VIP Coach)
CREATE TABLE bus (
    Bus_ID INT AUTO_INCREMENT PRIMARY KEY,
    Bus_Number VARCHAR(20) NOT NULL,
    Total_Seat INT NOT NULL DEFAULT 22,
    UNIQUE KEY uq_bus_number (Bus_Number)
);

-- 4. SEAT
CREATE TABLE seat (
    Seat_ID INT AUTO_INCREMENT PRIMARY KEY,
    Seat_Number VARCHAR(10) NOT NULL,
    Seat_Status VARCHAR(20) NOT NULL,
    Bus_ID INT NOT NULL,
    CONSTRAINT fk_seat_bus FOREIGN KEY (Bus_ID) REFERENCES bus(Bus_ID) ON DELETE CASCADE
);

-- 5. ROUTE
CREATE TABLE route (
    Route_ID INT AUTO_INCREMENT PRIMARY KEY,
    Departure_City VARCHAR(100) NOT NULL,
    Arrival_City VARCHAR(100) NOT NULL,
    Estimate_Time VARCHAR(50)
);

-- 6. TRIP
CREATE TABLE trip (
    Trip_ID INT AUTO_INCREMENT PRIMARY KEY,
    Departure_Time TIME NOT NULL,
    Arrival_Time TIME,
    Fare DECIMAL(10, 2) NOT NULL,
    Date DATE NOT NULL,
    Bus_ID INT NOT NULL,
    Route_ID INT NOT NULL,
    Driver_ID INT NOT NULL,
    Trip_Status VARCHAR(20) NOT NULL DEFAULT 'Available',
    CONSTRAINT fk_trip_bus FOREIGN KEY (Bus_ID) REFERENCES bus(Bus_ID) ON DELETE CASCADE,
    CONSTRAINT fk_trip_route FOREIGN KEY (Route_ID) REFERENCES route(Route_ID) ON DELETE CASCADE,
    CONSTRAINT fk_trip_driver FOREIGN KEY (Driver_ID) REFERENCES driver(Driver_ID) ON DELETE CASCADE
);

-- 7. BOOKING
CREATE TABLE booking (
    Booking_ID INT AUTO_INCREMENT PRIMARY KEY,
    Booking_Date DATE NOT NULL,
    Booking_Status VARCHAR(20) NOT NULL,
    Booking_TotalAmount DECIMAL(10, 2) NOT NULL,
    Passenger_ID INT NOT NULL,
    Trip_ID INT NOT NULL,
    Seat_Number VARCHAR(10) DEFAULT '1C',
    Payment_Method VARCHAR(50) NOT NULL DEFAULT 'FPX Online Banking',
    CONSTRAINT fk_booking_passenger FOREIGN KEY (Passenger_ID) REFERENCES passenger(Passenger_ID) ON DELETE CASCADE,
    CONSTRAINT fk_booking_trip FOREIGN KEY (Trip_ID) REFERENCES trip(Trip_ID) ON DELETE CASCADE
);

-- 8. ADMIN
CREATE TABLE admin (
    Admin_ID INT AUTO_INCREMENT PRIMARY KEY,
    Admin_Username VARCHAR(50) NOT NULL UNIQUE,
    Admin_Name VARCHAR(100) NOT NULL,
    Admin_Email VARCHAR(100) NOT NULL,
    Admin_Password VARCHAR(100) NOT NULL
);

-- Sample Data (Passwords stored as SHA-256 hex digests)
-- Demo Passenger: ali@example.com / pass123
-- Demo Admin:     admin / admin123, staff / staff123
INSERT INTO passenger (Passenger_Name, Passenger_Email, Passenger_PhoneNum, Passenger_Password) VALUES
('Ali bin Abu', 'ali@example.com', '011-12345678', '9b8769a4a742959a2d0298c36fb70623f2dfacda8436237df08d8dfd5b37374c'),
('Siti Nurhaliza', 'siti@example.com', '012-8877665', '9b8769a4a742959a2d0298c36fb70623f2dfacda8436237df08d8dfd5b37374c');

INSERT INTO driver (Driver_Name, Driver_LicenseNum, Driver_PhoneNum) VALUES
('Ahmad', 'LIC-1001', '012-3456789'),
('Razak', 'LIC-1002', '013-9876543'),
('Lim', 'LIC-1003', '016-2233445'),
('Farid', 'LIC-1004', '019-4455667'),
('Suresh', 'LIC-1005', '017-6677889'),
('Hafiz', 'LIC-1006', '014-3344556'),
('Daniel Tan', 'LIC-1007', '018-7788990'),
('Nadia', 'LIC-1008', '011-5566778');

INSERT INTO bus (Bus_Number, Total_Seat) VALUES
('ABC1234', 22),
('XYZ5678', 22),
('DEF9012', 22),
('VJE 9021', 22),
('WQA 7712', 22),
('JRT 4408', 22),
('PKN 8821', 22),
('MCG 3105', 22),
('BKL 6590', 22),
('CEH 2049', 22);

INSERT INTO seat (Seat_Number, Seat_Status, Bus_ID) VALUES
('1A', 'Available', 1), ('1B', 'Available', 1), ('1C', 'Booked', 1),
('2A', 'Available', 1), ('2B', 'Booked', 1),    ('2C', 'Available', 1),
('3A', 'Available', 1), ('3B', 'Available', 1), ('3C', 'Available', 1),
('4A', 'Available', 1), ('4B', 'Available', 1), ('4C', 'Available', 1),
('5A', 'Available', 1), ('5B', 'Available', 1), ('5C', 'Available', 1),
('6A', 'Available', 1), ('6B', 'Available', 1), ('6C', 'Available', 1),
('7A', 'Available', 1), ('7B', 'Available', 1), ('7C', 'Available', 1), ('7D', 'Available', 1),

('1A', 'Booked', 2),    ('1B', 'Available', 2), ('1C', 'Available', 2),
('2A', 'Available', 2), ('2B', 'Available', 2), ('2C', 'Available', 2),
('3A', 'Available', 2), ('3B', 'Available', 2), ('3C', 'Available', 2),
('4A', 'Available', 2), ('4B', 'Available', 2), ('4C', 'Available', 2),
('5A', 'Available', 2), ('5B', 'Available', 2), ('5C', 'Available', 2),
('6A', 'Available', 2), ('6B', 'Available', 2), ('6C', 'Available', 2),
('7A', 'Available', 2), ('7B', 'Available', 2), ('7C', 'Available', 2), ('7D', 'Available', 2),

('1A', 'Available', 3), ('1B', 'Available', 3), ('1C', 'Available', 3),
('2A', 'Booked', 3),    ('2B', 'Available', 3), ('2C', 'Available', 3),
('3A', 'Available', 3), ('3B', 'Available', 3), ('3C', 'Available', 3),
('4A', 'Available', 3), ('4B', 'Available', 3), ('4C', 'Available', 3),
('5A', 'Available', 3), ('5B', 'Available', 3), ('5C', 'Available', 3),
('6A', 'Available', 3), ('6B', 'Available', 3), ('6C', 'Available', 3),
('7A', 'Available', 3), ('7B', 'Available', 3), ('7C', 'Available', 3), ('7D', 'Available', 3),

('1A', 'Booked', 4),    ('1B', 'Booked', 4),    ('1C', 'Booked', 4),
('2A', 'Booked', 4),    ('2B', 'Booked', 4),    ('2C', 'Booked', 4),
('3A', 'Booked', 4),    ('3B', 'Booked', 4),    ('3C', 'Booked', 4),
('4A', 'Booked', 4),    ('4B', 'Booked', 4),    ('4C', 'Booked', 4),
('5A', 'Booked', 4),    ('5B', 'Booked', 4),    ('5C', 'Booked', 4),
('6A', 'Booked', 4),    ('6B', 'Booked', 4),    ('6C', 'Booked', 4),
('7A', 'Booked', 4),    ('7B', 'Booked', 4),    ('7C', 'Booked', 4), ('7D', 'Booked', 4),

('1A', 'Booked', 5),    ('1B', 'Available', 5), ('1C', 'Available', 5),
('2A', 'Available', 5), ('2B', 'Available', 5), ('2C', 'Available', 5),
('3A', 'Available', 5), ('3B', 'Available', 5), ('3C', 'Available', 5),
('4A', 'Available', 5), ('4B', 'Available', 5), ('4C', 'Available', 5),
('5A', 'Available', 5), ('5B', 'Available', 5), ('5C', 'Available', 5),
('6A', 'Available', 5), ('6B', 'Available', 5), ('6C', 'Available', 5),
('7A', 'Available', 5), ('7B', 'Available', 5), ('7C', 'Available', 5), ('7D', 'Available', 5),

('1A', 'Available', 6), ('1B', 'Available', 6), ('1C', 'Available', 6),
('2A', 'Available', 6), ('2B', 'Available', 6), ('2C', 'Booked', 6),
('3A', 'Available', 6), ('3B', 'Available', 6), ('3C', 'Available', 6),
('4A', 'Available', 6), ('4B', 'Available', 6), ('4C', 'Available', 6),
('5A', 'Available', 6), ('5B', 'Available', 6), ('5C', 'Available', 6),
('6A', 'Available', 6), ('6B', 'Available', 6), ('6C', 'Available', 6),
('7A', 'Available', 6), ('7B', 'Available', 6), ('7C', 'Available', 6), ('7D', 'Available', 6),

('1A', 'Available', 7), ('1B', 'Available', 7), ('1C', 'Available', 7),
('2A', 'Available', 7), ('2B', 'Available', 7), ('2C', 'Available', 7),
('3A', 'Available', 7), ('3B', 'Available', 7), ('3C', 'Available', 7),
('4A', 'Available', 7), ('4B', 'Available', 7), ('4C', 'Available', 7),
('5A', 'Available', 7), ('5B', 'Available', 7), ('5C', 'Available', 7),
('6A', 'Available', 7), ('6B', 'Available', 7), ('6C', 'Available', 7),
('7A', 'Available', 7), ('7B', 'Available', 7), ('7C', 'Available', 7), ('7D', 'Available', 7),

('1A', 'Available', 8), ('1B', 'Booked', 8),    ('1C', 'Available', 8),
('2A', 'Available', 8), ('2B', 'Available', 8), ('2C', 'Available', 8),
('3A', 'Available', 8), ('3B', 'Available', 8), ('3C', 'Available', 8),
('4A', 'Available', 8), ('4B', 'Available', 8), ('4C', 'Available', 8),
('5A', 'Available', 8), ('5B', 'Available', 8), ('5C', 'Available', 8),
('6A', 'Available', 8), ('6B', 'Available', 8), ('6C', 'Available', 8),
('7A', 'Available', 8), ('7B', 'Available', 8), ('7C', 'Available', 8), ('7D', 'Available', 8),

('1A', 'Available', 9), ('1B', 'Available', 9), ('1C', 'Available', 9),
('2A', 'Available', 9), ('2B', 'Available', 9), ('2C', 'Available', 9),
('3A', 'Booked', 9),    ('3B', 'Available', 9), ('3C', 'Available', 9),
('4A', 'Available', 9), ('4B', 'Available', 9), ('4C', 'Available', 9),
('5A', 'Available', 9), ('5B', 'Available', 9), ('5C', 'Available', 9),
('6A', 'Available', 9), ('6B', 'Available', 9), ('6C', 'Available', 9),
('7A', 'Available', 9), ('7B', 'Available', 9), ('7C', 'Available', 9), ('7D', 'Available', 9),

('1A', 'Available', 10), ('1B', 'Available', 10), ('1C', 'Available', 10),
('2A', 'Available', 10), ('2B', 'Available', 10), ('2C', 'Available', 10),
('3A', 'Available', 10), ('3B', 'Available', 10), ('3C', 'Available', 10),
('4A', 'Available', 10), ('4B', 'Available', 10), ('4C', 'Available', 10),
('5A', 'Available', 10), ('5B', 'Available', 10), ('5C', 'Available', 10),
('6A', 'Available', 10), ('6B', 'Available', 10), ('6C', 'Available', 10),
('7A', 'Available', 10), ('7B', 'Available', 10), ('7C', 'Available', 10), ('7D', 'Available', 10);

INSERT INTO route (Departure_City, Arrival_City, Estimate_Time) VALUES
('Kuala Lumpur', 'Johor Bahru', '4 Hours'),
('Melaka', 'Johor Bahru', '3 Hours'),
('Kuala Lumpur', 'Penang', '5 Hours'),
('Johor Bahru', 'Kuala Lumpur', '4 Hours'),
('Penang', 'Kuala Lumpur', '5 Hours'),
('Kuala Lumpur', 'Melaka', '2 Hours'),
('Kuala Lumpur', 'Ipoh', '2h 30m'),
('Kuala Lumpur', 'Kuantan', '3h 30m');

-- Upcoming scheduled/full/cancelled trips + 5 live En Route trips + 4 upcoming + 1 completed
INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status) VALUES
('08:00:00', '12:00:00', 35.00, DATE_ADD(CURDATE(), INTERVAL 11 DAY), 1, 1, 1, 'Available'),
('10:30:00', '13:30:00', 18.00, DATE_ADD(CURDATE(), INTERVAL 12 DAY), 2, 2, 2, 'Available'),
('09:15:00', '14:15:00', 45.00, DATE_ADD(CURDATE(), INTERVAL 13 DAY), 3, 3, 3, 'Available'),
('14:30:00', '17:30:00', 18.00, DATE_ADD(CURDATE(), INTERVAL 14 DAY), 4, 2, 2, 'Full'),
('20:00:00', '01:00:00', 45.00, DATE_ADD(CURDATE(), INTERVAL 15 DAY), 3, 3, 3, 'Cancelled'),
(TIME(DATE_SUB(NOW(), INTERVAL 108 MINUTE)), TIME(DATE_ADD(NOW(), INTERVAL 132 MINUTE)), 35.00, DATE(DATE_SUB(NOW(), INTERVAL 108 MINUTE)), 5, 1, 4, 'Available'),
(TIME(DATE_SUB(NOW(), INTERVAL 186 MINUTE)), TIME(DATE_ADD(NOW(), INTERVAL 114 MINUTE)), 45.00, DATE(DATE_SUB(NOW(), INTERVAL 186 MINUTE)), 6, 3, 5, 'Available'),
(TIME(DATE_SUB(NOW(), INTERVAL 63 MINUTE)),  TIME(DATE_ADD(NOW(), INTERVAL 117 MINUTE)), 18.00, DATE(DATE_SUB(NOW(), INTERVAL 63 MINUTE)),  7, 2, 6, 'Delayed'),
(TIME(DATE_SUB(NOW(), INTERVAL 173 MINUTE)), TIME(DATE_ADD(NOW(), INTERVAL 67 MINUTE)),  35.00, DATE(DATE_SUB(NOW(), INTERVAL 173 MINUTE)), 8, 4, 7, 'Available'),
(TIME(DATE_SUB(NOW(), INTERVAL 109 MINUTE)), TIME(DATE_ADD(NOW(), INTERVAL 101 MINUTE)), 28.00, DATE(DATE_SUB(NOW(), INTERVAL 109 MINUTE)), 9, 8, 8, 'Available'),
('09:00:00', '11:00:00', 16.00, DATE_ADD(CURDATE(), INTERVAL 1 DAY), 10, 6, 4, 'Available'),
('08:30:00', '11:00:00', 25.00, DATE_ADD(CURDATE(), INTERVAL 2 DAY), 5,  7, 5, 'Available'),
('15:00:00', '20:00:00', 45.00, DATE_ADD(CURDATE(), INTERVAL 3 DAY), 6,  5, 6, 'Available'),
('13:30:00', '17:00:00', 28.00, DATE_ADD(CURDATE(), INTERVAL 4 DAY), 9,  8, 8, 'Available'),
('07:30:00', '10:00:00', 25.00, DATE_SUB(CURDATE(), INTERVAL 1 DAY), 10, 7, 7, 'Available');

INSERT INTO booking (Booking_Date, Booking_Status, Booking_TotalAmount, Passenger_ID, Trip_ID, Seat_Number, Payment_Method) VALUES
('2026-11-20', 'Confirmed', 35.00, 1, 1, '1C', 'FPX Online Banking'),
('2026-11-21', 'Pending', 35.00, 1, 1, '2B', 'Cash on Board'),
('2026-11-22', 'Confirmed', 45.00, 2, 3, '2A', 'Credit / Debit Card'),
('2026-11-23', 'Pending', 18.00, 2, 2, '1A', 'Cash on Board'),
('2026-11-24', 'Cancelled', 45.00, 1, 5, '3B', 'Touch ''n Go eWallet'),
(CURDATE(), 'Confirmed', 35.00, 1, 6, '1A', 'FPX Online Banking'),
(CURDATE(), 'Confirmed', 45.00, 2, 7, '2C', 'Credit / Debit Card'),
(CURDATE(), 'Confirmed', 35.00, 1, 9, '1B', 'Touch ''n Go eWallet'),
(CURDATE(), 'Confirmed', 28.00, 2, 10, '3A', 'FPX Online Banking');

INSERT INTO admin (Admin_Username, Admin_Name, Admin_Email, Admin_Password) VALUES
('admin', 'System Administrator', 'admin@easybus.com', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9'),
('staff', 'Operations Manager', 'ops@easybus.com', '10176e7b7b24d317acfcf8d2064cfd2f24e154f7b5a96603077d5ef813d6a6b6');
