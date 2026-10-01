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
DROP VIEW IF EXISTS v_faecher_anzeigen;

CREATE VIEW v_faecher_anzeigen As 
    SELECT 
    fach_id, 
    abteilungs_id, 
    fachname,  
    aktiv
    FROM Fach;

DROP PROCEDURE IF EXISTS p_faecher_anzeigen;

DELIMITER //
CREATE PROCEDURE p_faecher_anzeigen(
    IN v_abteilungsid
)
BEGIN

    IF NOT EXISTS(
        SELECT 1
        FROM Fach
        WHERE abteilungs_id = v_abteilungsid
    )THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Abteilung enthaelt noch keine Faecher lol.';
    END IF;

    SELECT
    fach_id, 
    abteilungs_id, 
    fachname,  
    aktiv
    FROM v_faecher_anzeigen
    WHERE abteilungs_id = v_abteilungsid
    GROUP BY fachname;
END //
DELIMITER;