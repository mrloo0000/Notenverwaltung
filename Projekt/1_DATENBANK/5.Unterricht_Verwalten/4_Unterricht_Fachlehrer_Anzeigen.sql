USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_unterricht_fachlehrer_anzeigen;

CREATE VIEW v_unterricht_fachlehrer_anzeigen As 
    SELECT
    A.bezeichnung,
    A.abteilungs_id,
    K.klassen_id,
    U.unterricht_id,
    U.klassen_id,
    U.fach_id,
    U.fachlehrer_id,
    B.username,
    B.user_id
    FROM Unterricht U
    INNER JOIN Benutzer B
    ON U.fachlehrer_id = B.user_id
    INNER JOIN Klasse K
    USING(klassen_id)
    INNER JOIN Abteilung A 
    USING(abteilungs_id)

DROP PROCEDURE IF EXISTS p_unterricht_fachlehrer_anzeigen;

DELIMITER //
CREATE PROCEDURE p_unterricht_fachlehrer_anzeigen(
    IN v_klassenid INT,
    IN v_abteilungsid INT
)
BEGIN

    IF NOT EXISTS(
        SELECT 1
        FROM Unterricht
        WHERE klassen_id = v_klassenid
    )THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Klasse hat keine Unterrichtseinheiten zugeteilt lol.';
    END IF;

    SELECT
    A.bezeichnung,
    A.abteilungs_id,
    K.klassen_id,
    U.unterricht_id,
    U.klassen_id,
    U.fach_id,
    U.fachlehrer_id,
    B.username,
    B.user_id
    FROM v_unterricht_fachlehrer_anzeigen
    WHERE A.abteilungs_id = v_abteilungsid
    AND K.klassen_id = v_klassenid
    GROUP BY B.username;
END //
DELIMITER;