-- ============================================================
-- Exercise 3: Trigger - Max 3 subjects per professor per semester
--            + no duplicate assignments
-- ============================================================

DELIMITER //

CREATE TRIGGER before_insert_teach
BEFORE INSERT ON teach
FOR EACH ROW
BEGIN
    DECLARE v_dup INT;
    DECLARE v_count INT;
    DECLARE v_semester INT;

    -- 1. Check for duplicate assignment
    SELECT COUNT(*) INTO v_dup
    FROM teach
    WHERE idProfessor = NEW.idProfessor
      AND idSubject = NEW.idSubject;

    IF v_dup > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Duplicate assignment: this professor is already assigned to this subject.';
    END IF;

    -- 2. Get the semester of the subject being assigned
    SELECT semester INTO v_semester
    FROM subject
    WHERE idSubject = NEW.idSubject;

    -- Count how many subjects this professor teaches in that semester
    SELECT COUNT(*) INTO v_count
    FROM teach t
    JOIN subject s ON t.idSubject = s.idSubject
    WHERE t.idProfessor = NEW.idProfessor
      AND s.semester = v_semester;

    IF v_count >= 3 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot assign: professor already teaches 3 subjects in this semester.';
    END IF;
END //

DELIMITER ;


-- Test 1: Should succeed (2 + 1 = 3)
INSERT INTO teach (idProfessor, idSubject)
VALUES ('PR001', 'S301');

-- Test 2: Should fail (now at 3 for semester 1)
INSERT INTO teach (idProfessor, idSubject)
VALUES ('PR001', 'S302');

-- Test 3: Check duplicate
INSERT INTO teach (idProfessor, idSubject)
VALUES ('PR001', 'S301');
