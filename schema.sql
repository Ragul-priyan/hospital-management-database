-- Hospital Management Database - MySQL schema
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS bill_items;
DROP TABLE IF EXISTS admissions;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
  dept_id   INT PRIMARY KEY,
  dept_name VARCHAR(60) NOT NULL
);

CREATE TABLE doctors (
  doctor_id   INT PRIMARY KEY,
  doctor_name VARCHAR(80) NOT NULL,
  dept_id     INT NOT NULL,
  consult_fee INT NOT NULL,
  FOREIGN KEY (dept_id) REFERENCES departments(dept_id)
);

CREATE TABLE rooms (
  room_id        INT PRIMARY KEY,
  room_no        VARCHAR(10) NOT NULL,
  room_type      VARCHAR(20) NOT NULL,
  rate_per_night INT NOT NULL
);

CREATE TABLE patients (
  patient_id   INT PRIMARY KEY,
  patient_name VARCHAR(80) NOT NULL,
  gender       CHAR(1),
  age          INT,
  city         VARCHAR(60)
);

CREATE TABLE admissions (
  admission_id   INT PRIMARY KEY,
  patient_id     INT NOT NULL,
  doctor_id      INT NOT NULL,
  room_id        INT NOT NULL,
  admit_date     DATE NOT NULL,
  discharge_date DATE NOT NULL,
  days           INT NOT NULL,
  FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
  FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id),
  FOREIGN KEY (room_id)    REFERENCES rooms(room_id)
);

CREATE TABLE bill_items (
  item_id      INT PRIMARY KEY,
  admission_id INT NOT NULL,
  item_type    VARCHAR(20) NOT NULL,   -- Room | Consultation | Lab | Pharmacy
  description  VARCHAR(120),
  qty          INT NOT NULL,
  unit_price   INT NOT NULL,
  amount       INT NOT NULL,
  FOREIGN KEY (admission_id) REFERENCES admissions(admission_id)
);

CREATE TABLE payments (
  payment_id   INT PRIMARY KEY,
  admission_id INT NOT NULL,
  paid_on      DATE,
  amount       INT NOT NULL,
  mode         VARCHAR(20),
  FOREIGN KEY (admission_id) REFERENCES admissions(admission_id)
);

-- Load the CSVs in this order:
-- LOAD DATA LOCAL INFILE 'data/departments.csv' INTO TABLE departments FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/doctors.csv'     INTO TABLE doctors     FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/rooms.csv'       INTO TABLE rooms       FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/patients.csv'    INTO TABLE patients    FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/admissions.csv'  INTO TABLE admissions  FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/bill_items.csv'  INTO TABLE bill_items  FIELDS TERMINATED BY ',' IGNORE 1 LINES;
-- LOAD DATA LOCAL INFILE 'data/payments.csv'    INTO TABLE payments    FIELDS TERMINATED BY ',' IGNORE 1 LINES;
