package model;

import java.sql.*;

public class DBConnection {
    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection("jdbc:mysql://localhost:3306/inventory_db", "root", "");
        } catch (Exception e) {
            e.printStackTrace();
            return null;
        }
    }

    // මේ කොටස අලුතින් එකතු කරන්න
    public static void main(String[] args) {
        if (getConnection() != null) {
            System.out.println("Database සාර්ථකව සම්බන්ධ වුණා!");
        } else {
            System.out.println("අපොයි! සම්බන්ධ වුණේ නැහැ.");
        }
    }
}