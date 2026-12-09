package br.edu.libritech;

import br.edu.libritech.dao.BibliotecaDAO;
import br.edu.libritech.dao.LivroDAO;
import br.edu.libritech.model.Livro;
import br.edu.libritech.model.Usuario;

import javax.swing.JPasswordField;
import javax.swing.JOptionPane;
import java.io.File;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.List;

public final class Main {
    private static final String[] PERFIS = {"Funcionario", "Aluno", "Sair"};
    private static final String[] MENU_ALUNO = {"Consultar acervo disponivel", "Meus emprestimos", "Sair"};
    private static final String[] MENU_FUNCIONARIO = {
            "Cadastrar livro (aquisicao)", "Realizar emprestimo", "Renovar emprestimo",
            "Realizar devolucao", "Excluir livro", "Relatorios / Backup", "Sair"
    };

    private Main() {
    }

    public static void main(String[] args) {
        int perfil = JOptionPane.showOptionDialog(null, "Qual e o seu perfil de acesso?",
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
            Arrays.fill(senha, '\0');
            if (perfil == 1) menuAluno(conexao);
            else menuFuncionario(conexao, usuario.trim());
        } catch (SQLException e) {
            JOptionPane.showMessageDialog(null, "Nao foi possivel conectar ou executar a operacao:\n" + e.getMessage(),
                    "Erro de banco de dados", JOptionPane.ERROR_MESSAGE);
        } finally {
            Arrays.fill(senha, '\0');
        }
    }

    private static void menuAluno(Connection conexao) {
        LivroDAO livros = new LivroDAO(conexao);
        BibliotecaDAO biblioteca = new BibliotecaDAO(conexao);
        int escolha;
        do {
            escolha = JOptionPane.showOptionDialog(null, "Menu do aluno", "LibriTech",
                    JOptionPane.DEFAULT_OPTION, JOptionPane.PLAIN_MESSAGE, null, MENU_ALUNO, MENU_ALUNO[0]);
            try {
                if (escolha == 0) mostrarLista("Acervo publico", livros.consultarAcervo());
                if (escolha == 1) {
                    int id = pedirInteiro("Informe seu ID de usuario:");
                    if (id > 0) mostrarLista("Meus emprestimos", biblioteca.historico(id));
                }
            } catch (SQLException e) {
                mostrarErroBanco(e);
            } catch (IllegalArgumentException e) {
                mostrarErro(e.getMessage());
            }
        } while (escolha != 2 && escolha >= 0);
    }

    private static void menuFuncionario(Connection conexao, String usuario) {
        LivroDAO livros = new LivroDAO(conexao);
        BibliotecaDAO biblioteca = new BibliotecaDAO(conexao);
        int escolha;
        do {
            escolha = JOptionPane.showOptionDialog(null, "Menu do funcionario", "LibriTech",
                    JOptionPane.DEFAULT_OPTION, JOptionPane.PLAIN_MESSAGE, null,
                    MENU_FUNCIONARIO, MENU_FUNCIONARIO[0]);
            try {
                switch (escolha) {
                    case 0 -> cadastrarLivro(livros);
                    case 1 -> emprestar(biblioteca);
                    case 2 -> {
                        int id = pedirInteiro("ID do emprestimo para renovar:");
                        if (id > 0) {
                            biblioteca.renovar(id);
                            mostrarInfo("Emprestimo renovado por 7 dias.");
                        }
                    }
                    case 3 -> {
                        int id = pedirInteiro("ID do emprestimo para devolucao:");
                        if (id > 0) {
                            biblioteca.devolver(id);
                            mostrarInfo("Devolucao registrada.");
                        }
                    }
                    case 4 -> {
                        int id = pedirInteiro("ID do livro para excluir:");
                        if (id > 0) {
                            try {
                                livros.deletar(id);
                                mostrarInfo("Livro excluido.");
                            } catch (SQLException e) {
                                if (e.getErrorCode() == 1142 || "42000".equals(e.getSQLState())) {
                                    JOptionPane.showMessageDialog(null,
                                            "ERRO: Acesso Negado! Seu perfil de usuario nao tem permissao para excluir registros do sistema.",
                                            "Acesso negado", JOptionPane.ERROR_MESSAGE);
                                } else {
                                    mostrarErroBanco(e);
                                }
                            }
                        }
                    }
                    case 5 -> relatoriosOuBackup(usuario, biblioteca);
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

    private static void cadastrarLivro(LivroDAO dao) throws SQLException {
        Livro livro = new Livro();
        livro.setTitulo(pedirTexto("Titulo:"));
        livro.setAutor(pedirTexto("Autor:"));
        livro.setIsbn(pedirTexto("ISBN:"));
        livro.setPrecoCusto(new BigDecimal(pedirTexto("Preco de custo (ex.: 49.90):").replace(',', '.')));
        livro.setQuantidadeEstoque(pedirInteiro("Quantidade inicial:"));
        livro.setNotaFiscal(pedirTexto("Numero da nota fiscal:"));
        dao.cadastrar(livro);
        mostrarInfo("Livro cadastrado.");
    }

    private static void emprestar(BibliotecaDAO dao) throws SQLException {
        int idUsuario = pedirInteiro("ID do usuario:");
        if (idUsuario <= 0) return;
        int idLivro = pedirInteiro("ID do livro:");
        if (idLivro <= 0) return;
        Usuario pessoa = dao.buscarUsuarioEmprestimo(idUsuario);
        dao.realizarEmprestimo(idUsuario, idLivro, pessoa.getDiasPrazoEmprestimo());
        mostrarInfo("Emprestimo realizado. Prazo: " + pessoa.getDiasPrazoEmprestimo() + " dias.");
    }

    private static void relatoriosOuBackup(String usuario, BibliotecaDAO biblioteca)
            throws SQLException, IOException {
        String[] opcoes = {"Livros atrasados", "Ranking de leitura", "Dashboard financeiro", "Gerar backup", "Voltar"};
        int opcao = JOptionPane.showOptionDialog(null, "Escolha um relatorio ou backup:", "Relatorios",
                JOptionPane.DEFAULT_OPTION, JOptionPane.PLAIN_MESSAGE, null, opcoes, opcoes[0]);
        if (opcao >= 0 && opcao <= 2) {
            String[] views = {"vw_livros_atrasados", "vw_ranking_leitura", "vw_dashboard_financeiro"};
            mostrarLista(opcoes[opcao], biblioteca.relatorio(views[opcao]));
        } else if (opcao == 3) {
            gerarBackup(usuario);
        }
    }

    private static void gerarBackup(String usuario) throws IOException, SQLException {
        if (!"usr_gerente".equals(usuario)) {
            throw new SQLException("Somente usr_gerente pode gerar o backup integral.");
        }
        String destino = pedirTexto("Caminho completo para salvar o dump SQL:");
        if (destino.isBlank()) return;
        String comando = "MYSQL_PWD=\"$USR_GERENTE_PASSWORD\" exec mysqldump --host=127.0.0.1 " +
                "--user=usr_gerente --single-transaction --no-tablespaces --databases db_libritech";
        ProcessBuilder builder = new ProcessBuilder("docker", "compose", "exec", "-T", "db", "sh", "-c", comando);
        File arquivo = new File(destino);
        builder.directory(new File(System.getProperty("user.dir")));
        builder.redirectOutput(arquivo);
        builder.redirectError(ProcessBuilder.Redirect.PIPE);
        Process processo = builder.start();
        String erro;
        try (var stream = processo.getErrorStream()) {
            erro = new String(stream.readAllBytes());
        }
        try {
            int codigo = processo.waitFor();
            if (codigo != 0) throw new IOException(erro.isBlank()
                    ? "mysqldump retornou codigo " + codigo : erro.trim());
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new IOException("Backup interrompido.", e);
        }
        mostrarInfo("Backup criado em " + arquivo.getAbsolutePath());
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
