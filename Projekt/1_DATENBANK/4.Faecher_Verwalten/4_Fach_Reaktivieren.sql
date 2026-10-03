USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_fach_reaktivieren;

DELIMITER //

CREATE PROCEDURE p_fach_reaktivieren(
    IN v_fachid INT
)
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM Fach
        WHERE fach_id = v_fachid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Fach existiert nicht.';
    END IF;

    UPDATE Fach
    SET aktiv = TRUE
    WHERE fach_id = v_fachid;

END //

DELIMITER ;