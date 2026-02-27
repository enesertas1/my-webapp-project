package com.example.mywebapp.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Utility executed from the command line to create the SQLite database file and
 * ensure the tasks table exists.  Usage:
 * <pre>
 * mvn compile exec:java -Dexec.mainClass=com.example.mywebapp.util.DbInit
 * </pre>
 * It will operate on src/main/webapp/WEB-INF/todo.db by default, overriding if
 * a path is provided as the first argument.
 */
public class DbInit {
    public static void main(String[] args) throws SQLException {
        String path = "src/main/webapp/WEB-INF/todo.db";
        if (args.length > 0 && args[0] != null && !args[0].isEmpty()) {
            path = args[0];
        }
        String jdbcUrl = "jdbc:sqlite:" + path;
        System.out.println("Initializing database at " + path);
        try (Connection c = DriverManager.getConnection(jdbcUrl)) {
            createTable(c);
            System.out.println("Done.");
        }
    }

    private static void createTable(Connection c) throws SQLException {
        String sql = "CREATE TABLE IF NOT EXISTS tasks (" +
                "id INTEGER PRIMARY KEY AUTOINCREMENT, " +
                "title TEXT NOT NULL, " +
                "completed INTEGER NOT NULL" +
                ")";
        try (Statement s = c.createStatement()) {
            s.execute(sql);
        }
    }
}
