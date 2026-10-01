package org.example;
import java.sql.*;

public class DBConnection {
    // DEFINITIONSBEREICH
    public static final String url = "jdbc:mariadb://localhost:3306/notenverwaltung_DB";
    public static final String user = "java";
    public static final String psw = "ultrageheim";

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, user, psw);
    }
}
