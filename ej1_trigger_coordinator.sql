-- ============================================================
-- Exercise 1: Trigger - No duplicate coordinator per course
-- ============================================================

DELIMITER //

CREATE TRIGGER before_insert_subject
BEFORE INSERT ON subject
FOR EACH ROW
BEGIN
    DECLARE v_count INT;

    SELECT COUNT(*) INTO v_count
    FROM subject
    WHERE coordinator = NEW.coordinator
      AND course = NEW.course;

    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'This professor is already the coordinator of another subject in this course.';
    END IF;
END //

DELIMITER ;


-- Test 1: Should succeed (first subject for this coordinator in course 1)
INSERT INTO subject (idSubject, course, name, semester, credits, type, coordinator)
VALUES ('S100', 1, 'Database Fundamentals', 1, 6, 'Mandatory', 'PR001');

-- Test 2: Should fail (PR001 already coordinates in course 1)
INSERT INTO subject (idSubject, course, name, semester, credits, type, coordinator)
VALUES ('S101', 1, 'Advanced Databases', 2, 6, 'Mandatory', 'PR001');
-- >> ERROR: This professor is already the coordinator of another subject in this course.

-- Test 3: Should succeed (different course)
INSERT INTO subject (idSubject, course, name, semester, credits, type, coordinator)
VALUES ('S102', 2, 'Web Development', 1, 6, 'Mandatory', 'PR001');
