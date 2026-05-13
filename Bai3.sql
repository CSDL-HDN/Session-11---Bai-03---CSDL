CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

DELIMITER //

CREATE PROCEDURE CalculatePatientFee(
    IN p_patient_type VARCHAR(10),
    INOUT p_total_cost DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    -- Bước 1: Chặn trường hợp chi phí âm
    IF p_total_cost < 0 THEN
        SET p_total_cost = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';
    ELSE
        -- Bước 2: Tính toán dựa trên diện bệnh nhân
        CASE p_patient_type
            WHEN 'BHYT' THEN 
                SET p_total_cost = p_total_cost * 0.2; -- Đóng 20%
            WHEN 'VIP' THEN 
                SET p_total_cost = p_total_cost * 0.9; -- Giảm 10%
            WHEN 'THUONG' THEN 
                SET p_total_cost = p_total_cost;       -- Đóng 100%
            ELSE
                SET p_message = 'Lỗi: Diện bệnh nhân không xác định';
        END CASE;

        -- Bước 3: Thông báo thành công nếu không có lỗi diện bệnh nhân
        IF p_message IS NULL THEN
            SET p_message = 'Đã tính toán xong';
        END IF;
    END IF;
END //

DELIMITER ;

-- Case 1: BHYT (Chi phí 1.000.000 -> Phải thu 200.000)
SET @cost1 = 1000000; 
CALL CalculatePatientFee('BHYT', @cost1, @msg1);
SELECT @cost1 AS Final_Amount, @msg1 AS Message;

-- Case 2: VIP (Chi phí 1.000.000 -> Phải thu 900.000)
SET @cost2 = 1000000;
CALL CalculatePatientFee('VIP', @cost2, @msg2);
SELECT @cost2 AS Final_Amount, @msg2 AS Message;

-- Case 3: THUONG (Chi phí 1.000.000 -> Phải thu 1.000.000)
SET @cost3 = 1000000;
CALL CalculatePatientFee('THUONG', @cost3, @msg3);
SELECT @cost3 AS Final_Amount, @msg3 AS Message;

-- Case 4: Chi phí âm (Chi phí -500.000 -> Phải thu 0 + Thông báo lỗi)
SET @cost4 = -500000;
CALL CalculatePatientFee('BHYT', @cost4, @msg4);
SELECT @cost4 AS Final_Amount, @msg4 AS Message;