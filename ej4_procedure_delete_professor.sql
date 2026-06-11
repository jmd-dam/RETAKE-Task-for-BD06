-- ============================================================
-- Exercise 4: Procedure - delete_professor
-- ============================================================

DELIMITER //

CREATE PROCEDURE delete_professor(IN p_idProfessor VARCHAR(10))
BEGIN
    DECLARE v_supervisor VARCHAR(10);
    DECLARE v_count INT;

    SELECT COUNT(*) INTO v_count
    FROM professor
    WHERE idProfessor = p_idProfessor;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Professor not found.';
    END IF;

    SELECT SupervisorId INTO v_supervisor
    FROM professor
    WHERE idProfessor = p_idProfessor;

    IF v_supervisor IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot delete professor: no supervisor assigned.';
    END IF;

    UPDATE subject
    SET coordinator = v_supervisor
    WHERE coordinator = p_idProfessor;

    UPDATE teach
    SET idProfessor = v_supervisor
    WHERE idProfessor = p_idProfessor;

    UPDATE professor
    SET SupervisorId = v_supervisor
    WHERE SupervisorId = p_idProfessor;

    DELETE FROM profContactPhone
    WHERE idProfessor = p_idProfessor;

    DELETE FROM professor
    WHERE idProfessor = p_idProfessor;
END //

DELIMITER ;

CALL delete_professor('PR999');

CALL delete_professor('PR001');  

CALL delete_professor('PR002');