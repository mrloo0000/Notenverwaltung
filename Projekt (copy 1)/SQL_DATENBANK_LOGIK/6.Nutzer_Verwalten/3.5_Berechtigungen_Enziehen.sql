USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_berechtigungen_entziehen;

DELIMITER //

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