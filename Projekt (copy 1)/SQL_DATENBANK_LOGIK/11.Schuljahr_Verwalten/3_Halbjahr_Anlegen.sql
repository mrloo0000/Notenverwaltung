/*
CREATE TABLE Halbjahr(
    halbjahr_id INT AUTO_INCREMENT PRIMARY KEY,
    halbjahr_ende DATE NOT NULL,
    schuljahr_ende DATE NOT NULL,
    abteilungs_id INT NOT NULL,
    klassen_id INT NOT NULL,
    halbjahr_nummer INT NOT NULL,

    CONSTRAINT chk_halbjahr_nummer CHECK(halbjahr_nummer IN (1,2)),

    CONSTRAINT uq_halbjahr UNIQUE (schuljahr_ende, klassen_id, halbjahr_nummer),

    CONSTRAINT fk_halbjahr_schuljahr
        FOREIGN KEY (schuljahr_ende)
        REFERENCES Schuljahr (schuljahr_ende)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_halbjahr_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung (abteilungs_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_halbjahr_klasse
        FOREIGN KEY (klassen_id)
        REFERENCES Klasse (klassen_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;
*/
/*
CREATE TABLE Schuljahr(
    schuljahr_ende DATE NOT NULL PRIMARY KEY,
    schuljahr_start DATE NOT NULL,
    bezeichnung VARCHAR(9) NOT NULL UNIQUE, -- ZB 2026/27
    status ENUM(
        'aktuell',
        'zukunft',
        'beendet'
    ) NOT NULL DEFAULT 'zukunft'
) ENGINE=InnoDB;
*/
USE Notenverwaltung_DB;

DROP PROCEDURE IF EXISTS p_halbjahr_anlegen;

DELIMITER //

CREATE PROCEDURE p_halbjahr_anlegen(
    IN v_schuljahrbezeichnung VARCHAR(9),
    IN v_abteilungsid INT,
    IN v_klassenid INT,
    IN v_halbjahrnummer INT
)
BEGIN

    DECLARE v_schuljahr_ende DATE;
    DECLARE v_halbjahr_ende DATE;


    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


    START TRANSACTION;


    -- Halbjahrnummer pruefen

    IF v_halbjahrnummer IS NULL 
       OR v_halbjahrnummer NOT IN (1,2) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Halbjahr muss 1 oder 2 sein.';

    END IF;


    -- Schuljahr pruefen

    IF NOT EXISTS(
        SELECT 1
        FROM Schuljahr
        WHERE bezeichnung = v_schuljahrbezeichnung
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Schuljahr existiert nicht.';

    END IF;



    SELECT schuljahr_ende
    INTO v_schuljahr_ende
    FROM Schuljahr
    WHERE bezeichnung = v_schuljahrbezeichnung;


    -- Abteilung pruefen

    IF NOT EXISTS(
        SELECT 1
        FROM Abteilung
        WHERE abteilungs_id = v_abteilungsid
          AND aktiv = TRUE
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Abteilung existiert nicht oder ist deaktiviert.';

    END IF;


    -- Klasse pruefen

    IF NOT EXISTS(
        SELECT 1
        FROM Klasse
        WHERE klassen_id = v_klassenid
          AND abteilungs_id = v_abteilungsid
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Klasse gehört nicht zur Abteilung.';

    END IF;


    -- Pruefen ob Halbjahr bereits existiert

    IF EXISTS(
        SELECT 1
        FROM Halbjahr
        WHERE schuljahr_ende = v_schuljahr_ende
        AND klassen_id = v_klassenid
        AND halbjahr_nummer = v_halbjahrnummer
    ) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Halbjahr existiert bereits.';

    END IF;


    -- Halbjahr Ende bestimmen

    IF v_halbjahrnummer = 1 THEN

        SET v_halbjahr_ende = DATE_ADD(
            DATE_SUB(v_schuljahr_ende, INTERVAL 6 MONTH),
            INTERVAL 0 DAY
        );

    ELSE

        SET v_halbjahr_ende = v_schuljahr_ende;

    END IF;


    -- Halbjahr speichern

    INSERT INTO Halbjahr(
        halbjahr_ende,
        schuljahr_ende,
        abteilungs_id,
        klassen_id,
        halbjahr_nummer
    )
    VALUES(
        v_halbjahr_ende,
        v_schuljahr_ende,
        v_abteilungsid,
        v_klassenid,
        v_halbjahrnummer
    );


    COMMIT;

END //

DELIMITER ;