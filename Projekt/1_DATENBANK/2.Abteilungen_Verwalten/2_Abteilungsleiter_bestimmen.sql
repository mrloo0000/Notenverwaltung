/*
CREATE TABLE Abteilung(
    abteilungs_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungsleiter_id INT DEFAULT NULL,
    bezeichnung VARCHAR(100) NOT NULL UNIQUE,

    CONSTRAINT fk_abteilungsleiter
        FOREIGN KEY (abteilungsleiter_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/
/*
/* 
CREATE TABLE Berechtigungen(
    berechtigungs_id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT NOT NULL,           -- Administrator user_id = 1                                                              --
    abteilungs_id INT DEFAULT NULL,     -- Administrator = null,                                                                  -- 
    klassen_id INT DEFAULT NULL,        -- Administrator = null, Abteilungsleiter = null,                                         --
    unterricht_id INT DEFAULT NULL,     -- Administrator = null, Abteilungsleiter = null, Klassenlehrer = null, Schueler = null   --
    schueler_id INT DEFAULT NULL,       -- Administrator = null, Abteilungsleiter = null, Klassenlehrer = null, Fachlehrer = null --
    rolle ENUM(
    'Administrator',
    'Abteilungsleiter',
    'Klassenlehrer',
    'Fachlehrer',
    'Schueler'
    ) NOT NULL,

    CONSTRAINT uq_user_rolle UNIQUE(user_id, rolle, abteilungs_id, klassen_id, unterricht_id, schueler_id),

    CONSTRAINT fk_berechtigung_user
        FOREIGN KEY (user_id)
        REFERENCES Benutzer(user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_berechtigung_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/

/*BEISPIEL MATRIX

| user_id | rolle            | abteilung | klasse | unterricht | schueler |
| ------: | ---------------- | --------: | -----: | ---------: | -------: |
|       1 | Administrator    |      NULL |   NULL |       NULL |     NULL |
|       2 | Abteilungsleiter |         1 |   NULL |       NULL |     NULL |
|       5 | Klassenlehrer    |         1 |      3 |       NULL |     NULL |
|       7 | Fachlehrer       |         1 |      3 |         12 |     NULL |
|      20 | Schueler         |         1 |      3 |       NULL |       20 |

*/

-- abteilungsleiter? oder klassenlehrer? oder fachlehrer? oder schueler?
--> abteilungsleiter unter 2.2 von 2.1 abteilungs_id zwischenspeichern JAVA & klasse&unterricht&schueler = NULL                     --
--> klassenlehrer unter 3.2 von 3.1 klassen_id & abteilungs_id zwischenspeichern JAVA & unterricht&schueler = NULL                  --
--> fachlehrer unter 5.2 von 5.1 klassen_id und fach_id zwischenspeichern JOIN unterricht fuer unterricht_id JAVA & schueler = NULL --
--> schueler unter 6.2 schueler_id zwischenspeichern, JOIN klasse fuer klassen_id & join abteilung fuer abteilungs_id JAVA und unterricht=NULL --
--> rolle als parameter in der jeweiligen procedure automatisch eingeben trivial  --

-- IN user_id, IN abteilungs_id, IN klassen_id, IN unterricht_id, IN schueler_id, IN rolle --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_berechtigungen_zuweisen;

DELIMITER //

CREATE PROCEDURE p_berechtigungen_zuweisen(
    IN v_userid INT,
    IN v_abteilungsid INT,
    IN v_klassenid INT,
    IN v_unterrichtid INT,
    IN v_schuelerid INT,
    IN v_rolle VARCHAR(20)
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
    FROM Berechtigungen
    WHERE user_id = v_userid
      AND abteilungs_id = v_abteilungsid
      AND (klassen_id = v_klassenid OR (klassen_id IS NULL AND v_klassenid IS NULL))
      AND (unterricht_id = v_unterrichtid OR (unterricht_id IS NULL AND v_unterrichtid IS NULL))
      AND (schueler_id = v_schueler_id OR (schueler_id IS NULL AND v_schueler_id IS NULL))
      AND rolle = v_rolle
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Berechtigung existiert bereits.';
    END IF;

    INSERT INTO Berechtigung (user_id, abteilungs_id, klassen_id, unterricht_id, schueler_id, rolle)
    VALUES (v_userid, v_abteilungsid, v_klassenid, v_unterrichtid, v_schuelerid, v_rolle);

    COMMIT;
END //

DELIMITER ;
*/


-- ADMIN SCREEN:                                                      --
-- abteilungsid von letzter angelegter abteilung JAVA                 --
-- user_id von abteilungsleiter in Abteilung einsetzen ueber username --

-- IN username von abteilungsleiter, IN abteilungs_id                 --
-- pruefen ob user existiert                                          --
-- call berechtigungen setzen procedure                               --

USE Notenverwaltung_DB;
DROP PROCEDURE IF EXISTS p_abteilungsleiter_zuweisen;

DELIMITER //

CREATE PROCEDURE p_abteilungsleiter_zuweisen(
    IN v_username VARCHAR(100),
    IN v_abteilungsid INT
)
BEGIN
    DECLARE v_abteilungsleiter_id INT;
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
        FROM Abteilung A
        INNER JOIN Benutzer B
        ON A.abteilungsleiter_id = B.user_id
        WHERE A.abteilungs_id = v_abteilungsid
        AND B.username = v_username
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Benutzer ist bereits Abteilungsleiter dieser Abteilung.';
    END IF;


    SELECT user_id
    INTO v_abteilungsleiter_id
    FROM Benutzer
    WHERE username = v_username;

    UPDATE Abteilung
    SET abteilungsleiter_id = v_abteilungsleiter_id
    WHERE abteilungs_id = v_abteilungsid;

    CALL p_berechtigungen_zuweisen (v_abteilungsleiter_id, v_abteilungsid, NULL, NULL, NULL, 'Abteilungsleiter');

    COMMIT;
END //

DELIMITER ;