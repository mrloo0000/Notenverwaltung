/*
CREATE TABLE Fach(
    fach_id INT AUTO_INCREMENT PRIMARY KEY,

    abteilungs_id INT NOT NULL,
    fachname VARCHAR(100) NOT NULL,

    CONSTRAINT uq_fach UNIQUE (abteilungs_id, fachname),

    CONSTRAINT fk_fach_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

-- Abteilungsleiter SCREEN:                                       --
-- vorhandene faecher in abteilung ausgeben JAVA                  --
-- fachname eingeben                                              --
-- Abteilungs_id ueber abteilungsleiter_id dem User zuordnen JAVA --

-- IN fachname, IN abteilungs_id --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_fach_anlegen;

DELIMITER //

CREATE PROCEDURE p_fach_anlegen(
    IN v_abteilungsid INT,
    IN v_fachname VARCHAR(100)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF EXISTS (
        SELECT 1
        FROM Fach
        WHERE abteilungs_id = v_abteilungsid
        AND fachname = v_fachname
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Fach existiert bereits in deiner Abteilung du hund.';
    END IF;

    INSERT INTO Fach (abteilungs_id, fachname)
    VALUES (v_abteilungsid, v_fachname);

    COMMIT;
END //

DELIMITER ;