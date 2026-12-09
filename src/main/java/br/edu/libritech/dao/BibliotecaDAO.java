package br.edu.libritech.dao;

import br.edu.libritech.model.Aluno;
import br.edu.libritech.model.Funcionario;
import br.edu.libritech.model.Usuario;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public final class BibliotecaDAO {
    private final Connection conexao;

    public BibliotecaDAO(Connection conexao) {
        this.conexao = conexao;
    }

    public Usuario buscarUsuarioEmprestimo(int idUsuario) throws SQLException {
        String sql = "SELECT id_usuario, nome, cpf, email, tipo, senha FROM Usuarios WHERE id_usuario = ?";
        try (PreparedStatement stmt = conexao.prepareStatement(sql)) {
            stmt.setInt(1, idUsuario);
            try (ResultSet rs = stmt.executeQuery()) {
                if (!rs.next()) throw new SQLException("Usuario nao encontrado.");
                String tipo = rs.getString("tipo");
                if ("ALUNO".equals(tipo)) {
                    return new Aluno(rs.getInt("id_usuario"), rs.getString("nome"), rs.getString("cpf"),
                            rs.getString("email"), rs.getString("senha"));
                }
                return new Funcionario(rs.getInt("id_usuario"), rs.getString("nome"), rs.getString("cpf"),
                        rs.getString("email"), rs.getString("senha"));
            }
        }
    }

    public void realizarEmprestimo(int idUsuario, int idLivro, int diasPrazo) throws SQLException {
        LocalDate vencimento = LocalDate.now().plusDays(diasPrazo);
        try (CallableStatement stmt = conexao.prepareCall("{CALL sp_transacao_emprestimo(?, ?, ?)}")) {
            stmt.setInt(1, idUsuario);
            stmt.setInt(2, idLivro);
            stmt.setDate(3, Date.valueOf(vencimento));
            stmt.execute();
        }
    }

    public void renovar(int idEmprestimo) throws SQLException {
        try (CallableStatement stmt = conexao.prepareCall("{CALL sp_renovar_emprestimo(?)}")) {
            stmt.setInt(1, idEmprestimo);
            stmt.execute();
        }
    }

    public void devolver(int idEmprestimo) throws SQLException {
        try (CallableStatement stmt = conexao.prepareCall("{CALL sp_transacao_devolucao(?)}")) {
            stmt.setInt(1, idEmprestimo);
            stmt.execute();
        }
    }

    public BigDecimal calcularMulta(int idEmprestimo) throws SQLException {
        try (CallableStatement stmt = conexao.prepareCall("{CALL sp_calcular_multa(?, ?)}")) {
            stmt.setInt(1, idEmprestimo);
            stmt.registerOutParameter(2, Types.DECIMAL);
            stmt.execute();
            return stmt.getBigDecimal(2);
        }
    }

    public List<String> historico(int idUsuario) throws SQLException {
        List<String> linhas = new ArrayList<>();
        try (CallableStatement stmt = conexao.prepareCall("{CALL sp_historico_usuario(?)}")) {
            stmt.setInt(1, idUsuario);
            boolean temResultado = stmt.execute();
            while (temResultado) {
                try (ResultSet rs = stmt.getResultSet()) {
                    while (rs.next()) {
                        linhas.add("#%d | %s | saida %s | previsto %s | devolucao %s".formatted(
                                rs.getInt("id_emprestimo"), rs.getString("titulo"), rs.getTimestamp("data_saida"),
                                rs.getDate("data_prevista"), rs.getTimestamp("data_devolucao")));
                    }
                }
                temResultado = stmt.getMoreResults();
            }
        }
        return linhas;
    }

    public List<String> relatorio(String view) throws SQLException {
        if (!List.of("vw_livros_atrasados", "vw_ranking_leitura", "vw_dashboard_financeiro").contains(view)) {
            throw new IllegalArgumentException("Relatorio invalido.");
        }
        List<String> linhas = new ArrayList<>();
        try (PreparedStatement stmt = conexao.prepareStatement("SELECT * FROM " + view);
             ResultSet rs = stmt.executeQuery()) {
            int colunas = rs.getMetaData().getColumnCount();
            while (rs.next()) {
                StringBuilder linha = new StringBuilder();
                for (int i = 1; i <= colunas; i++) {
                    if (i > 1) linha.append(" | ");
                    linha.append(rs.getMetaData().getColumnLabel(i)).append(": ").append(rs.getString(i));
                }
                linhas.add(linha.toString());
            }
        }
        return linhas;
    }
}
