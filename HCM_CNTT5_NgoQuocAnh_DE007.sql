CREATE DATABASE IF NOT EXISTS hospital_db;
USE hospital_db;

DROP TABLE IF EXISTS visit_log;
DROP TABLE IF EXISTS medical_records;
DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS doctors;



CREATE TABLE IF NOT EXISTS patients (
    patient_id  INT UNIQUE AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE,
    gender VARCHAR(10)  NOT NULL,
    date_of_birth DATE,
    PRIMARY KEY (patient_id)
);

CREATE TABLE IF NOT EXISTS doctors (
    doctor_id INT UNIQUE AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) UNIQUE,
    rating DECIMAL(2,1) DEFAULT 5.0,
    CHECK (rating BETWEEN 0.0 AND 5.0),
    PRIMARY KEY (doctor_id)
);

CREATE TABLE IF NOT EXISTS appointments (
    appointment_id INT UNIQUE AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    appointment_time DATETIME NOT NULL,
    fee DECIMAL(10,0),
    status VARCHAR(20),         
    CHECK (fee > 0),
    PRIMARY KEY (appointment_id),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id)  REFERENCES doctors(doctor_id)
);

CREATE TABLE IF NOT EXISTS medical_records (
    record_id INT AUTO_INCREMENT,
    appointment_id INT,
    symptoms VARCHAR(255) NOT NULL,
    diagnosis VARCHAR(255) NOT NULL,
    prescription TEXT,
    record_date DATETIME DEFAULT NOW(),
    PRIMARY KEY (record_id),
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

CREATE TABLE IF NOT EXISTS visit_log (
    log_id INT  AUTO_INCREMENT,
    record_id INT,
    doctor_id INT,
    log_time  DATETIME NOT NULL,
    note TEXT,
    PRIMARY KEY (log_id),
    FOREIGN KEY (record_id) REFERENCES medical_records(record_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);


INSERT INTO patients (patient_id, full_name, phone_number, gender, date_of_birth) VALUES
(1, 'Nguyen Thi Lan',   '0901234567', 'Female', '1999-12-03'),
(2, 'Tran Van Minh',    '0902345678', 'Male',   '1996-11-25'),
(3, 'Le Hoai Phuong',   '0913456789', 'Female', '2001-07-08'),
(4, 'Pham Duc Anh',     '0984567890', 'Male',   '1998-01-19'),
(5, 'Hoang Ngoc Mai',   '0975678901', 'Female', '2000-09-30');

INSERT INTO doctors (doctor_id, full_name, specialty, phone_number, rating) VALUES
(1, 'BS. Nguyen Van Hai',  'Noi',      '0931112223', 4.8),
(2, 'BS. Tran Thu Ha',     'Nhi',      '0932223334', 5.0),
(3, 'BS. Le Quoc Tuan',    'Ngoai',    '0933334445', 4.6),
(4, 'BS. Pham Minh Chau',  'Da lieu',  '0934445556', 4.9),
(5, 'BS. Hoang Gia Bao',   'Tim mach', '0935556667', 4.7);

INSERT INTO appointments (appointment_id, patient_id, doctor_id, appointment_time, fee, status) VALUES
(7001, 1, 1, '2024-05-20 08:00:00', 200000, 'Booked'),
(7002, 2, 2, '2024-05-20 09:30:00', 250000, 'Completed'),
(7003, 3, 3, '2024-05-20 10:15:00', 300000, 'Booked'),
(7004, 4, 5, '2024-05-21 07:00:00', 350000, 'Completed'),
(7005, 5, 4, '2024-05-21 08:45:00', 220000, 'Cancelled');

INSERT INTO medical_records (record_id, appointment_id, symptoms, diagnosis, prescription, record_date) VALUES
(8001, 7002, 'Sốt cao, ho', 'Viêm họng', 'Paracetamol + siro ho', '2024-05-20 10:00:00'),
(8002, 7004, 'Đau ngực nhẹ', 'Theo dõi tim mạch', 'Vitamin + tái khám', '2024-05-21 08:00:00'),
(8003, 7001, 'Đau bụng', 'Rối loạn tiêu hóa',  'Men tiêu hóa', '2024-05-20 09:00:00'),
(8004, 7003, 'Đau vai gáy', 'Căng cơ', 'Giảm đau + nghỉ ngơi', '2024-05-20 11:00:00'),
(8005, 7005, 'Ngứa da', 'Dị ứng', 'Thuốc bôi ngoài da', '2024-05-21 09:00:00');

INSERT INTO visit_log (log_id, record_id, doctor_id, log_time, note) VALUES
(1, 8003, 1, '2024-05-20 09:05:00', 'Đã khám lần đầu'),
(2, 8001, 2, '2024-05-20 10:05:00', 'Hoàn tất khám'),
(3, 8004, 3, '2024-05-20 09:05:00', 'Tư vấn vật lý trị liệu'),
(4, 8002, 5, '2024-05-21 08:10:00', 'Hướng dẫn tái khám'),
(5, 8005, 4, '2024-05-21 09:05:00', 'Bệnh nhân hủy hẹn');


SET SQL_SAFE_UPDATES = 0;
-- 2.1
UPDATE appointments a
JOIN patients p ON a.patient_id = p.patient_id
SET a.fee = a.fee * 1.1
WHERE a.status = 'Completed'
  AND YEAR(p.date_of_birth) < 2000;

-- 2.2 

DELETE FROM visit_log
WHERE log_time < '2024-05-20 00:00:00';

SET SQL_SAFE_UPDATES = 1;

-- 3.1
SELECT full_name, specialty, rating
FROM doctors
WHERE rating > 4.7
   OR specialty = 'Nhi';

-- 3.2
SELECT full_name, phone_number
FROM patients
WHERE date_of_birth BETWEEN '1998-01-01' AND '2001-12-31'
  AND phone_number LIKE '090%';

-- 3.3
SELECT appointment_id, appointment_time, fee
FROM appointments
ORDER BY fee DESC
LIMIT 2 OFFSET 2;


-- 4.1
SELECT
    p.full_name AS patient_full_name,
    d.full_name AS doctor_full_name,
    d.specialty,
    a.fee,
    a.appointment_time
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors  d ON a.doctor_id  = d.doctor_id;

-- 4.2
SELECT
    d.full_name AS doctor_full_name,
    SUM(a.fee) AS total_fee
FROM appointments a
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.status = 'Completed'
GROUP BY d.doctor_id, d.full_name
HAVING SUM(a.fee) > 500000;

-- 4.3 

SELECT doctor_id, full_name, rating
FROM doctors
WHERE rating = (SELECT MAX(rating) FROM doctors);



-- 5.1 

CREATE INDEX idx_appointments_status_fee
    ON appointments (status, fee);

-- 5.2 
CREATE OR REPLACE VIEW v_doctor_summary AS
SELECT
    d.doctor_id,
    d.full_name  AS doctor_full_name,
    COUNT(a.appointment_id) AS total_appointment,
    COALESCE(SUM(a.fee), 0) AS total_revenue
FROM doctors d
LEFT JOIN appointments a
       ON d.doctor_id = a.doctor_id
      AND a.status <> 'Cancelled'
GROUP BY d.doctor_id, d.full_name;


DROP TRIGGER trg_appointment_completed_update;
-- 6.1
DELIMITER $$


CREATE TRIGGER trg_appointment_completed_update
AFTER UPDATE ON appointments
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' AND OLD.status <> 'Completed' THEN
        INSERT INTO visit_log (record_id, doctor_id, log_time, note)
        SELECT mr.record_id, NEW.doctor_id, NOW(), 'visit completed'
        FROM medical_records mr
        WHERE mr.appointment_id = NEW.appointment_id
        LIMIT 1;
    END IF;
END$$

DELIMITER ;

DROP TRIGGER trg_appointment_completed_insert;
DELIMITER $$
-- 6.2
CREATE TRIGGER trg_appointment_completed_insert
AFTER INSERT ON appointments
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' THEN
        UPDATE doctors
        SET rating = LEAST(rating + 0.1, 5.0)
        WHERE doctor_id = NEW.doctor_id;
    END IF;
END$$

DELIMITER ;

-- 7.1
DROP PROCEDURE sp_doctor_revenue_status;
DELIMITER $$

CREATE PROCEDURE sp_doctor_revenue_status(IN p_doctor_id INT)
BEGIN
    DECLARE v_total_fee DECIMAL(15,0);
    DECLARE v_message VARCHAR(50);

    SELECT COALESCE(SUM(fee), 0)
    INTO v_total_fee
    FROM appointments
    WHERE doctor_id = p_doctor_id
      AND status = 'Completed';

    IF v_total_fee > 1000000 THEN
        SET v_message = 'High revenue';
    ELSEIF v_total_fee = 1000000 THEN
        SET v_message = 'Target met';
    ELSE
        SET v_message = 'Normal';
    END IF;

    SELECT p_doctor_id AS doctor_id, v_total_fee AS total_fee, v_message AS result;
END$$

DELIMITER ;

CALL sp_doctor_revenue_status(1);