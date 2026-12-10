package br.edu.libritech.model;

public abstract class Usuario {
    private int id;
    private String nome;
    private String cpf;
    private String login;
    private String senha;

    protected Usuario(int id, String nome, String cpf, String login, String senha) {
        setId(id);
        setNome(nome);
        setCpf(cpf);
        setLogin(login);
        setSenha(senha);
    }

    protected Usuario(int id) {
        setId(id);
    }

    public abstract int getDiasPrazoEmprestimo();

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) throw new IllegalArgumentException("ID invalido.");
        this.id = id;
    }

    public String getNome() {
        return nome;
    }

    public void setNome(String nome) {
        if (nome == null || nome.isBlank()) throw new IllegalArgumentException("Nome obrigatorio.");
        this.nome = nome;
    }

    public String getCpf() {
        return cpf;
    }

    public void setCpf(String cpf) {
        if (cpf == null || !cpf.matches("\\d{11}")) throw new IllegalArgumentException("CPF deve ter 11 digitos.");
        this.cpf = cpf;
    }

    public String getLogin() {
        return login;
    }

    public void setLogin(String login) {
        if (login == null || login.isBlank()) throw new IllegalArgumentException("Login obrigatorio.");
        this.login = login;
    }

    public String getSenha() {
        return senha;
    }

    public void setSenha(String senha) {
        if (senha == null || senha.isBlank()) throw new IllegalArgumentException("Senha obrigatoria.");
        this.senha = senha;
    }
}
