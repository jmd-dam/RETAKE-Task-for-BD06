-- ============================================================
-- Exercise 2: Trigger - Max 10 enrollments per student
-- ============================================================

DELIMITER //

CREATE TRIGGER before_insert_enrollment
BEFORE INSERT ON enrollment
FOR EACH ROW
BEGIN
    DECLARE v_count INT;

    SELECT COUNT(*) INTO v_count
    FROM enrollment
    WHERE idStudent = NEW.idStudent;

    IF v_count >= 10 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot enroll: student already has 10 or more subjects.';
    END IF;
END //

DELIMITER ;



INSERT INTO enrollment (idStudent, idSubject, grade)
VALUES ('AL001', 'S200', NULL);

INSERT INTO enrollment (idStudent, idSubject, grade)
VALUES ('AL001', 'S201', NULL);
