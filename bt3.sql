CREATE DATABASE IF NOT EXISTS RikkeiClinicDB;
USE RikkeiClinicDB;

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT NOT NULL
);

INSERT INTO Medicines VALUES
(1, 'Paracetamol', 15000, 100),
(2, 'Amoxicillin', 25000, 50),
(3, 'Vitamin C', 10000, 200);

CREATE TABLE IF NOT EXISTS Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(10,2) NOT NULL,
    new_price DECIMAL(10,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    price_difference DECIMAL(10,2) NOT NULL,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //

CREATE TRIGGER Before_Medicine_Update
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';

    ELSEIF NEW.price <> OLD.price THEN

        IF NEW.price > OLD.price THEN

            INSERT INTO Price_Changes_Log (
                medicine_id,
                old_price,
                new_price,
                change_type,
                price_difference
            )
            VALUES (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'TANG GIA',
                NEW.price - OLD.price
            );

        ELSEIF NEW.price < OLD.price THEN

            INSERT INTO Price_Changes_Log (
                medicine_id,
                old_price,
                new_price,
                change_type,
                price_difference
            )
            VALUES (
                OLD.medicine_id,
                OLD.price,
                NEW.price,
                'GIAM GIA',
                OLD.price - NEW.price
            );

        END IF;

    END IF;

END //

DELIMITER ;

UPDATE Medicines
SET price = 30000
WHERE medicine_id = 1;

UPDATE Medicines
SET price = 8000
WHERE medicine_id = 3;

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 2;

SELECT * FROM Price_Changes_Log;