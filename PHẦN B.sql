CREATE DATABASE HospitalPaymentDB;
USE HospitalPaymentDB;

CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15)
);

CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',

    FOREIGN KEY (patient_id)
    REFERENCES Patients(patient_id)
);

CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,

    FOREIGN KEY (patient_id)
    REFERENCES Patients(patient_id)
);

INSERT INTO Patients VALUES
(1, 'Nguyen Van An', '0901111222'),
(2, 'Tran Thi Binh', '0912222333'),
(3, 'Le Hoang Cuong', '0923333444');

INSERT INTO Wallets VALUES
(1, 500000, 'Active'),      -- Đủ tiền
(2, 50000, 'Active'),       -- Không đủ tiền
(3, 1000000, 'Active');     -- Nhiều tiền

INSERT INTO Patient_Invoices VALUES
(1, 300000),
(2, 150000),
(3, 500000);

DELIMITER //

CREATE PROCEDURE PayHospitalFee(IN p_patient_id INT, IN p_amount DECIMAL(18,2))
BEGIN
	DECLARE v_balance DECIMAL(18,2);
    
    START TRANSACTION;
    
		IF p_amount <= 0 THEN 
		ROLLBACK;
			SELECT 'Lỗi: số tiền thanh toán không hợp lệ' AS MESSAGE;
		ELSE 
			SELECT balance
            INTO v_balance 
            FROM wallets
            where patient_id = p_patient_id;
            
		IF p_amount > v_balance THEN 
        ROLLBACK;
			SELECT 'Lỗi: số dư ví không đủ' AS MESSAGE;
		ELSE 
			UPDATE wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;
            
            UPDATE patient_invoices
            SET total_due = total_due - p_amount
            WHERE patient_id = p_patient_id;
            COMMIT;
            SELECT 'Thanh toán thành công' AS MESSAGE;
		END IF;
	END IF;
    
END //

DELIMITER ;
-- THÀNH CÔNG 
CALL PayHospitalFee(1, 200000);
-- KO ĐỦ TIỀN 
CALL PayHospitalFee(2, 200000);
-- NHẬP SỐ ÂM
CALL PayHospitalFee(1, -200000);