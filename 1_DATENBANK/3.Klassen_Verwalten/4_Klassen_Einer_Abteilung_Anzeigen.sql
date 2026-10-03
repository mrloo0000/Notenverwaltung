/*
CREATE TABLE Abteilung(
    abteilungs_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungsleiter_id INT DEFAULT NULL,
    bezeichnung VARCHAR(100) NOT NULL UNIQUE,
    aktiv BOOLEAN DEFAULT TRUE,

    CONSTRAINT fk_abteilungsleiter
        FOREIGN KEY (abteilungsleiter_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/
/*
CREATE TABLE Klasse(
    klassen_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungs_id INT NOT NULL,
    klassenlehrer_id INT DEFAULT NULL,
    klassenname VARCHAR(20) NOT NULL,
    aktiv BOOLEAN DEFAULT TRUE,

    CONSTRAINT uq_klasse UNIQUE (abteilungs_id, klassenname),

    CONSTRAINT fk_klasse_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_klasse_lehrer
        FOREIGN KEY (klassenlehrer_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_klassen_anzeigen;

CREATE VIEW v_klassen_anzeigen As 
    SELECT 
    klassen_id, 
    abteilungs_id, 
    klassenlehrer_id, 
    klassenname, 
    aktiv
    FROM Klasse;

DROP PROCEDURE IF EXISTS p_klassen_anzeigen;

DELIMITER //
CREATE PROCEDURE p_klassen_anzeigen(
    IN v_abteilungsid
)
BEGIN

    IF NOT EXISTS(
        SELECT 1
        FROM Klasse
        WHERE abteilungs_id = v_abteilungsid
    )THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Abteilung enthaelt noch keine Klassen lol.';
    END IF;

    SELECT
    klassen_id, 
    abteilungs_id, 
    klassenlehrer_id, 
    klassenname, 
    aktiv
    FROM v_klassen_anzeigen
    WHERE abteilungs_id = v_abteilungsid
    GROUP BY klassenname;
END //
DELIMITER;