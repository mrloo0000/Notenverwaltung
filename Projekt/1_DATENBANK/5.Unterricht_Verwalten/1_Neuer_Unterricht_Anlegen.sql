/*
CREATE TABLE Unterricht(
    unterricht_id INT AUTO_INCREMENT PRIMARY KEY,

    klassen_id INT NOT NULL,
    fach_id INT NOT NULL,
    fachlehrer_id INT DEFAULT NULL,

    CONSTRAINT uq_unterricht UNIQUE (klassen_id, fach_id),

    CONSTRAINT fk_unterricht_klasse
        FOREIGN KEY (klassen_id)
        REFERENCES Klasse(klassen_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_unterricht_fach
        FOREIGN KEY (fach_id)
        REFERENCES Fach(fach_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_unterricht_lehrer
        FOREIGN KEY (fachlehrer_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

-- Abteilungsleiterscreen:                --
-- klassennamen und ids ausgeben JAVA     --
-- faecher der abteilung und ids ausgeben --
-- klasse eingeben                        --
-- fach eingeben                          --

-- IN klassen_id, IN fach_id --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_unterricht_anlegen;

DELIMITER //

CREATE PROCEDURE p_unterricht_anlegen(
    IN v_klassenid INT, 
    IN v_fachid INT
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
        FROM Unterricht 
        WHERE klassen_id = v_klassenid
        AND fach_id = v_fachid
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Unterricht existiert bereits.';
    END IF;

    INSERT INTO Unterricht (klassen_id, fach_id)
    VALUES (v_klassenid, v_fachid);

    COMMIT;
END //

DELIMITER ;
