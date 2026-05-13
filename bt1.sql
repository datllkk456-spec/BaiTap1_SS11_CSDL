-- ==========================================================================
-- 1. CÂU LỆNH CALL TÁI HIỆN LỖI:
-- Giả sử lịch khám (ID: 10) đã 'Completed'. Thủ tục cũ vẫn cho phép hủy:
CALL CancelAppointment(10); 

-- 2. GIẢI THÍCH NGUYÊN NHÂN LỖI:
-- Lỗi do Stored Procedure không kiểm tra trạng thái hiện tại của lịch khám.
-- Nó cho phép ghi đè trạng thái 'Cancelled' lên cả những lịch đã hoàn tất, 
-- gây sai lệch dữ liệu kế toán và vi phạm quy tắc chỉ được hủy lịch 'Pending'.
-- ==========================================================================
-- 1. Xóa thủ tục cũ bị lỗi logic
DROP PROCEDURE IF EXISTS CancelAppointment;

-- 2. Tạo thủ tục mới tối ưu logic theo quy tắc hệ thống
DELIMITER //

CREATE PROCEDURE CancelAppointment(IN p_appointment_id INT)
BEGIN
    /*
      CẬP NHẬT LOGIC:
      Chỉ thực hiện lệnh UPDATE khi thỏa mãn đồng thời 2 điều kiện:
      - Đúng mã ID lịch khám (p_appointment_id).
      - Trạng thái hiện tại phải là 'Pending' (Chờ khám).
      Nếu không thỏa mãn 'Pending', lệnh UPDATE sẽ không tác động đến dòng dữ liệu nào.
    */
    UPDATE Appointments
    SET status = 'Cancelled'
    WHERE appointment_id = p_appointment_id 
      AND status = 'Pending';
END //

DELIMITER ;