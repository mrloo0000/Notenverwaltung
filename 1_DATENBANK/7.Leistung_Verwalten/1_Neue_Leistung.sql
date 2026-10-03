/*
CREATE TABLE Leistungen(
    leistungs_id INT AUTO_INCREMENT PRIMARY KEY,

    unterricht_id INT NOT NULL,
    schueler_id INT NOT NULL,

    leistungsnote DECIMAL(2,1) NOT NULL,
    gewichtung DECIMAL(4,3) NOT NULL,

    datum DATE NOT NULL,

    CONSTRAINT chk_note
        CHECK (leistungsnote BETWEEN 1.0 AND 6.0),

    CONSTRAINT chk_gewichtung
        CHECK (gewichtung IN (0.125, 0.25)),

    CONSTRAINT fk_leistung_unterricht
        FOREIGN KEY (unterricht_id)
        REFERENCES Unterricht(unterricht_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_leistung_schueler
        FOREIGN KEY (schueler_id)
        REFERENCES Schueler(schueler_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

-- unterricht = Leistung JOIN Unterricht JOIN berechtigung fach_id von Unterricht.unterricht_id -> unterricht_id JAVA--
-- Leistungsarten(Klassenarbeit1 oder sonstige leistung2) ausgeben und input in JAVA --

-- Fachlehrerscreen:                                    --
-- schueler namen und vornamen mit schueler_id ausgeben -- 
-- IN unterricht_id, schueler_id, IN note, IN gewichtung --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_leistungs_eintrag;

DELIMITER //

CREATE PROCEDURE p_leistungs_eintrag(
    IN v_unterrichtid INT,
    IN v_schuelerid INT,
    IN v_note DECIMAL(2,1),
    IN v_gewichtung DECIMAL(4,3)
)
BEGIN

    DECLARE v_datum DATE;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    SET v_datum = CURDATE();

    START TRANSACTION;

    IF EXISTS (
        SELECT 1
        FROM Leistung
        WHERE unterricht_id = v_unterrichtid
        AND schueler_id = v_schuelerid
        AND gewichtung = v_gewichtung
        AND datum = v_datum
    ) THEN
        SIGNAL SQLSTATE '69666'
            SET MESSAGE_TEXT = 'Leistung wurde bereits eingetragen, Doppeleintraege sind illegal du machthungriger hugo.';
    END IF;

    INSERT INTO Leistung (unterricht_id, schueler_id, note, gewichtung, datum)
    VALUES (v_unterrichtid, v_schuelerid, v_note, v_gewichtung, v_datum);

    COMMIT;
END //

DELIMITER ;