/*
CREATE TABLE Schuljahr(
    schuljahr_ende DATE NOT NULL PRIMARY KEY,
    schuljahr_start DATE NOT NULL,
    bezeichnung VARCHAR(9) NOT NULL UNIQUE -- ZB 2026/27
    status ENUM(
        'aktuell',
        'zukunft',
        'beendet'
    ) NOT NULL DEFAULT 'zukunft'
) ENGINE=InnoDB;
*/

/*
UPDATE Schuljahr
SET status = 'aktuell'
WHERE schuljahr_ende = '2027-07-31';
*/

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_aktuelles_schuljahr;

DELIMITER //
CREATE PROCEDURE p_aktuelles_schuljahr(
    IN v_bezeichnung VARCHAR(9), 
    )
BEGIN
    UPDATE Schuljahr
    SET status = 'aktuell'
    WHERE bezeichnung = v_bezeichnung;
END //
DELIMITER;