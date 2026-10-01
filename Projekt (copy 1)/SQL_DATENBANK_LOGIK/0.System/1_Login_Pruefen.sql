
-- Userid ausgeben aufgrund von username und passwort fuer Frontend
USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_login_userid_pruefen;

DELIMITER //

CREATE PROCEDURE p_login_userid_pruefen(
    IN v_username VARCHAR(100),
    IN v_passwort VARCHAR(255)
)
BEGIN
    DECLARE v_userid INT DEFAULT NULL;

    SELECT user_id
    INTO v_userid
    FROM Benutzer
    WHERE username = v_username
      AND passwort = v_passwort
      AND aktiv = TRUE;

    IF v_userid IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzername oder Passwort falsch.';
    END IF;

    SELECT v_userid AS user_id; -- resultSet in JAVA rs ueber executeQuery

END //

DELIMITER ;