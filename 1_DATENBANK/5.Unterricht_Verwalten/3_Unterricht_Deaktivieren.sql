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
*/

USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_unterricht_deaktivieren;

DELIMITER //

CREATE PROCEDURE p_unterricht_deaktivieren(
    IN v_klassenid INT,
    IN v_fachid INT
)
BEGIN
    DECLARE v_unterrichtid INT DEFAULT NULL;
    DECLARE v_fachlehrerid INT DEFAULT NULL;
    DECLARE v_abteilungsid INT DEFAULT NULL;

    IF NOT EXISTS (
        SELECT 1
        FROM Unterricht
        WHERE klassen_id = v_klassenid
        AND fach_id = v_fachid
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Unterricht existiert nicht.';
    END IF;

    SELECT fachlehrer_id
    INTO v_fachlehrerid
    FROM Unterricht
    WHERE klassen_id = v_klassenid
    AND fach_id = v_fachid;

    SELECT unterricht_id
    INTO v_unterrichtid
    FROM Unterricht
    WHERE klassen_id = v_klassenid
    AND fach_id = v_fachid;

    SELECT abteilungs_id
    INTO v_abteilungsid
    FROM Klasse
    WHERE klassen_id = v_klassenid;

    IF v_userid IS NOT NULL THEN
        CALL p_berechtigungen_entziehen(
            v_fachlehrerid,
            v_abteilungsid,
            v_klassenid,
            v_fachid,
            NULL,
            'Fachlehrer'
        );
    END IF;

    UPDATE Unterricht
    SET aktiv = FALSE,
        fachlehrer_id = NULL
    WHERE unterricht_id = v_unterrichtid;

END //

DELIMITER ;