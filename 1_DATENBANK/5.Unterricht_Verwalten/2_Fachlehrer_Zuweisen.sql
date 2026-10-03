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

-- Abteilungsleiterscreen:                                                         --
-- unterrichtid anlegen in var zwischenspeichern JAVA--
-- klasse eingeben und fach eingeben                                               --

-- IN uq_unterricht, IN Fachlehrer username --
-- procedure berechtigungen setzen aufrufen --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_fachlehrer_zuweisen;

DELIMITER //

CREATE PROCEDURE p_fachlehrer_zuweisen(
    IN v_unterrichtid INT,
    IN v_username VARCHAR(100)
)
BEGIN
    DECLARE v_klassenid INT;
    DECLARE v_fachid INT;
    DECLARE v_abteilungsid INT;
    DECLARE v_userid INT;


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
        FROM Unterricht U
        INNER JOIN Benutzer B
        ON U.fachlehrer_id = B.user_id
        WHERE U.unterricht_id = v_unterrichtid
        AND B.username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer ist bereits Fachlehrer dieser Klasse im ausgewaehltem Fach.';
    END IF;


    SELECT user_id
    INTO v_userid
    FROM Benutzer
    WHERE username = v_username;

    SELECT U.klassen_id, U.fach_id, K.abteilungs_id
    INTO v_klassenid, v_fachid, v_abteilungsid
    FROM Unterricht U
    JOIN Klasse K
    ON U.klassen_id = K.klassen_id
    WHERE U.unterricht_id = v_unterrichtid;

    UPDATE Unterricht
    SET fachlehrer_id = v_userid
    WHERE unterricht_id = v_unterrichtid;

    CALL p_berechtigungen_zuweisen (v_userid, v_abteilungsid, v_klassenid, v_unterrichtid, NULL, 'Fachlehrer');

    COMMIT;
END //

DELIMITER ;