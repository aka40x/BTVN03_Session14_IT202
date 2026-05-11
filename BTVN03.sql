USE RikkeiClinicDB;
/*
Đầu vào:
- p_patient_id  : Mã bệnh nhân
- p_medicine_id : Mã thuốc
- p_quantity    : Số lượng cấp phát

Đầu ra:
- p_message : Thông báo trạng thái

Sử dụng:
- IN  : Nhận dữ liệu đầu vào
- OUT : Trả thông báo trạng thái
*/

/*
Giải pháp:
- Dùng Transaction để đảm bảo tính Atomicity.
- Nếu tồn kho không đủ:
    + ROLLBACK toàn bộ
    + Trả thông báo lỗi
- Nếu thành công:
    + COMMIT dữ liệu
    + Trả thông báo thành công
*/

DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN

    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(10,2);

    START TRANSACTION;

    SELECT stock_quantity, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    IF p_quantity > v_stock THEN

        ROLLBACK;

        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';

    ELSE

        UPDATE Medicines
        SET stock_quantity = stock_quantity - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patients
        SET debt = debt + (p_quantity * v_price)
        WHERE patient_id = p_patient_id;

        COMMIT;

        SET p_message = 'Đã cấp phát thành công';

    END IF;

END //

DELIMITER ;

CALL DispenseMedicine(1, 1, 3, @msg);

SELECT @msg;

SELECT * FROM Medicines;
SELECT * FROM Patients;

CALL DispenseMedicine(1, 1, 10, @msg);

SELECT @msg;

SELECT * FROM Medicines;
SELECT * FROM Patients;
