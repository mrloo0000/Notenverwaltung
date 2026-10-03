/*
CREATE TABLE Benutzer(
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    passwort VARCHAR(255) NOT NULL
) ENGINE=InnoDB;
*/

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

-- ADMINSCREEN:                  --
-- user_id in var speichern JAVA --
-- Ausgabe: Klassen in abteilung JAVA --
-- IN user_id, IN klassen_id, IN vorname, IN nachname --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_schueler_anlegen;

DELIMITER //

CREATE PROCEDURE p_schueler_anlegen(
    IN v_userid INT,
    IN v_klassenid INT,
    IN v_vorname VARCHAR(100),
    IN v_nachname VARCHAR(100)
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
        FROM Schueler
        WHERE user_id = v_userid
        AND klassen_id = v_klassenid
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Schueler existiert bereits in der Klasse.';
    END IF;

    INSERT INTO Schueler (user_id, klassen_id, vorname, nachname)
    VALUES (v_userid, v_klassenid, v_vorname, v_nachname);

    COMMIT;
END //

DELIMITER ;