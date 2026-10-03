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

DROP PROCEDURE IF EXISTS p_klasse_deaktivieren;

DELIMITER //

CREATE PROCEDURE p_klasse_deaktivieren(
    IN v_klassenid INT
)
BEGIN
    DECLARE v_userid INT DEFAULT NULL;
    DECLARE v_abteilungsid INT DEFAULT NULL;

    IF NOT EXISTS (
        SELECT 1
        FROM Klasse
        WHERE klassen_id = v_klassenid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Klasse existiert nicht.';
    END IF;

    SELECT klassenlehrer_id
    INTO v_userid
    FROM Klasse
    WHERE klassen_id = v_klassenid;

    SELECT A.abteilungs_id
    INTO v_abteilungsid
    FROM Klasse K
    INNER JOIN Abteilung A
    USING(abteilungs_id)
    WHERE K.klassen_id = v_klassenid;

    IF v_userid IS NOT NULL THEN
        CALL p_berechtigungen_entziehen(
            v_userid,
            v_abteilungsid,
            v_klassenid,
            NULL,
            NULL,
            'Klassenlehrer'
        );
    END IF;

    UPDATE Klasse
    SET aktiv = FALSE,
        klassenlehrer_id = NULL
    WHERE klassen_id = v_klassenid;

END //

DELIMITER ;