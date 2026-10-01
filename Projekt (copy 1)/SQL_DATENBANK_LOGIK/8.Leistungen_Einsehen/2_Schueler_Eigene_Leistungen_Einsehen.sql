-- VIEW --
USE Notenverwaltung_DB
DROP VIEW IF EXISTS v_sch_leistungen_uebersicht;
CREATE VIEW v_sch_leistungen_uebersicht AS

SELECT
    L.schueler_id,
    K.klassenname,
    S.vorname,
    S.nachname,
    L.leistungsnote,
    L.gewichtung,
    L.datum,
    U.fach_id,
    F.fachname

FROM Leistungen L

JOIN Unterricht U
    ON L.unterricht_id = U.unterricht_id

JOIN Fach F
    ON U.fach_id = F.fach_id

JOIN Klasse K
    ON U.klassen_id = K.klassen_id

JOIN Schueler S
    ON L.schueler_id = S.schueler_id;


DROP PROCEDURE IF EXISTS p_schueler_leistungen_anzeigen;
DELIMITER //

CREATE PROCEDURE p_schueler_leistungen_anzeigen(
    IN v_userid INT
)
BEGIN

    DECLARE v_schuelerid INT;
    DECLARE v_quartal_start DATE;
    DECLARE v_quartal_ende DATE;



-- Schueler-ID ueber Benutzer-ID ermitteln --


    SELECT schueler_id
    INTO v_schuelerid
    FROM Schueler
    WHERE user_id = v_userid;

-- pruefen ob Benutzer ueberhaupt Schueler ist --

    IF v_schuelerid IS NULL THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer ist kein Schueler.';

    END IF;




-- aktuelles Quartal bestimmen --


    SET v_quartal_start =
        CASE
            WHEN MONTH(CURDATE()) BETWEEN 1 AND 3
                THEN MAKEDATE(YEAR(CURDATE()),1)

            WHEN MONTH(CURDATE()) BETWEEN 4 AND 6
                THEN DATE_ADD(MAKEDATE(YEAR(CURDATE()),1), INTERVAL 3 MONTH)

            WHEN MONTH(CURDATE()) BETWEEN 7 AND 9
                THEN DATE_ADD(MAKEDATE(YEAR(CURDATE()),1), INTERVAL 6 MONTH)

            ELSE DATE_ADD(MAKEDATE(YEAR(CURDATE()),1), INTERVAL 9 MONTH)
        END;


    SET v_quartal_ende =
        DATE_ADD(v_quartal_start, INTERVAL 3 MONTH);

-- eigene Leistungen anzeigen --

    SELECT

        klassenname,
        vorname,
        nachname,
        fach_id,
        fachname,
        leistungsnote,
        gewichtung,
        datum

    FROM v_leistungen_uebersicht

    WHERE schueler_id = v_schuelerid

    AND datum >= v_quartal_start
    AND datum < v_quartal_ende

    ORDER BY datum;


END //

DELIMITER ;