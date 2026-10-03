/*
CREATE TABLE Klasse(
    klassen_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungs_id INT NOT NULL,
    klassenlehrer_id INT DEFAULT NULL,
    klassenname VARCHAR(20) NOT NULL,

    CONSTRAINT uq_klasse UNIQUE (abteilungs_id, klassenname),

    CONSTRAINT fk_klasse_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_klasse_lehrer
        FOREIGN KEY (klassenlehrer_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

-- Abteilungsleiterscreen:         --
-- klassenname vergeben                                                  --
-- abteilungsid setzen ueber abteilung abteilungsleiter_id des Benutzers JAVA --

-- IN klassenname, IN abteilungs_id --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_klasse_anlegen;

DELIMITER //

CREATE PROCEDURE p_klasse_anlegen(
    IN v_klassenname VARCHAR(100), 
    IN v_abteilungsid INT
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
        FROM Klasse
        INNER JOIN Abteilung
        USING(abteilungs_id)
        WHERE klassenname = v_klassenname
        AND abteilungs_id = v_abteilungsid
    ) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Klasse existiert bereits.';
    END IF;

    INSERT INTO Klasse (klassenname, abteilungs_id)
    VALUES (v_klassenname, v_abteilungsid);

    COMMIT;
END //

DELIMITER ;
