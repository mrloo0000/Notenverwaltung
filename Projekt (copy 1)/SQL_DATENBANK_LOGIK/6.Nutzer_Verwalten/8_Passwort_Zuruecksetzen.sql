USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_passwort_zuruecksetzen;

DELIMITER //

CREATE PROCEDURE p_passwort_zuruecksetzen(
    IN v_userid INT,
)
BEGIN
    DECLARE defaultpsw VARCHAR(255);
    SET defaultpsw = 'abc123';
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (
        SELECT 1
        FROM Benutzer
        WHERE userid = v_userid
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Benutzername existiert nicht.';
    END IF;

    UPDATE Benutzer
    SET passwort = defaultpsw
    WHERE user_id = v_userid;

    COMMIT;
END //

DELIMITER ;