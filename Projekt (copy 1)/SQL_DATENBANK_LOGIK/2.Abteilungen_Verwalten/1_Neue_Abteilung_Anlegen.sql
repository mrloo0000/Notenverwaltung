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

-- Adminscreen:                                              --
-- abteilungsbezeichnung setzen                              --
-- IN bezeichnung --


USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_abteilung_anlegen;

DELIMITER //

CREATE PROCEDURE p_abteilung_anlegen(
    IN v_abteilungsbezeichnung VARCHAR(100)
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
        FROM Abteilung
        WHERE bezeichnung = v_abteilungsbezeichnung
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Abteilung existiert bereits.';
    END IF;

    INSERT INTO Abteilung (bezeichnung)
    VALUES (v_abteilungsbezeichnung);

    COMMIT;
END //

DELIMITER ;