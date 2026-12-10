package br.edu.libritech.service;

import br.edu.libritech.dao.BibliotecaDAO;
import br.edu.libritech.model.Usuario;

import java.sql.SQLException;
import java.time.LocalDate;
import java.util.List;

public final class BibliotecaService {
    private final BibliotecaDAO dao;

    public BibliotecaService(BibliotecaDAO dao) {
        this.dao = dao;
    }

    public int realizarEmprestimo(int idUsuario, int idLivro) throws SQLException {
        Usuario usuario = dao.buscarUsuarioEmprestimo(idUsuario);
        int diasPrazo = usuario.getDiasPrazoEmprestimo();
        LocalDate dataPrevista = dao.dataAtualBanco().plusDays(diasPrazo);
        dao.realizarEmprestimo(idUsuario, idLivro, dataPrevista);
        return diasPrazo;
    }

    public void renovar(int idEmprestimo) throws SQLException {
        dao.renovar(idEmprestimo);
    }

    public void devolver(int idEmprestimo) throws SQLException {
        dao.devolver(idEmprestimo);
    }

    public List<String> historicoDoAluno() throws SQLException {
        return dao.historico();
    }

    public List<String> relatorio(String view) throws SQLException {
        return dao.relatorio(view);
    }
}
