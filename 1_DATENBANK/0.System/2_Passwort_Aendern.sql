/*
CREATE TABLE Benutzer(
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    passwort VARCHAR(255) NOT NULL,
    aktiv BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;
*/


USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_passwort_aendern;

DELIMITER //

CREATE PROCEDURE p_passwort_aendern(
    IN v_userid INT,
    IN v_passwort VARCHAR(100)
)
BEGIN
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
    SET passwort = v_passwort
    WHERE user_id = v_userid;

    COMMIT;
END //

DELIMITER ;