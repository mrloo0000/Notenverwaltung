/*
CREATE TABLE Unterricht(
    unterricht_id INT AUTO_INCREMENT PRIMARY KEY,
    klassen_id INT NOT NULL,
    fach_id INT NOT NULL,
    fachlehrer_id INT DEFAULT NULL,
    aktiv BOOLEAN DEFAULT TRUE,

    CONSTRAINT uq_unterricht UNIQUE (klassen_id, fach_id),

    CONSTRAINT fk_unterricht_klasse
        FOREIGN KEY (klassen_id)
        REFERENCES Klasse(klassen_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_unterricht_fach
        FOREIGN KEY (fach_id)
        REFERENCES Fach(fach_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_unterricht_lehrer
        FOREIGN KEY (fachlehrer_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;

 klassen_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungs_id INT NOT NULL,
    klassenlehrer_id INT DEFAULT NULL,
    klassenname VARCHAR(20) NOT NULL,
    aktiv BOOLEAN DEFAULT TRUE,
*/


USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_unterricht_klassen_anzeigen;

CREATE VIEW v_unterricht_klassen_anzeigen As 
    SELECT
    A.bezeichnung,
    A.abteilungs_id,
    U.unterricht_id,
    U.klassen_id,
    U.fach_id,
    U.fachlehrer_id,
    U.aktiv,
    K.klassen_id,
    K.klassenlehrer_id,
    K.klassenname,
    K.abteilungs_id
    FROM Unterricht U
    INNER JOIN Klasse K
    USING(klassen_id)
    INNER JOIN Abteilung A
    USING(abteilungs_id);

DROP PROCEDURE IF EXISTS p_unterricht_klassen_anzeigen;

DELIMITER //
CREATE PROCEDURE p_unterricht_klassen_anzeigen(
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
    U.unterricht_id,
    U.klassen_id,
    U.fach_id,
    U.fachlehrer_id,
    U.aktiv,
    K.klassen_id,
    K.klassenlehrer_id,
    K.klassenname,
    K.abteilungs_id
    FROM v_unterricht_klassen_anzeigen
    WHERE A.abteilungs_id = v_abteilungsid
    AND K.klassen_id = v_klassenid
    GROUP BY klassenname;
END //
DELIMITER;