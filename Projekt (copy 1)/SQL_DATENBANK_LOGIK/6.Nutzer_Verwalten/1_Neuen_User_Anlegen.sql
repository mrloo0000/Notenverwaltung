/*
CREATE TABLE Benutzer(
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    passwort VARCHAR(255) NOT NULL
) ENGINE=InnoDB;
*/

-- jeder nutzer ist ein mitarbeiter, AUSNAHME: Schueler --
-- ADMINSCREEN:                --
-- username, passwort eingeben --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_benutzer_anlegen;

DELIMITER //

CREATE PROCEDURE p_benutzer_anlegen(
    IN v_username VARCHAR(100),
    IN v_passwort VARCHAR(100)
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
        FROM Benutzer
        WHERE username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Benutzername existiert bereits.';
    END IF;

    INSERT INTO Benutzer (username, passwort)
    VALUES (v_username, v_passwort);

    COMMIT;
END //

DELIMITER ;