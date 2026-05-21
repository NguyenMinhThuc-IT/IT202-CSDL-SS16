-- ==========================================
-- 1. KHỞI TẠO DATABASE & CẤU TRÚC BẢNG
-- ==========================================

DROP DATABASE IF exists techedu_db;
CREATE DATABASE IF NOT EXISTS TechEdu_DB;
USE TechEdu_DB;

-- Bảng Học viên
CREATE TABLE IF NOT EXISTS Students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    balance DECIMAL(10, 2) DEFAULT 0
    -- status VARCHAR(20) DEFAULT 'Active'
);

-- Bảng Khóa học
CREATE TABLE IF NOT EXISTS Courses (
    course_id VARCHAR(10) PRIMARY KEY,
    course_name VARCHAR(150) NOT NULL,
    fee DECIMAL(10, 2) CHECK (fee >= 0)
);

-- Bảng Đăng ký học
CREATE TABLE IF NOT EXISTS Enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    course_id VARCHAR(10),
    grade DECIMAL(4, 2) CHECK (grade >= 0 AND grade <= 10),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

-- ==========================================
-- 2. CHÈN DỮ LIỆU MẪU (DML)
-- ==========================================

-- Dữ liệu Học viên
-- Cố tình để Phạm Thị D không đăng ký môn nào (Phục vụ câu 14)
INSERT INTO Students (full_name, email, balance) VALUES 
('Nguyễn Văn A', 'vana@gmail.com', 1500000),
('Lê Thị B', 'lethib@gmail.com', 500000),
('Trần Văn C', 'tranc@gmail.com', 0),
('Phạm Thị D', 'phamd@gmail.com', 2000000),
('Hoàng Văn E', 'hoange@gmail.com', 100000);

-- Dữ liệu Khóa học
-- Cố tình để PY01 không có học viên đăng ký (Phục vụ câu 11)
INSERT INTO Courses (course_id, course_name, fee) VALUES 
('SQL01', 'Lập trình Cơ sở dữ liệu với MySQL', 1200000),
('WEB01', 'Lập trình Frontend với ReactJS', 2000000),
('PY01', 'Khoa học dữ liệu với Python', 2500000),
('JAVA01', 'Lập trình Backend Java Spring', 2200000);

-- Dữ liệu Đăng ký học (Enrollments)
-- Bao gồm các mức điểm khác nhau và có giá trị NULL (Phục vụ câu 9, câu 12, câu 13)
INSERT INTO Enrollments (student_id, course_id, grade) VALUES 
(1, 'SQL01', 7.5),     -- A học SQL được 7.5
(2, 'SQL01', 9.0),     -- B học SQL được 9.0 (Cao nhất môn SQL)
(3, 'SQL01', 5.0),     -- C học SQL được 5.0
(5, 'SQL01', 1.5),     -- E học SQL được 1.5 (Sẽ bị xóa ở Câu 6)
(1, 'WEB01', 8.0),     -- A học thêm Web
(2, 'WEB01', NULL),    -- B học Web nhưng chưa thi (grade là NULL)
(3, 'JAVA01', 6.5);    -- C học Java

select * from Enrollments;

select * from Students;
-- thêm cột mới vào bảng Students 
ALTER TABLE Students
ADD status VARCHAR(20) default 'Active';

select * from Courses;
-- Thêm 1 bản ghi mới vào bảng Courses.
INSERT INTO Courses (course_id, course_name, fee) Values 
('C#01', 'Lập Trình Cơ Bản C#', 1600000);

-- Thêm cùng lúc 3 bản ghi mới vào bảng Students.
INSERT INTO Students (full_name, email, balance) Values 
('Lã Duy Khang', 'KhangLa@gmail.com', 2040000),
('Hồ Quang Duy', 'Duygymmer@gmail.com', 4000000),
('Hồ Anh Duy', 'anhduy@gmail.com', 2300000);

UPDATE Enrollments
SET grade = 8.5
WHERE student_id = 1;

-- Câu 6: Xóa các đăng ký có điểm dưới 2.0
SET SQL_SAFE_UPDATES = 0; 
DELETE FROM Enrollments 
WHERE grade < 2.0;
SET SQL_SAFE_UPDATES = 1;

-- Câu 7: Lấy full_name, email của tất cả học viên, sắp xếp theo bảng chữ cái
SELECT full_name, email 
FROM Students
ORDER BY full_name ASC;

-- Câu 8: Phân trang dữ liệu (Lấy 10 học viên ở trang thứ 3)
SELECT * 
FROM Students
ORDER BY student_id ASC
LIMIT 10 OFFSET 20;

-- Câu 9: Sử dụng CASE WHEN để xếp loại học viên
SELECT student_id, course_id, grade,
       CASE 
           WHEN grade IS NULL THEN 'Chưa thi'
           WHEN grade >= 8 THEN 'Giỏi'
           WHEN grade >= 6 THEN 'Khá'
           ELSE 'Trung bình'
       END AS XepLoai
FROM Enrollments;

-- Câu 10: Hiển thị chi tiết đăng ký bằng INNER JOIN
SELECT s.full_name, c.course_name, e.grade
FROM Enrollments e
INNER JOIN Students s ON e.student_id = s.student_id
INNER JOIN Courses c ON e.course_id = c.course_id;

-- Câu 11: Liệt kê tất cả khóa học và số lượng học viên bằng LEFT JOIN
SELECT c.course_name, COUNT(e.student_id) AS SoLuongHocVien
FROM Courses c
LEFT JOIN Enrollments e ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name;

-- Câu 12: Tính điểm trung bình từng khóa học, chỉ lấy khóa có ĐTB lớn hơn 7.0
SELECT course_id, AVG(grade) AS DiemTrungBinh
FROM Enrollments
GROUP BY course_id
HAVING AVG(grade) > 7.0;

-- Câu 13: Tìm học viên môn 'SQL01' có điểm lớn hơn điểm trung bình lớp 'SQL01' (Scalar Subquery)
SELECT student_id, grade
FROM Enrollments
WHERE course_id = 'SQL01' 
  AND grade > (
      SELECT AVG(grade) 
      FROM Enrollments 
      WHERE course_id = 'SQL01'
  );

-- Câu 14: Tìm những học viên chưa từng đăng ký khóa học nào (Independent Subquery)
SELECT student_id, full_name 
FROM Students
WHERE student_id NOT IN (
    SELECT DISTINCT student_id 
    FROM Enrollments
);

-- Câu 15: Tìm học viên có điểm số cao nhất trong từng khóa học (Correlated Subquery)
SELECT e1.course_id, e1.student_id, e1.grade
FROM Enrollments e1
WHERE e1.grade = (
    SELECT MAX(e2.grade)
    FROM Enrollments e2
    WHERE e2.course_id = e1.course_id
);

-- Câu 16: Tạo View tổng hợp thông tin điểm số
CREATE OR REPLACE VIEW vw_StudentGrades AS
SELECT s.student_id AS MaHocVien, 
       s.full_name AS TenHocVien, 
       c.course_name AS TenKhoaHoc, 
       e.grade AS DiemSo
FROM Enrollments e
INNER JOIN Students s ON e.student_id = s.student_id
INNER JOIN Courses c ON e.course_id = c.course_id;

select * from vw_StudentGrades;

-- Câu 17: Tạo Stored Procedure đăng ký khóa học
DELIMITER //

CREATE PROCEDURE sp_EnrollCourse (
    IN p_student_id INT,
    IN p_course_id VARCHAR(10),
    OUT p_message VARCHAR(100)
)
BEGIN
    -- Chèn dòng mới vào bảng đăng ký
    INSERT INTO Enrollments (student_id, course_id, grade)
    VALUES (p_student_id, p_course_id, NULL);
    
    -- Gán thông báo thành công cho tham số OUT
    SET p_message = 'Đăng ký thành công';
END //

DELIMITER ;

-- 1. Khai báo biến và gọi thủ tục (Đăng ký cho học viên ID = 6 vào môn 'JAVA01')
CALL sp_EnrollCourse(6, 'JAVA01', @msg_result);

-- 2. Xem kết quả trả về từ tham số OUT
SELECT @msg_result AS ThongBaoKetQua;

-- 3. Kiểm tra lại xem dữ liệu đã được thêm vào bảng Enrollments chưa
SELECT * FROM Enrollments WHERE student_id = 6;

-- Câu 18: Tạo Trigger chặn cập nhật điểm số nhỏ hơn điểm cũ
DELIMITER //

CREATE TRIGGER trg_AuditGradeUpdate
BEFORE UPDATE ON Enrollments
FOR EACH ROW
BEGIN
    -- Kiểm tra nếu điểm mới nhỏ hơn điểm cũ thì báo lỗi chặn thao tác
    IF NEW.grade < OLD.grade THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể cập nhật điểm số nhỏ hơn điểm cũ!';
    END IF;
END //

DELIMITER ;

-- Câu lệnh này sẽ BỊ LỖI và không thực hiện được vì Trigger chặn lại
UPDATE Enrollments
SET grade = 4.0
WHERE student_id = 1 AND course_id = 'SQL01';

-- Hệ thống sẽ hiển thị thông báo lỗi đã cấu hình: 
-- "Error Code: 1644. Lỗi: Không thể cập nhật điểm số nhỏ hơn điểm cũ!"

-- Câu lệnh này sẽ CHẠY THÀNH CÔNG vì điểm mới (9.5) > điểm cũ
UPDATE Enrollments
SET grade = 9.5
WHERE student_id = 1 AND course_id = 'SQL01';

-- Kiểm tra lại để thấy điểm đã được cập nhật thành công
SELECT * FROM Enrollments WHERE student_id = 1 AND course_id = 'SQL01';