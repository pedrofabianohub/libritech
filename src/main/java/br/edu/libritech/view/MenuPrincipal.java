package br.edu.libritech.view;

import br.edu.libritech.database.Conexao;

import javax.swing.JPasswordField;
import javax.swing.JOptionPane;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;

public final class MenuPrincipal {
    private static final String[] PERFIS = {"Funcionário", "Aluno", "Sair"};

    public void exibir() {
        int perfil = JOptionPane.showOptionDialog(null, "Qual é o seu perfil de acesso?",
                "LibriTech", JOptionPane.DEFAULT_OPTION, JOptionPane.QUESTION_MESSAGE,
                null, PERFIS, PERFIS[0]);
        if (perfil < 0 || perfil == 2) return;

        String usuario = JOptionPane.showInputDialog(null, "Usuario do banco de dados:",
                "Login LibriTech", JOptionPane.QUESTION_MESSAGE);
        if (usuario == null || usuario.isBlank()) return;

        JPasswordField campoSenha = new JPasswordField();
        int resultadoSenha = JOptionPane.showConfirmDialog(null, campoSenha, "Senha do banco de dados",
                JOptionPane.OK_CANCEL_OPTION, JOptionPane.QUESTION_MESSAGE);
        if (resultadoSenha != JOptionPane.OK_OPTION) return;

        char[] senha = campoSenha.getPassword();
        try (Connection conexao = Conexao.abrir(usuario.trim(), senha)) {
            String contaBanco = contaBancoAtual(conexao);
            boolean contaAluno = "usr_aluno".equals(contaBanco);
            boolean contaFuncionario = List.of(
                    "usr_gerente", "usr_bibliotecario", "usr_estagiario").contains(contaBanco);
            if (perfil == 1 && !contaAluno || perfil == 0 && !contaFuncionario) {
                mostrarErro("A conta MySQL informada nao corresponde ao perfil selecionado.");
                return;
            }
            if (perfil == 1) new MenuAluno(conexao).exibir();
            else new MenuFuncionario(conexao, contaBanco, senha).exibir();
        } catch (SQLException e) {
            if ("28000".equals(e.getSQLState()) || e.getErrorCode() == 1045) {
                mostrarErro("Credenciais do banco invalidas ou acesso nao autorizado.");
            } else {
                mostrarErroBanco(e);
            }
        } finally {
            Arrays.fill(senha, '\0');
        }
    }

    private static String contaBancoAtual(Connection conexao) throws SQLException {
        try (PreparedStatement stmt = conexao.prepareStatement(
                "SELECT SUBSTRING_INDEX(CURRENT_USER(), '@', 1)");
             ResultSet rs = stmt.executeQuery()) {
            if (!rs.next()) throw new SQLException("Nao foi possivel identificar a conta MySQL autenticada.");
            return rs.getString(1);
        }
    }

    private static void mostrarErro(String mensagem) {
        JOptionPane.showMessageDialog(null, mensagem, "Dados invalidos", JOptionPane.WARNING_MESSAGE);
    }

    private static void mostrarErroBanco(SQLException e) {
        JOptionPane.showMessageDialog(null, "Operacao recusada pelo banco de dados:\n" + e.getMessage(),
                "Erro de banco de dados", JOptionPane.ERROR_MESSAGE);
    }
}
