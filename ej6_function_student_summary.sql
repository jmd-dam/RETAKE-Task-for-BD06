-- ============================================================
-- Exercise 6: Function - student_summary
-- ============================================================

DELIMITER //

CREATE FUNCTION student_summary(p_idStudent VARCHAR(10))
RETURNS TEXT
DETERMINISTIC
BEGIN
    DECLARE v_subject_count INT;
    DECLARE v_course_count INT;
    DECLARE v_result TEXT;

    SELECT COUNT(*) INTO v_subject_count
    FROM enrollment
    WHERE idStudent = p_idStudent;

    IF v_subject_count = 0 THEN
        RETURN 'No subjects found for this student.';
    END IF;

    SELECT COUNT(DISTINCT s.course) INTO v_course_count
    FROM enrollment e
    JOIN subject s ON e.idSubject = s.idSubject
    WHERE e.idStudent = p_idStudent;

    SET v_result = CONCAT(
        'Student ', p_idStudent, ': ',
        v_subject_count, ' subject(s) enrolled across ',
        v_course_count, ' different course(s).'
    );

    RETURN v_result;
END //

DELIMITER ;

-- Test 1: Student with enrollments
SELECT student_summary('AL001') AS summary;

-- Test 2: Student with no enrollments
SELECT student_summary('AL999') AS summary;
