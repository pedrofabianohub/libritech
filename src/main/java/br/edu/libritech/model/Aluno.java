package br.edu.libritech.model;

public final class Aluno extends Usuario {
    public Aluno(int id, String nome, String cpf, String login, String senha) {
        super(id, nome, cpf, login, senha);
    }

    public Aluno(int id) {
        super(id);
    }

    @Override
    public int getDiasPrazoEmprestimo() {
        return 7;
    }
}
