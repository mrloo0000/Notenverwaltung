-- Alle aktiven Rollen eines benutzers anzeigen --
USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_benutzer_informationen;
CREATE VIEW v_benutzer_informationen AS
SELECT
user_id,
abteilungs_id, 
klassen_id, 
unterricht_id, 
schueler_id, 
rolle 
from Berechtigungen;


USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_benutzer_informationen;

DELIMITER //

CREATE PROCEDURE p_benutzer_informationen(
    IN v_userid INT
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
        abteilungs_id, 
        klassen_id, 
        unterricht_id, 
        schueler_id, 
        rolle 
    FROM v_benutzer_informationen
    WHERE user_id = v_userid;

END //

DELIMITER ;