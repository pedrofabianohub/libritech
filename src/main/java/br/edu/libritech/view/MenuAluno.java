package br.edu.libritech.view;

import br.edu.libritech.dao.BibliotecaDAO;
import br.edu.libritech.dao.LivroDAO;
import br.edu.libritech.service.BibliotecaService;
import br.edu.libritech.service.LivroService;

import javax.swing.JOptionPane;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

public final class MenuAluno {
    private static final String[] OPCOES = {
            "Consultar acervo disponivel", "Meus emprestimos", "Sair"
    };

    private final LivroService livros;
    private final BibliotecaService biblioteca;

    public MenuAluno(Connection conexao) {
        livros = new LivroService(new LivroDAO(conexao));
        biblioteca = new BibliotecaService(new BibliotecaDAO(conexao));
    }

    public void exibir() {
        int escolha;
        do {
            escolha = JOptionPane.showOptionDialog(null, "Menu do aluno", "LibriTech",
                    JOptionPane.DEFAULT_OPTION, JOptionPane.PLAIN_MESSAGE, null, OPCOES, OPCOES[0]);
            try {
                if (escolha == 0) mostrarLista("Acervo publico", livros.consultarAcervoDisponivel());
                if (escolha == 1) mostrarLista("Meus emprestimos", biblioteca.historicoDoAluno());
            } catch (SQLException e) {
                mostrarErroBanco(e);
            } catch (IllegalArgumentException e) {
                mostrarErro(e.getMessage());
            }
        } while (escolha != 2 && escolha >= 0);
    }

    private static void mostrarLista(String titulo, List<String> linhas) {
        String conteudo = linhas.isEmpty() ? "Nenhum registro encontrado." : String.join("\n", linhas);
        JOptionPane.showMessageDialog(null, conteudo, titulo, JOptionPane.INFORMATION_MESSAGE);
    }

    private static void mostrarErro(String mensagem) {
        JOptionPane.showMessageDialog(null, mensagem, "Dados invalidos", JOptionPane.WARNING_MESSAGE);
    }

    private static void mostrarErroBanco(SQLException e) {
        JOptionPane.showMessageDialog(null, "Operacao recusada pelo banco de dados:\n" + e.getMessage(),
                "Erro de banco de dados", JOptionPane.ERROR_MESSAGE);
    }
}
