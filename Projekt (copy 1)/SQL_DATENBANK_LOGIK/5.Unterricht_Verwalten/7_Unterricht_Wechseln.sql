-- bestehenden unterricht von klasse ita41 zb zu ita45 verschieben wen neue klasse aber gleicher unterricht --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_unterricht_wechseln;

DELIMITER //

CREATE PROCEDURE p_unterricht_wechseln(
    IN v_unterrichtid INT,
    IN v_fachlehrerid INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF EXISTS (
        SELECT 1
        FROM Unterricht 
        WHERE unterricht_id = v_unterrichtid
        AND fachlehrerid = v_fachlehrerid
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unterricht existiert bereits so, keine aenderung.';
    END IF;

    UPDATE Unterricht
    SET fachlehrerid = v_fachlehrerid
    WHERE unterricht_id = v_unterrichtid;

    COMMIT;
END //

DELIMITER ;