/*
SPAETER UEBER CALLABLE STATEMENTS IN JAVA:

ADMINISTRATOR:
CALL p_berechtigung_pruefen(
    1,
    null,
    null,
    null,
    null,
    "Administrator"
);

ABTEILUNGSLEITER:
CALL p_berechtigung_pruefen(
    8,
    2,
    null,
    null,
    null,
    "Abteilungsleiter"
);

KLASSENLEHRER:
CALL p_berechtigung_pruefen(
    11,
    2,
    5,
    null,
    null,
    "Klassenlehrer"
);

FACHLEHRER:
CALL p_berechtigung_pruefen(
    17,
    2,
    5,
    14,
    null,
    "Fachlehrer"
);

SCHUELER:
CALL p_berechtigung_pruefen(
    30,
    2,
    5,
    null,
    30,
    "Schueler"
);
*/




USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_berechtigung_pruefen;

DELIMITER //

CREATE PROCEDURE p_berechtigung_pruefen(
    IN v_userid INT,
    IN v_abteilungsid INT,
    IN v_klassenid INT,
    IN v_unterrichtid INT,
    IN v_schuelerid INT,
    IN v_rolle VARCHAR(20)
)
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM Berechtigungen
        WHERE user_id = v_userid
          AND rolle = v_rolle
          AND (abteilungs_id = v_abteilungsid OR (abteilungs_id IS NULL AND v_abteilungsid IS NULL))
          AND (klassen_id = v_klassenid OR (klassen_id IS NULL AND v_klassenid IS NULL))
          AND (unterricht_id = v_unterrichtid OR (unterricht_id IS NULL AND v_unterrichtid IS NULL))
          AND (schueler_id = v_schuelerid OR (schueler_id IS NULL AND v_schuelerid IS NULL))
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Keine Berechtigung vorhanden.';
    END IF;

END //

DELIMITER ;