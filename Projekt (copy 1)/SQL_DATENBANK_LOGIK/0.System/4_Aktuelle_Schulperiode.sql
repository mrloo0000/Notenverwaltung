-- view -- 
USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_aktuelle_schulperiode;

CREATE VIEW v_aktuelle_schulperiode AS

SELECT
    sj.schuljahr_start,
    sj.schuljahr_ende,
    sj.bezeichnung AS schuljahr,

    hj.halbjahr_id,
    hj.halbjahr_nummer,
    hj.halbjahr_ende,

    hj.abteilungs_id,
    hj.klassen_id

FROM Schuljahr sj

INNER JOIN Halbjahr hj
    ON sj.schuljahr_ende = hj.schuljahr_ende

WHERE sj.status = 'aktuell';


-- procedure zum view aufrufen
USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_aktuelle_schulperiode;

DELIMITER //

CREATE PROCEDURE p_aktuelle_schulperiode()
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM v_aktuelle_schulperiode
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Keine aktuelle Schulperiode vorhanden.';

    END IF;


    SELECT
        schuljahr_start,
        schuljahr_ende,
        schuljahr,
        halbjahr_id,
        halbjahr_nummer,
        halbjahr_ende,
        abteilungs_id,
        klassen_id

    FROM v_aktuelle_schulperiode

    ORDER BY
        halbjahr_nummer,
        abteilungs_id,
        klassen_id;

END //

DELIMITER ;