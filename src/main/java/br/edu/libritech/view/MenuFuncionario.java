package br.edu.libritech.view;

import br.edu.libritech.dao.BibliotecaDAO;
import br.edu.libritech.dao.LivroDAO;
import br.edu.libritech.model.Livro;
import br.edu.libritech.service.BackupService;
import br.edu.libritech.service.BibliotecaService;
import br.edu.libritech.service.LivroService;

import javax.swing.JOptionPane;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;

public final class MenuFuncionario {
    private static final String[] OPCOES = {
            "Cadastrar livro (aquisicao)", "Realizar emprestimo", "Renovar emprestimo",
            "Realizar devolucao", "Excluir livro", "Relatorios / Backup", "Sair"
    };

    private final String usuario;
    private final char[] senha;
    private final LivroService livros;
    private final BibliotecaService biblioteca;
    private final BackupService backup = new BackupService();

    public MenuFuncionario(Connection conexao, String usuario, char[] senha) {
        this.usuario = usuario;
        this.senha = senha;
        livros = new LivroService(new LivroDAO(conexao));
        biblioteca = new BibliotecaService(new BibliotecaDAO(conexao));
    }

    public void exibir() {
        int escolha;
        do {
            escolha = JOptionPane.showOptionDialog(null, "Menu do funcionario", "LibriTech",
                    JOptionPane.DEFAULT_OPTION, JOptionPane.PLAIN_MESSAGE, null, OPCOES, OPCOES[0]);
            try {
                switch (escolha) {
                    case 0 -> cadastrarLivro();
                    case 1 -> emprestar();
                    case 2 -> renovar();
                    case 3 -> devolver();
                    case 4 -> excluirLivro();
                    case 5 -> relatoriosOuBackup();
                    default -> {
                    }
                }
            } catch (SQLException e) {
                mostrarErroBanco(e);
            } catch (IllegalArgumentException e) {
                mostrarErro(e.getMessage());
            } catch (IOException e) {
                mostrarErro("Nao foi possivel executar o backup: " + e.getMessage());
            }
        } while (escolha != 6 && escolha >= 0);
    }

    private void cadastrarLivro() throws SQLException {
        Livro livro = new Livro();
        livro.setTitulo(pedirTexto("Titulo:"));
        livro.setAutor(pedirTexto("Autor:"));
        livro.setIsbn(pedirTexto("ISBN:"));
        livro.setPrecoCusto(new BigDecimal(pedirTexto("Preco de custo (ex.: 49.90):").replace(',', '.')));
        livro.setQuantidadeEstoque(pedirInteiro("Quantidade inicial:"));
        livro.setNotaFiscal(pedirTexto("Numero da nota fiscal:"));
        livros.cadastrar(livro);
        mostrarInfo("Livro cadastrado.");
    }

    private void emprestar() throws SQLException {
        int idUsuario = pedirInteiro("ID do usuario:");
        if (idUsuario <= 0) return;
        int idLivro = pedirInteiro("ID do livro:");
        if (idLivro <= 0) return;
        int diasPrazo = biblioteca.realizarEmprestimo(idUsuario, idLivro);
        mostrarInfo("Emprestimo realizado. Prazo: " + diasPrazo + " dias.");
    }

    private void renovar() throws SQLException {
        int id = pedirInteiro("ID do emprestimo para renovar:");
        if (id > 0) {
            biblioteca.renovar(id);
            mostrarInfo("Emprestimo renovado por 7 dias.");
        }
    }

    private void devolver() throws SQLException {
        int id = pedirInteiro("ID do emprestimo para devolucao:");
        if (id > 0) {
            biblioteca.devolver(id);
            mostrarInfo("Devolucao registrada.");
        }
    }

    private void excluirLivro() throws SQLException {
        int id = pedirInteiro("ID do livro para excluir:");
        if (id <= 0) return;
        try {
            livros.deletar(id);
            mostrarInfo("Livro excluido.");
        } catch (SQLException e) {
            if (e.getErrorCode() == 1142 || "42000".equals(e.getSQLState())) {
                JOptionPane.showMessageDialog(null,
                        "ERRO: Acesso Negado! Seu perfil de usuário não tem permissão para excluir registros do sistema.",
                        "Acesso negado", JOptionPane.ERROR_MESSAGE);
            } else {
                throw e;
            }
        }
    }

    private void relatoriosOuBackup() throws SQLException, IOException {
        String[] opcoes = {
                "Livros atrasados", "Ranking de leitura", "Dashboard financeiro", "Gerar backup", "Voltar"
        };
        int opcao = JOptionPane.showOptionDialog(null, "Escolha um relatorio ou backup:",
                "Relatorios", JOptionPane.DEFAULT_OPTION, JOptionPane.PLAIN_MESSAGE,
                null, opcoes, opcoes[0]);
        if (opcao >= 0 && opcao <= 2) {
            String[] views = {
                    "vw_livros_atrasados", "vw_ranking_leitura", "vw_dashboard_financeiro"
            };
            mostrarLista(opcoes[opcao], biblioteca.relatorio(views[opcao]));
        } else if (opcao == 3) {
            String destino = pedirTexto("Caminho completo para salvar o dump SQL:");
            if (!destino.isBlank()) mostrarInfo("Backup criado em " + backup.gerar(usuario, senha, destino));
        }
    }

    private static int pedirInteiro(String mensagem) {
        String valor = JOptionPane.showInputDialog(null, mensagem);
        if (valor == null) return -1;
        try {
            return Integer.parseInt(valor.trim());
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("Informe um numero inteiro valido.");
        }
    }

    private static String pedirTexto(String mensagem) {
        String valor = JOptionPane.showInputDialog(null, mensagem);
        if (valor == null) return "";
        return valor.trim();
    }

    private static void mostrarLista(String titulo, List<String> linhas) {
        String conteudo = linhas.isEmpty() ? "Nenhum registro encontrado." : String.join("\n", linhas);
        JOptionPane.showMessageDialog(null, conteudo, titulo, JOptionPane.INFORMATION_MESSAGE);
    }

    private static void mostrarInfo(String mensagem) {
        JOptionPane.showMessageDialog(null, mensagem, "LibriTech", JOptionPane.INFORMATION_MESSAGE);
    }

    private static void mostrarErro(String mensagem) {
        JOptionPane.showMessageDialog(null, mensagem, "Dados invalidos", JOptionPane.WARNING_MESSAGE);
    }

    private static void mostrarErroBanco(SQLException e) {
        JOptionPane.showMessageDialog(null, "Operacao recusada pelo banco de dados:\n" + e.getMessage(),
                "Erro de banco de dados", JOptionPane.ERROR_MESSAGE);
    }
}
