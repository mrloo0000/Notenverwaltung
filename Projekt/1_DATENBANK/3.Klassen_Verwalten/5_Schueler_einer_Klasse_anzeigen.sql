/*
CREATE TABLE Schueler(
    schueler_id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT NOT NULL,
    klassen_id INT DEFAULT NULL,

    vorname VARCHAR(100) NOT NULL,
    nachname VARCHAR(100) NOT NULL,

    CONSTRAINT uq_schueler_user UNIQUE(user_id),

    CONSTRAINT fk_schueler_user
        FOREIGN KEY (user_id)
        REFERENCES Benutzer(user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_schueler_klasse
        FOREIGN KEY (klassen_id)
        REFERENCES Klasse(klassen_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/


USE Notenverwaltung_DB;
DROP VIEW IF EXISTS v_schueler_einer_klasse_anzeigen;

CREATE VIEW v_schueler_einer_klasse_anzeigen As 
    SELECT 
    K.klassen_id,  
    K.klassenname,
    S.schueler_id
    S.klassen_id
    S.vorname
    S.nachname
    FROM SCHUELER
    INNER JOIN KLASSE
    USING(klassen_id);

DROP PROCEDURE IF EXISTS p_schueler_einer_klassen_anzeigen;

DELIMITER //
CREATE PROCEDURE p_schueler_einer_klassen_anzeigen(
    IN v_klassenid
)
BEGIN

    IF NOT EXISTS(
        SELECT 1
        FROM Schueler
        WHERE klassen_id = v_klassenid
    )THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Klasse enthaelt noch keine Schueler.';
    END IF;

    SELECT
    K.klassen_id,  
    K.klassenname,
    S.schueler_id
    S.klassen_id
    S.vorname
    S.nachname
    FROM v_schueler_einer_klasse_anzeigen
    WHERE K.klassen_id = v_klassenid
    GROUP BY nachname;
END //
DELIMITER;