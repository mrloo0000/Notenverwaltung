/*
CREATE TABLE Klasse(
    klassen_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungs_id INT DEFAULT NULL,
    klassenlehrer_id INT DEFAULT NULL,
    klassenname VARCHAR(20) NOT NULL,

    CONSTRAINT uq_klasse UNIQUE (abteilungs_id, klassenname),

    CONSTRAINT fk_klasse_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE,

    CONSTRAINT fk_klasse_lehrer
        FOREIGN KEY (klassenlehrer_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/


-- Abteilungsleiterscreen:                                     --
-- klassen_id von klasse_anlegen in var zwischenspeichern JAVA --
-- klassenlehrer zuweisen                     --
-- berechtigungen setzen proceduere aufrufen  --
-- IN username von klassenlehrer, klassen_id  --
-- pruefen ob user existiert                  --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_klassenlehrer_zuweisen;

DELIMITER //

CREATE PROCEDURE p_klassenlehrer_zuweisen(
    IN v_klassenid INT,
    IN v_username VARCHAR(100)
)
BEGIN
    DECLARE v_klassenlehrer_id INT;
    DECLARE v_abteilungsid INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF NOT EXISTS (
    SELECT 1
    FROM Benutzer
    WHERE username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer existiert nicht.';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM Klasse K
        INNER JOIN Benutzer B
        ON K.klassenlehrer_id = B.user_id
        WHERE klassen_id = v_klassenid
        AND B.username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer ist bereits Klassenlehrer dieser Klasse.';
    END IF;


    SELECT user_id
    INTO v_klassenlehrer_id
    FROM Benutzer
    WHERE username = v_username;

    SELECT abteilungs_id
    INTO v_abteilungsid
    FROM Klasse
    WHERE klassen_id = v_klassenid;

    UPDATE Klasse
    SET klassenlehrer_id = v_klassenlehrer_id
    WHERE klassen_id = v_klassenid;

    CALL p_berechtigungen_zuweisen (v_klassenlehrer_id, v_abteilungsid, v_klassenid, NULL, NULL, 'Klassenlehrer');

    COMMIT;
END //

DELIMITER ;