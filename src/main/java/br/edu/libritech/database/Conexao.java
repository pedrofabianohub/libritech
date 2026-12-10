package br.edu.libritech.database;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public final class Conexao {
    private static final String URL = System.getenv().getOrDefault(
            "DB_URL", "jdbc:mysql://localhost:3306/db_libritech?serverTimezone=America/Fortaleza");

    private Conexao() {
    }

    public static Connection abrir(String usuario, char[] senha) throws SQLException {
        return DriverManager.getConnection(URL, usuario, new String(senha));
    }
}
