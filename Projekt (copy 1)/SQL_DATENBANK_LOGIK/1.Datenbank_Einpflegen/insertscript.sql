DROP DATABASE IF EXISTS Notenverwaltung_DB;
CREATE DATABASE Notenverwaltung_DB;
USE Notenverwaltung_DB;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Zeugnis;
DROP TABLE IF EXISTS Schuljahr;
DROP TABLE IF EXISTS Halbjahr;
DROP TABLE IF EXISTS QuartalNote;
DROP TABLE IF EXISTS Zeugnisnote;
DROP TABLE IF EXISTS Leistungen;
DROP TABLE IF EXISTS Unterricht;
DROP TABLE IF EXISTS Fach;
DROP TABLE IF EXISTS Schueler;
DROP TABLE IF EXISTS Berechtigungen;
DROP TABLE IF EXISTS Klasse;
DROP TABLE IF EXISTS Abteilung;
DROP TABLE IF EXISTS Benutzer;
DROP TABLE IF EXISTS moduleHistory;
DROP TABLE IF EXISTS moduleProtokolierung;
DROP TABLE IF EXISTS moduleSicherheit

SET FOREIGN_KEY_CHECKS = 1;


-- ==========================
-- USER
-- ==========================

CREATE TABLE Benutzer(
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    passwort VARCHAR(255) NOT NULL,
    aktiv BOOLEAN DEFAULT TRUE
) ENGINE=InnoDB;


-- ==========================
-- ABTEILUNG
-- ==========================

CREATE TABLE Abteilung(
    abteilungs_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungsleiter_id INT DEFAULT NULL,
    bezeichnung VARCHAR(100) NOT NULL UNIQUE,
    aktiv BOOLEAN DEFAULT TRUE,

    CONSTRAINT fk_abteilungsleiter
        FOREIGN KEY (abteilungsleiter_id)
        REFERENCES Benutzer(user_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;


-- ==========================
-- KLASSE
-- ==========================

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


-- ==========================
-- BERECHTIGUNGEN
-- ==========================

/*BEISPIEL 

| user_id | rolle            | abteilung | klasse | unterricht | schueler |
| ------: | ---------------- | --------: | -----: | ---------: | -------: |
|       1 | Administrator    |      NULL |   NULL |       NULL |     NULL |
|       2 | Abteilungsleiter |         1 |   NULL |       NULL |     NULL |
|       5 | Klassenlehrer    |         1 |      3 |       NULL |     NULL |
|       7 | Fachlehrer       |         1 |      3 |         12 |     NULL |
|      20 | Schueler         |         1 |      3 |       NULL |       20 |

*/

/* koennte alternativ komplett mit Rollen ersetzt werden. Funktioniert aber intern aehnlich */

CREATE TABLE Berechtigungen(
    berechtigungs_id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT NOT NULL,           -- Administrator user_id = 1   ABER falls der Admin weitere Rollen hat braucht er einen zweiten benutzer. --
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

    CONSTRAINT chk_berechtigung_rolle CHECK(
    (rolle='Administrator'
        AND abteilungs_id IS NULL
        AND klassen_id IS NULL
        AND unterricht_id IS NULL
        AND schueler_id IS NULL)
    OR
    (rolle='Abteilungsleiter'
        AND abteilungs_id IS NOT NULL
        AND klassen_id IS NULL
        AND unterricht_id IS NULL
        AND schueler_id IS NULL)
    OR
    (rolle='Klassenlehrer'
        AND klassen_id IS NOT NULL
        AND abteilungs_id IS NOT NULL
        AND unterricht_id IS NULL
        AND schueler_id IS NULL)
    OR
    (rolle='Fachlehrer'
        AND unterricht_id IS NOT NULL
        AND klassen_id IS NOT NULL
        AND abteilungs_id IS NOT NULL
        AND schueler_id IS NULL)
    OR
    (rolle='Schueler'
        AND schueler_id IS NOT NULL
        AND klassen_id IS NOT NULL
        AND abteilungs_id IS NOT NULL
        AND unterricht_id IS NULL)),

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


-- ==========================
-- SCHUELER
-- ==========================

-- ============================================================================================== Schueler = Tabelle & Rolle 
CREATE TABLE Schueler(
    schueler_id INT AUTO_INCREMENT PRIMARY KEY,

    user_id INT NOT NULL,
    klassen_id INT DEFAULT NULL,

    vorname VARCHAR(100) NOT NULL,
    nachname VARCHAR(100) NOT NULL,

    CONSTRAINT uq_schueler_user UNIQUE(user_id),

    CONSTRAINT fk_schueler_user
        FOREIGN KEY (user_id)
        REFERENCES Benutzer(user_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_schueler_klasse
        FOREIGN KEY (klassen_id)
        REFERENCES Klasse(klassen_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;


-- ==========================
-- FACH
-- ==========================

CREATE TABLE Fach(
    fach_id INT AUTO_INCREMENT PRIMARY KEY,
    abteilungs_id INT NOT NULL,
    fachname VARCHAR(100) NOT NULL,
    aktiv BOOLEAN DEFAULT TRUE,

    CONSTRAINT uq_fach UNIQUE (abteilungs_id, fachname),

    CONSTRAINT fk_fach_abteilung
        FOREIGN KEY (abteilungs_id)
        REFERENCES Abteilung(abteilungs_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;


-- ==========================
-- UNTERRICHT
-- ==========================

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


-- restlichen FK ergaenzungen werden

ALTER TABLE Berechtigungen
ADD CONSTRAINT fk_berechtigung_klasse
FOREIGN KEY (klassen_id)
REFERENCES Klasse(klassen_id)
ON DELETE SET NULL
ON UPDATE CASCADE,

ADD CONSTRAINT fk_berechtigung_unterricht
FOREIGN KEY (unterricht_id)
REFERENCES Unterricht(unterricht_id)
ON DELETE SET NULL
ON UPDATE CASCADE,

ADD CONSTRAINT fk_berechtigung_schueler
FOREIGN KEY (schueler_id)
REFERENCES Schueler(schueler_id)
ON DELETE SET NULL
ON UPDATE CASCADE;


-- ==========================
-- LEISTUNGEN
-- ==========================

CREATE TABLE Leistungen(
    leistungs_id INT AUTO_INCREMENT PRIMARY KEY,
    unterricht_id INT NOT NULL,
    schueler_id INT NOT NULL,
    leistungsnote DECIMAL(2,1) NOT NULL,
    gewichtung DECIMAL(4,3) NOT NULL,
    datum DATE NOT NULL,
    status ENUM(
        'offen',
        'freigegeben'
    ) NOT NULL DEFAULT 'offen',

    CONSTRAINT chk_note
        CHECK (leistungsnote BETWEEN 1.0 AND 6.0),

    CONSTRAINT chk_gewichtung
        CHECK (gewichtung IN (0.125, 0.25)),

    CONSTRAINT fk_leistung_unterricht
        FOREIGN KEY (unterricht_id)
        REFERENCES Unterricht(unterricht_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_leistung_schueler
        FOREIGN KEY (schueler_id)
        REFERENCES Schueler(schueler_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ==========================
-- SCHULJAHR
-- ==========================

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

-- ==========================
-- HALBJAHR
-- ==========================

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

-- ====================================================
-- QUARTALSNOTE  !!!ACHTUNG max 2 Quartale pro Halbjahr
-- ====================================================

CREATE TABLE QuartalNote(
    noten_id INT AUTO_INCREMENT PRIMARY KEY,
    quartalsende DATE NOT NULL,
    halbjahr_id INT NOT NULL,
    schueler_id INT NOT NULL,
    unterricht_id INT NOT NULL,
    note DECIMAL(2,1) NOT NULL,
    status ENUM(
        'offen',
        'berechnet',
        'freigegeben'
    ) NOT NULL DEFAULT 'offen',

    CONSTRAINT chk_quartalsnote
        CHECK (note BETWEEN 1.0 AND 6.0),

    CONSTRAINT uq_quartal
        UNIQUE (quartalsende, schueler_id, unterricht_id),

    CONSTRAINT fk_quartal_halbjahr
        FOREIGN KEY (halbjahr_id)
        REFERENCES Halbjahr (halbjahr_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_quartal_schueler
        FOREIGN KEY (schueler_id)
        REFERENCES Schueler(schueler_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_quartal_unterricht
        FOREIGN KEY (unterricht_id)
        REFERENCES Unterricht(unterricht_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ==========================
-- ZEUGNISS
-- ==========================

CREATE TABLE Zeugnis(

    zeugnis_id INT AUTO_INCREMENT PRIMARY KEY,
    halbjahr_id INT NOT NULL,
    schueler_id INT DEFAULT NULL,
    schueler_name VARCHAR(100) NOT NULL,
    schueler_vorname VARCHAR(100) NOT NULL,
    erstellt_am DATE NOT NULL,

    CONSTRAINT uq_zeugnis UNIQUE(halbjahr_id, schueler_id),

    CONSTRAINT fk_zeugnis_halbjahr
        FOREIGN KEY (halbjahr_id)
        REFERENCES Halbjahr(halbjahr_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_zeugnis_schueler
        FOREIGN KEY (schueler_id)
        REFERENCES Schueler(schueler_id)
        ON DELETE SET NULL
        ON UPDATE CASCADE

) ENGINE=InnoDB;

-- ==========================
-- ZEUGNISNOTE
-- ==========================

CREATE TABLE Zeugnisnote(
    znoten_id INT AUTO_INCREMENT PRIMARY KEY,
    zeugnis_id INT NOT NULL,
    unterricht_id INT NOT NULL,
    note DECIMAL(2,1) NOT NULL,

    CONSTRAINT chk_zeugnisnote
        CHECK (note BETWEEN 1.0 AND 6.0),

    CONSTRAINT uq_zeugnis
        UNIQUE (zeugnis_id, unterricht_id),

    CONSTRAINT fk_zeugnisnote_zeugnis
        FOREIGN KEY (zeugnis_id)
        REFERENCES Zeugnis (zeugnis_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_zeugnisnote_unterricht
        FOREIGN KEY (unterricht_id)
        REFERENCES Unterricht(unterricht_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;


/* Module = Triggergesteuerte protokolierung, datenbestand und autoritaetsschutz */
/*
DROP TABLE IF EXISTS moduleHistory;
DROP TABLE IF EXISTS moduleProtokolierung;
DROP TABLE IF EXISTS moduleSicherheit
*/

/*
CREATE TABLE moduleHistory(

) ENGINE=InnoDB;

CREATE TABLE moduleProtokolierung(

) ENGINE=InnoDB;

CREATE TABLE moduleSicherheit(

) ENGINE=InnoDB;
*/

/**********/
-- ROLLEN--
/**********/

/*  ERSTMAL UEBERFLUESSIG WICHTIG FUER SPAETERE INFRASTRUKTUR

DROP ROLE IF EXISTS `Administrator`;
DROP ROLE IF EXISTS `Angestellter`;  -- alternativ localer_User --
DROP ROLE IF EXISTS `Schueler`;      -- alternativ remote_User  --

CREATE ROLE `Administrator`;
CREATE ROLE `Angestellter`;          -- alternativ localer_User --
CREATE ROLE `Schueler`;              -- alternativ remote_User  --
*/

/**************/
-- JAVA USER --
/**************/

DROP USER IF EXISTS 'java'@'localhost';
CREATE USER 'java'@'localhost' IDENTIFIED BY 'ultrageheim';

/*
Hier werden berechtigungen auf prozeduren begraenzen und nicht auf Datenbank rollen!!!
PROBLEM: datenbank intern waehre eine Privilege escalation vlt. moeglich
WEIL der datenbankuser darf intern alle prozeduren ausfuehren
ein programmierfehler in der Berechtigungsabfrage koennte ausgenutzt werden!!!
*/


--==============
/*-- Rollen --*/
--==============

CREATE ROLE "administrator";       -- oder Schulleiter
CREATE ROLE "abteilungsleiter";
CREATE ROLE "klassenlehrer";
CREATE ROLE "fachlehrer";
CREATE ROLE "besucher";        -- zb. Schueler aber auch jede default anfrage
