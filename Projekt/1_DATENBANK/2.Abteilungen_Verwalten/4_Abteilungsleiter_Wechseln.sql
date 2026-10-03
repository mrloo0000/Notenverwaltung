/*
CREATE TABLE Abteilung(
    abteilungs_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungsleiter_id INT DEFAULT NULL,
    bezeichnung VARCHAR(100) NOT NULL UNIQUE,

    CONSTRAINT fk_abteilungsleiter
        FOREIGN KEY (abteilungsleiter_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/
/*
CREATE PROCEDURE p_berechtigungen_entziehen(
    IN v_userid INT,
    IN v_abteilungsid INT,
    IN v_klassenid INT,
    IN v_unterrichtid INT,
    IN v_schuelerid INT,
    IN v_rolle VARCHAR(20)
)
*/

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_abteilungsleiter_wechseln;

DELIMITER //

CREATE PROCEDURE p_abteilungsleiter_wechseln(
    IN v_username VARCHAR(100),
    IN v_abteilungsid INT
)
BEGIN
    DECLARE v_abteilungsleiter_id INT;
    -- alter abteilungsleiter --
    DECLARE v_aa_userid INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (
    SELECT 1
    FROM Benutzer
    WHERE username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer existiert nicht.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM Abteilung A
        INNER JOIN Benutzer B
        ON A.abteilungsleiter_id = B.user_id
        WHERE A.abteilungs_id = v_abteilungsid
        AND B.username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer ist bereits Abteilungsleiter dieser Abteilung.';
    END IF;


    SELECT user_id
    INTO v_abteilungsleiter_id
    FROM Benutzer
    WHERE username = v_username;

    SELECT user_id
    INTO v_aa_userid
    FROM Berechtigung
    WHERE abteilungs_id = v_abteilungsid
    AND rolle = 'Abteilungsleiter';

    UPDATE Abteilung
    SET abteilungsleiter_id = v_abteilungsleiter_id
    WHERE abteilungs_id = v_abteilungsid;

    CALL p_berechtigungen_entziehen(v_aa_userid, v_abteilungsid, NULL, NULL, NULL, 'Abteilungsleiter');
    CALL p_berechtigungen_zuweisen (v_abteilungsleiter_id, v_abteilungsid, NULL, NULL, NULL, 'Abteilungsleiter');

    COMMIT;
END //

DELIMITER ;