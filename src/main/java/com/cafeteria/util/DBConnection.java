package com.cafeteria.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/**
 * Shared MySQL JDBC connection helper for all Cafeteria Order System modules.
 * Reads optional src/main/resources/db.properties (gitignored), falling back to
 * environment variables (DB_URL, DB_USER, DB_PASS), then local MySQL 8 defaults.
 */
public final class DBConnection {

    private static final String DEFAULT_URL =
            "jdbc:mysql://localhost:3306/cafeteria_db?sslMode=DISABLED&allowPublicKeyRetrieval=true&useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Kuala_Lumpur";
    private static final String DEFAULT_USER = "root";
    private static final String DEFAULT_PASS = "123456";

    private static final String URL;
    private static final String USER;
    private static final String PASS;

    static {
        Properties props = new Properties();
        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException ignored) {
            // Fall back to environment variables / defaults.
        }

        URL = firstNonBlank(props.getProperty("db.url"), System.getenv("DB_URL"), DEFAULT_URL);
        USER = firstNonBlank(props.getProperty("db.user"), System.getenv("DB_USER"), DEFAULT_USER);
        PASS = props.getProperty("db.password") != null
                ? props.getProperty("db.password").trim()
                : (System.getenv("DB_PASS") != null ? System.getenv("DB_PASS") : DEFAULT_PASS);
    }

    private DBConnection() {
    }

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC driver not found.", e);
        }
        return DriverManager.getConnection(URL, USER, PASS);
    }

    private static String firstNonBlank(String... values) {
        for (String v : values) {
            if (v != null && !v.isBlank()) {
                return v.trim();
            }
        }
        return "";
    }
}
