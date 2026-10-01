/*
CREATE PROCEDURE p_berechtigungen_entziehen(
    IN v_userid INT,
    IN v_abteilungsid INT,
    IN v_klassenid INT,
    IN v_unterrichtid INT,
    IN v_schuelerid INT,
    IN v_rolle VARCHAR(20)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (
        SELECT 1
        FROM Berechtigungen
        WHERE user_id = v_userid
          AND (abteilungs_id = v_abteilungsid OR (abteilungs_id IS NULL AND v_abteilungsid IS NULL))
          AND (klassen_id = v_klassenid OR (klassen_id IS NULL AND v_klassenid IS NULL))
          AND (unterricht_id = v_unterrichtid OR (unterricht_id IS NULL AND v_unterrichtid IS NULL))
          AND (schueler_id = v_schuelerid OR (schueler_id IS NULL AND v_schuelerid IS NULL))
          AND rolle = v_rolle
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Berechtigung existiert nicht.';
    END IF;

    DELETE FROM Berechtigungen
    WHERE user_id = v_userid
      AND (abteilungs_id = v_abteilungsid OR (abteilungs_id IS NULL AND v_abteilungsid IS NULL))
      AND (klassen_id = v_klassenid OR (klassen_id IS NULL AND v_klassenid IS NULL))
      AND (unterricht_id = v_unterrichtid OR (unterricht_id IS NULL AND v_unterrichtid IS NULL))
      AND (schueler_id = v_schuelerid OR (schueler_id IS NULL AND v_schuelerid IS NULL))
      AND rolle = v_rolle;

    COMMIT;

END //

DELIMITER ;
*/


-- abteilungsleiter enfernen und abteilung deaktivieren aktiv= false --

USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_abteilung_deaktivieren;

DELIMITER //

CREATE PROCEDURE p_abteilung_deaktivieren(
    IN v_abteilungs_id INT
)
BEGIN
    DECLARE v_userid INT DEFAULT NULL;

    IF NOT EXISTS (
        SELECT 1
        FROM Abteilung
        WHERE abteilungs_id = v_abteilungs_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Abteilung existiert nicht.';
    END IF;

    SELECT abteilungsleiter_id
    INTO v_userid
    FROM Abteilung
    WHERE abteilungs_id = v_abteilungs_id;

    IF v_userid IS NOT NULL THEN
        CALL p_berechtigungen_entziehen(
            v_userid,
            v_abteilungs_id,
            NULL,
            NULL,
            NULL,
            'Abteilungsleiter'
        );
    END IF;

    UPDATE Abteilung
    SET aktiv = FALSE,
        abteilungsleiter_id = NULL
    WHERE abteilungs_id = v_abteilungs_id;

END //

DELIMITER ;