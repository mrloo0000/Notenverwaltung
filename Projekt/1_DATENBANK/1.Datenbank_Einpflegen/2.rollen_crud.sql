/* Siehe. Notenverwaltung/NochZuMachen.txt */

use NotenverwaltungDB;

REVOKE ALL PRIVILEGES, GRANT OPTION FROM "administrator";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "abteilungsleiter";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "klassenlehrer";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "fachlehrer";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "schueler";


--=================================================
/* Benutzer mit der Rolle Administrator duerfen: */
--=================================================
GRANT EXECUTE ON PROCEDURE p_abteilung_anlegen TO "administrator";
GRANT EXECUTE ON PROCEDURE p_abteilungsleiter_zuweisen TO "administrator";
GRANT EXECUTE ON PROCEDURE p_abteilungsleiter_wechseln TO "administrator";
GRANT EXECUTE ON PROCEDURE p_abteilung_deaktivieren TO "administrator";

--====================================================
/* Benutzer mit der Rolle Abteilungsleiter duerfen: */
--====================================================
GRANT EXECUTE ON PROCEDURE p_klasse_anlegen TO "abteilungsleiter";
GRANT EXECUTE ON PROCEDURE p_klassenlehrer_zuweisen TO "abteilungsleiter";
GRANT EXECUTE ON PROCEDURE p_klasse_deaktivieren TO "abteilungsleiter";
GRANT EXECUTE ON VIEW v_klassen_anzeigen TO "abteilungsleiter";
GRANT EXECUTE ON VIEW v_schueler_einer_klasse_anzeigen TO "abteilungsleiter";

GRANT EXECUTE ON PROCEDURE p_fach_anlegen TO "abteilungsleiter";
GRANT EXECUTE ON PROCEDURE p_fach_deaktivieren TO "abteilungsleiter";
GRANT EXECUTE ON VIEW v_faecher_anzeigen TO "abteilungsleiter";
GRANT EXECUTE ON PROCEDURE p_fach_reaktivieren TO "abteilungsleiter";

GRANT EXECUTE ON PROCEDURE p_unterricht_anlegen TO "abteilungsleiter";
GRANT EXECUTE ON PROCEDURE p_fachlehrer_zuweisen TO "abteilungsleiter";
GRANT EXECUTE ON PROCEDURE p_unterricht_deaktivieren TO "abteilungsleiter";
...


--=================================================
/* Benutzer mit der Rolle Klassenlehrer duerfen: */
--=================================================
GRANT EXECUTE ON PROCEDURE ... TO "klassenlehrer";

--==============================================
/* Benutzer mit der Rolle Fachlehrer duerfen: */
--==============================================
GRANT EXECUTE ON PROCEDURE ... TO "fachlehrer";

--============================================
/* Benutzer mit der Rolle Schueler duerfen: */
--============================================
GRANT EXECUTE ON PROCEDURE ... TO "schueler";





























/*
ADMINISTRATOR:
    Abteilungen anlegen
    Abteilungsleiter zuweisen
    Abteilungsleiter wechseln
    Abteilung deaktivieren

    Nutzer anlegen
    Nutzer zu Schuelern machen
    Nutzer suchen
    Nutzer deaktivieren
    Nutzer reaktivieren
    passwoerter zuruecksetzen

    Schuljahr anlegen
    aktuelles Schuljahr setzen
    aktuelles Schuljahr beenden

    DASHBOARD benutzen
    Verwaltungs Proceduren aufrufen

ABTEILUNGSLEITER:
    Klassen in seinen abteilungen suchen
    Klassen in seinen abteilungen anlegen
    Klassen in seinen abteilungen deaktivieren
    Klassenlehrer in seinen abteilungen zuweisen und aendern
    Schueler in seinen abteilungen einer Klasse ansehen

    Faecher in seinen abteilungen anlegen
    Faecher in seinen abteilungen loeschen
    Faecher in seinen abteilungen suchen

    Unterricht in seinen abteilungen anlegen
    Unterricht in seinen abteilungen loeschen
    Fachlehrer in seinen abteilungen Unterrichten zuweisen
    Fachlehrer in seinen abteilungen Unterrichten aendern
    Fachlehrer in seinen abteilungen in Unterrichten ansehen
    Unterricht in seinen abteilungen in den klassen ansehen
    Unterricht wechseln in seinen abteilungen zb. klasse 10a unterricht ab jz von 10b ? noch nicht sicher

    
    Halbjahr in seinen abteilungen anlegen
    Halbjahr in seinen abteilungen einsehen

    Eigenes Passwort aendern

KLASSENLEHRER:
    Schueler einer Klasse ansehen
    in seiner Klasse Zeugnissnoten ansehen
    in seiner Klasse Zeugnisse erstellen

    Eigenes Passwort aendern

FACHLEHRER:
    in seinem Unterricht Neue Leistungen eintragen
    in seinem Unterricht Leistungen aendern
    in seinem Unterricht Leistungen loeschen
    in seinem Unterricht Leistungen freigeben  // aendern und loeschen ab jetzt nicht mehr moeglich
    in seinem Unterricht einzelne Leistungen von Schuelern einsehen
    in seinem Unterricht alle Leistungen einsehen
    in seinem Unterricht quartalsnoten einsehen
    in seinem Unterricht Zeugnissnoten einsehen

    Eigenes Passwort aendern

SCHUELER:
    Eigene Leistungen einsehen
    Eigene Quartalsnoten einsehen
    Eigene Zeugnissnoten einsehen

    Eigenes Passwort aendern

SYSTEM INTERN:
    Berechtigungen setzen
    Berechtigungen pruefen
    Login pruefen
*/
