// its not really a frontend lol

package org.example;

import java.sql.*;
import java.util.Scanner;

public class NotenverwaltungFrontend {

    // AUFGABE0: Datenbank verbinden ueber DBConnection class
    // AUFGABE1: userid abfragen ueber CallableStatement
    // AUFGABE2: Berechtigungen des Benutzers anzeigen ueber Callable Statement
    // AUFGABE3: Benutzer waehlt welche aufgabe er macht
    // Aufgabe4: Sessionparameter der sessionfunktion uebergeben
    // Aufgabe5: Session erstellen und cli fuer gewaehlte aufgabe aktualisieren

    // 3.1 auswahl der rolle fuer angestellte -> zwischenspeichern
    // 3.2.1 abteilungsleiter -> abteilungauswahl
    // 3.2.2 klassenlehrer    -> klassenauswahl                         -- abteilung ueber abteilungs_id
    // 3.2.3 fachlehrer       -> klassenauswahl -> unterrichtauswahl    -- abteilung ueber abteilungs_id
    // 3.2.4 schueler         -> unterrichtauswahl                      -- klassenid ueber unterricht, abteilung ueber klasse abteilungs_id

    // 4.0 session(userid, abteilungsid, klassenid, unterrichtid, schuelerid, rolle)

    public static void main(String[] args) throws SQLException{
        // DEKLARATIONSBEREICH
        String username = null;
        String password = null;
        int user_id;
        Integer abteilungsid = null;
        Integer klassenid = null;
        Integer unterrichtid = null;
        Integer schuelerid = null;
        String rolle = null;

        // Zaehler variable
        int i = 0;

        // Scanner erzeugen fuer logindaten input
        Scanner scanner = new Scanner(System.in);

        // Callable Statements
        CallableStatement cstm_for_berechtigungen = null;

        // Result Sets
        ResultSet rs_for_berechtigungen = null;

        //Eingabe Variablen fuer den LOGIN

        // username
        System.out.print("Username:_");
        username = scanner.nextLine();
        // passwort
        System.out.print("Passwort:_");
        password = scanner.nextLine();

        try(Connection connection = DBConnection.getConnection()) {

            // userid speichern
            int userid = login(connection, username, password);  // userid kriegt den returnwert von login()

            if (userid != -1) {

                // 2.0 berechtigungen(userid) laden und anzeigen p_benutzer_informationen

                // 2.1 Create SQL for CallableStatement p_benutzer_informationen
                String sql_for_berechtigungen = "{CALL p_aktive_rollen(?)}";

                // 2.2 Create CallableStatement
                cstm_for_berechtigungen = connection.prepareCall(sql_for_berechtigungen);

                // 2.3 Parameter in das CallableStatement einsetzen userid
                cstm_for_berechtigungen.setInt(1, userid);

                // 2.4 Execute CollableStatement
                rs_for_berechtigungen = cstm_for_berechtigungen.executeQuery();

                // 2.5 berechtigungen ausgeben ResultSet und ExecuteQuery

                while(rs_for_berechtigungen.next()){
                    i++;
                    System.out.print(i + " ");
                    user_id = rs_for_berechtigungen.getInt("user_id");
                    abteilungsid = rs_for_berechtigungen.getInt("abteilungs_id");
                    klassenid = rs_for_berechtigungen.getInt("klassen_id");
                    unterrichtid = rs_for_berechtigungen.getInt("unterricht_id");
                    schuelerid = rs_for_berechtigungen.getInt("schueler_id");
                    rolle = rs_for_berechtigungen.getString("rolle");
                }

                // 3.0 berechtigungen auswaehlen mit scanner

                // 2.1 Create SQL for CallableStatement p_berechtigungen_pruefen

                // 2.2 Create CallableStatement

                // 2.3 Variablen in das CallableStatement einsetzen berechtigungsparameter

                // 2.4 Execute CollableStatement

                // 2.5 berechtigungenserlaubniss oder verweigerung ausgeben und speichern fuer den konstruktor

                // 5.0 Sessionkonstruktor mit berechtigungen laden

                // 6.0 Fenster aktuallisieren
                } else {
                    scanner.close();
                    return;
                    }

        }catch(SQLException e) {
            e.printStackTrace();
        }

    }

    static int login(Connection connection, String username, String passwort) throws SQLException {

        int userid = -1;

        CallableStatement cstmt_for_abfrage_userid = null;
        ResultSet rs_for_abfrage_userid = null;

        // 1.1 Create SQL for CallableStatement abfrage(userid) p_login_userid_pruefen
        String sql_for_abfrage_userid = "{CALL p_login_userid_pruefen(?, ?)}";

        try {

            // 1.2 Create CallableStatement abfrage(userid)
            cstmt_for_abfrage_userid = connection.prepareCall(sql_for_abfrage_userid);

            // 1.3 Parameter fuer das CallableStatement einsetzen username & passwort
            cstmt_for_abfrage_userid.setString(1, username);
            cstmt_for_abfrage_userid.setString(2, passwort);

            // 1.4 Execute CallableStatement
            rs_for_abfrage_userid = cstmt_for_abfrage_userid.executeQuery();

            // 1.5 userid zwischenspeichern
            if (rs_for_abfrage_userid.next()) {
                userid = rs_for_abfrage_userid.getInt("user_id");
            }

        } catch (SQLException e) {

            // Fehler der Procedure (SIGNAL SQLSTATE '45000')
            if ("45000".equals(e.getSQLState())) {
                System.out.println("Benutzername oder Passwort falsch.");
            } else {
                throw e; // andere SQL-Fehler weitergeben
            }

        } finally {

            // ResultSet schließen
            if (rs_for_abfrage_userid != null) {
                rs_for_abfrage_userid.close();
            }

            // CallableStatement schließen
            if (cstmt_for_abfrage_userid != null) {
                cstmt_for_abfrage_userid.close();
            }
        }

        return userid;
    }

    static void fenster(Connection connection, String username, Integer abteilungsid, Integer klassenid, Integer unterrichtid, Integer schuelerid, String rolle){
        switch(rolle){
            case "Administrator":
                break;
            case "Abteilungsleiter":
                break;
            case "Klassenlehrer":
                break;
            case "Fachlehrer":
                break;
            case "Schueler":   //spaeter sollen schueler nur ueber die webseite auf ihre datenzugreifen duerfen PROTOTYP!!!
                break;
        }
    }

}
