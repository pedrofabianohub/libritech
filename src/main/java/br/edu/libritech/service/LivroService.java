package br.edu.libritech.service;

import br.edu.libritech.dao.LivroDAO;
import br.edu.libritech.model.Livro;

import java.sql.SQLException;
import java.util.List;

public final class LivroService {
    private final LivroDAO dao;

    public LivroService(LivroDAO dao) {
        this.dao = dao;
    }

    public List<String> consultarAcervoDisponivel() throws SQLException {
        return dao.consultarAcervo();
    }

    public void cadastrar(Livro livro) throws SQLException {
        dao.cadastrar(livro);
    }

    public void deletar(int idLivro) throws SQLException {
        dao.deletar(idLivro);
    }
}
