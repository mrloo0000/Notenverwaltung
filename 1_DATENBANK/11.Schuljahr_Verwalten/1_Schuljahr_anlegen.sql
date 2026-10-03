/*
CREATE TABLE Schuljahr(
    schuljahr_ende DATE NOT NULL PRIMARY KEY,
    schuljahr_start DATE NOT NULL,
    bezeichnung VARCHAR(9) NOT NULL UNIQUE -- ZB 2026/27
    status ENUM(
        'aktuell',
        'zukunft',
        'vorbei'
    ) NOT NULL DEFAULT 'zukunft',
) ENGINE=InnoDB;
*/

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_schuljahr_anlegen;

DELIMITER //

CREATE PROCEDURE p_schuljahr_anlegen(
    IN v_schuljahrende DATE,
    IN v_schuljahrstart DATE,
    IN v_anfang_ende_kuerzel VARCHAR(9)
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
        FROM Schuljahr
        WHERE schuljahr_ende = v_schuljahrende
    ) THEN
        SIGNAL SQLSTATE '99999'
            SET MESSAGE_TEXT = 'Schuljahr existiert bereits.';
    END IF;

    INSERT INTO Schuljahr (schuljahr_ende, schuljahr_start, bezeichnung)
    VALUES (v_schuljahrende, v_schuljahrstart, v_anfang_ende_kuerzel);

    COMMIT;
END //

DELIMITER ;