package br.edu.libritech.model;

public final class Funcionario extends Usuario {
    public Funcionario(int id, String nome, String cpf, String login, String senha) {
        super(id, nome, cpf, login, senha);
    }

    public Funcionario(int id) {
        super(id);
    }

    @Override
    public int getDiasPrazoEmprestimo() {
        return 14;
    }
}
