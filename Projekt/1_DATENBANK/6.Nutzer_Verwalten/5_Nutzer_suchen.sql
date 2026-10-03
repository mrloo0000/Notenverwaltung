/*generiert von KI basierend auf Benutzer und Berechtigungen und Schueler*/

USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_nutzer_suche;

CREATE VIEW v_nutzer_suche AS

SELECT
    B.user_id,
    B.username,
    BR.rolle,
    BR.abteilungs_id,
    BR.klassen_id,
    BR.unterricht_id,
    BR.schueler_id,
    S.vorname,
    S.nachname
FROM Benutzer B
LEFT JOIN Berechtigungen BR
    ON B.user_id = BR.user_id
LEFT JOIN Schueler S
    ON B.user_id = S.user_id;


USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_nutzer_suchen;

DELIMITER //

CREATE PROCEDURE p_nutzer_suchen(
    IN v_suchender_userid INT,
    IN v_suchbegriff VARCHAR(100)
)
BEGIN

    DECLARE v_rolle VARCHAR(20);
    DECLARE v_abteilungsid INT;
    DECLARE v_klassenid INT;


    /*
        Berechtigungen des eingeloggten Benutzers laden
    */
    SELECT 
        rolle,
        abteilungs_id,
        klassen_id
    INTO
        v_rolle,
        v_abteilungsid,
        v_klassenid
    FROM Berechtigungen
    WHERE user_id = v_suchender_userid
    LIMIT 1;


    /*
        Prüfen, ob Benutzer überhaupt eine Rolle besitzt
    */
    IF v_rolle IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Keine Berechtigung zur Benutzersuche vorhanden.';

    END IF;



    /*
        Administrator sieht alle Benutzer
    */
    IF v_rolle = 'Administrator' THEN

        SELECT DISTINCT
            V.user_id,
            V.username,
            V.rolle,
            V.abteilungs_id,
            V.klassen_id,
            V.unterricht_id,
            V.schueler_id,
            V.vorname,
            V.nachname

        FROM v_nutzer_suche V

        WHERE V.username LIKE CONCAT('%',v_suchbegriff,'%');


    /*
        Abteilungsleiter sieht nur seine Abteilung
    */
    ELSEIF v_rolle = 'Abteilungsleiter' THEN

        SELECT DISTINCT
            V.user_id,
            V.username,
            V.rolle,
            V.abteilungs_id,
            V.klassen_id,
            V.unterricht_id,
            V.schueler_id,
            V.vorname,
            V.nachname

        FROM v_nutzer_suche V

        WHERE V.username LIKE CONCAT('%',v_suchbegriff,'%')
        AND V.abteilungs_id = v_abteilungsid;



    /*
        Klassenlehrer sieht nur seine Klasse
    */
    ELSEIF v_rolle = 'Klassenlehrer' THEN

        SELECT DISTINCT
            V.user_id,
            V.username,
            V.rolle,
            V.abteilungs_id,
            V.klassen_id,
            V.unterricht_id,
            V.schueler_id,
            V.vorname,
            V.nachname

        FROM v_nutzer_suche V

        WHERE V.username LIKE CONCAT('%',v_suchbegriff,'%')
        AND V.klassen_id = v_klassenid;



    /*
        Fachlehrer und Schüler dürfen nicht suchen
    */
    ELSE

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Diese Rolle darf keine Benutzer suchen.';

    END IF;

END //

DELIMITER ;