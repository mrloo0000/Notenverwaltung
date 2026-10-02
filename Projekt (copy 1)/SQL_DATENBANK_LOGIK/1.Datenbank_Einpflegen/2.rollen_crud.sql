/* Siehe. Notenverwaltung/NochZuMachen.txt */

use NotenverwaltungDB;

REVOKE ALL PRIVILEGES, GRANT OPTION FROM "administrator";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "abteilungsleiter";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "klassenlehrer";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "fachlehrer";
REVOKE ALL PRIVILEGES, GRANT OPTION FROM "schueler";


GRANT EXECUTE ON PROCEDURE p_abteilung_anlegen TO "administrator";
GRANT EXECUTE ON PROCEDURE p_abteilungsleiter_zuweisen TO "administrator";
GRANT EXECUTE ON PROCEDURE p_abteilungsleiter_wechseln TO "administrator";
GRANT EXECUTE ON PROCEDURE p_abteilung_deaktivieren TO "administrator";

GRANT EXECUTE ON PROCEDURE ... TO "abteilungsleiter";

GRANT EXECUTE ON PROCEDURE ... TO "klassenlehrer";

GRANT EXECUTE ON PROCEDURE ... TO "fachlehrer";

GRANT EXECUTE ON PROCEDURE ... TO "schueler";
