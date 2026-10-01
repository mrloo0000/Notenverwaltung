/*
CREATE TABLE Fach(
    fach_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungs_id INT NOT NULL,
    fachname VARCHAR(100) NOT NULL,
    aktiv BOOLEAN DEFAULT TRUE,

    CONSTRAINT uq_fach UNIQUE (abteilungs_id, fachname),

    CONSTRAINT fk_fach_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_fach_deaktivieren;

DELIMITER //

CREATE PROCEDURE p_fach_deaktivieren(
    IN v_fachid INT
)
BEGIN

    IF NOT EXISTS (
        SELECT 1
        FROM Fach
        WHERE fach_id = v_fachid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Fach existiert nicht.';
    END IF;

    UPDATE Fach
    SET aktiv = FALSE                  -- Unterricht muss prufen ob Fach aktiv ist --
    WHERE fach_id = v_fachid;

END //

DELIMITER ;