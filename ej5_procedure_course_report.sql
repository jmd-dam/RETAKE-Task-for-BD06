-- ============================================================
-- Exercise 5: Procedure - course_teaching_report
-- ============================================================

DELIMITER //

CREATE PROCEDURE course_teaching_report(
    IN p_course_name VARCHAR(100),
    OUT report_text TEXT
)
BEGIN
    DECLARE v_done INT DEFAULT FALSE;
    DECLARE v_subject_name VARCHAR(100);
    DECLARE v_coord_name VARCHAR(200);
    DECLARE v_teachers VARCHAR(500);
    DECLARE v_semester INT;
    DECLARE v_course VARCHAR(10);
    DECLARE v_course_desc VARCHAR(100);
    DECLARE v_enrolled INT;
    DECLARE v_course_id VARCHAR(10);
    DECLARE v_any_data INT DEFAULT FALSE;
    DECLARE v_report TEXT DEFAULT '';

    DECLARE cur CURSOR FOR
        SELECT s.name,
               CONCAT(p.name, ' ', p.surname1, ' ', IFNULL(p.surname2, '')),
               s.semester, s.course, c.descriptiveName
        FROM subject s
        JOIN course c ON s.course = c.idCourse
        JOIN professor p ON s.coordinator = p.idProfessor
        WHERE c.descriptiveName = p_course_name;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;

    SELECT COUNT(*) INTO v_course_id
    FROM course
    WHERE descriptiveName = p_course_name;

    IF v_course_id = 0 THEN
        SET report_text = 'No information available: course not found.';
    ELSE
        OPEN cur;
        read_loop: LOOP
            FETCH cur INTO v_subject_name, v_coord_name,
                          v_semester, v_course, v_course_desc;
            IF v_done THEN
                LEAVE read_loop;
            END IF;

            SELECT COUNT(*) INTO v_enrolled
            FROM enrollment
            WHERE idSubject IN (
                SELECT idSubject FROM subject WHERE name = v_subject_name
            );

            SELECT GROUP_CONCAT(
                CONCAT(p.name, ' ', p.surname1) SEPARATOR ', '
            ) INTO v_teachers
            FROM teach t
            JOIN professor p ON t.idProfessor = p.idProfessor
            WHERE t.idSubject IN (
                SELECT idSubject FROM subject WHERE name = v_subject_name
            );

            SET v_report = CONCAT(v_report,
                'Subject: ', v_subject_name, '\n',
                '  Coordinator: ', v_coord_name, '\n',
                '  Teachers: ', IFNULL(v_teachers, 'None'), '\n',
                '  Semester: ', v_semester, ', Course year: ', v_course, '\n',
                '  Course: ', v_course_desc, '\n',
                '  Enrolled students: ', v_enrolled, '\n\n');

            SET v_any_data = TRUE;
        END LOOP;
        CLOSE cur;

        IF NOT v_any_data THEN
            SET report_text = 'No information available for this course.';
        ELSE
            SET report_text = v_report;
        END IF;
    END IF;
END //

DELIMITER ;

=======================================

-- Test 1: Course with subjects
CALL course_teaching_report('Computer Science', @report);
SELECT @report;


-- Test 2: Course not found
CALL course_teaching_report('Nonexistent', @report);
SELECT @report;
