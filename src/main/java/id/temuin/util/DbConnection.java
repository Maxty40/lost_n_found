package id.temuin.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.util.Properties;

public class DbConnection {
    private static final Properties props = new Properties();

    static {
        try (InputStream in = DbConnection.class.getClassLoader().getResourceAsStream("application.properties")) {
            if (in == null) {
                throw new RuntimeException("application.properties tidak ditemukan di resources");
            }
            props.load(in);
        } catch (Exception e) {
            throw new RuntimeException("Gagal memuat konfigurasi DB", e);
        }
    }

    public static Connection getConnection() throws Exception {
        String url = props.getProperty("db.url");
        String user = props.getProperty("db.user");
        String password = props.getProperty("db.password");
        return DriverManager.getConnection(url, user, password);
    }
}
