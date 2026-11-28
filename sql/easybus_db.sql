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
('Lim', 'LIC-1003', '016-2233445');

INSERT INTO bus (Bus_Number, Total_Seat) VALUES
('ABC1234', 22),
('XYZ5678', 22),
('DEF9012', 22),
('VJE 9021', 22);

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
('7A', 'Booked', 4),    ('7B', 'Booked', 4),    ('7C', 'Booked', 4), ('7D', 'Booked', 4);

INSERT INTO route (Departure_City, Arrival_City, Estimate_Time) VALUES
('Kuala Lumpur', 'Johor Bahru', '4 Hours'),
('Melaka', 'Johor Bahru', '3 Hours'),
('Kuala Lumpur', 'Penang', '5 Hours');

-- Every Popular Destination route has an Available trip, plus Full & Cancelled demo trips
INSERT INTO trip (Departure_Time, Arrival_Time, Fare, Date, Bus_ID, Route_ID, Driver_ID, Trip_Status) VALUES
('08:00:00', '12:00:00', 35.00, '2026-12-10', 1, 1, 1, 'Available'),
('10:30:00', '13:30:00', 18.00, '2026-12-11', 2, 2, 2, 'Available'),
('09:15:00', '14:15:00', 45.00, '2026-12-12', 3, 3, 3, 'Available'),
('14:30:00', '17:30:00', 18.00, '2026-12-13', 4, 2, 2, 'Full'),
('20:00:00', '01:00:00', 45.00, '2026-12-14', 3, 3, 3, 'Cancelled');

INSERT INTO booking (Booking_Date, Booking_Status, Booking_TotalAmount, Passenger_ID, Trip_ID, Seat_Number, Payment_Method) VALUES
('2026-11-20', 'Confirmed', 35.00, 1, 1, '1C', 'FPX Online Banking'),
('2026-11-21', 'Pending', 35.00, 1, 1, '2B', 'Cash on Board'),
('2026-11-22', 'Confirmed', 45.00, 2, 3, '2A', 'Credit / Debit Card'),
('2026-11-23', 'Pending', 18.00, 2, 2, '1A', 'Cash on Board'),
('2026-11-24', 'Cancelled', 45.00, 1, 5, '3B', 'Touch ''n Go eWallet');

INSERT INTO admin (Admin_Username, Admin_Name, Admin_Email, Admin_Password) VALUES
('admin', 'System Administrator', 'admin@easybus.com', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9'),
('staff', 'Operations Manager', 'ops@easybus.com', '10176e7b7b24d317acfcf8d2064cfd2f24e154f7b5a96603077d5ef813d6a6b6');
