USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_aktive_rollen;

DELIMITER //

CREATE PROCEDURE p_aktive_rollen(
    IN v_user_id INT
)
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM Berechtigungen
        WHERE user_id = v_userid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Keine Berechtigung vorhanden.';
    END IF;

    SELECT
        user_id,
        abteilungs_id,
        klassen_id,
        unterricht_id,
        schueler_id,
        rolle
    FROM Berechtigungen
    WHERE user_id = v_user_id
    ORDER BY rolle;

END //

DELIMITER ;