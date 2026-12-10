package br.edu.libritech.dao;

import br.edu.libritech.model.Livro;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public final class LivroDAO {
    private final Connection conexao;

    public LivroDAO(Connection conexao) {
        this.conexao = conexao;
    }

    public List<String> consultarAcervo() throws SQLException {
        List<String> livros = new ArrayList<>();
        String sql = """
                SELECT id_livro, titulo, autor, quantidade_estoque, status
                FROM vw_acervo_publico
                WHERE quantidade_estoque > 0
                ORDER BY titulo
                """;
        try (PreparedStatement stmt = conexao.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) {
                livros.add("%d — %s / %s | estoque: %d | %s".formatted(
                        rs.getInt("id_livro"), rs.getString("titulo"), rs.getString("autor"),
                        rs.getInt("quantidade_estoque"), rs.getString("status")));
            }
        }
        return livros;
    }

    public void cadastrar(Livro livro) throws SQLException {
        String sql = """
                INSERT INTO Livros (titulo, autor, isbn, preco_custo, quantidade_estoque, status, nota_fiscal)
                VALUES (?, ?, ?, ?, ?, 'DISPONIVEL', ?)
                """;
        try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
            stmt.setString(1, livro.getTitulo());
            stmt.setString(2, livro.getAutor());
            stmt.setString(3, livro.getIsbn());
            stmt.setBigDecimal(4, livro.getPrecoCusto());
            stmt.setInt(5, livro.getQuantidadeEstoque());
            stmt.setString(6, livro.getNotaFiscal());
            stmt.executeUpdate();
        }
    }

    public void deletar(int id) throws SQLException {
        try (PreparedStatement stmt = conexao.prepareStatement("DELETE FROM Livros WHERE id_livro = ?")) {
            stmt.setInt(1, id);
            if (stmt.executeUpdate() == 0) throw new SQLException("Livro nao encontrado.");
        }
    }
}
