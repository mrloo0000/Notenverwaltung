USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_benutzer_deaktivieren;

DELIMITER //

CREATE PROCEDURE p_benutzer_deaktivieren(
    IN v_username VARCHAR(100)
)
BEGIN
    DECLARE v_userid INT;

    SELECT user_id
    INTO v_userid
    FROM Benutzer
    WHERE username = v_username;

    IF NOT EXISTS (
        SELECT 1
        FROM Benutzer
        WHERE user_id = v_userid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer existiert nicht.';
    END IF;

    UPDATE Benutzer
    SET aktiv = FALSE                  -- Klasse muss prufen ob Benutzer aktiv ist --
    WHERE user_id = v_userid;

    -- CALL p_berechtigungen_entziehen(v_userid, v_abteilungsid, v_klassenid, v_unterrichtid, NULL, 'NULL-human');

END //

DELIMITER ;