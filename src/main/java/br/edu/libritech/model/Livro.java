package br.edu.libritech.model;

import java.math.BigDecimal;

public final class Livro {
    private int id;
    private String titulo;
    private String autor;
    private String isbn;
    private BigDecimal precoCusto;
    private int quantidadeEstoque;
    private String status;
    private String notaFiscal;

    public int getId() {
        return id;
    }

    public void setId(int id) {
        if (id < 0) throw new IllegalArgumentException("ID invalido.");
        this.id = id;
    }

    public String getTitulo() {
        return titulo;
    }

    public void setTitulo(String titulo) {
        if (titulo == null || titulo.isBlank()) throw new IllegalArgumentException("Titulo obrigatorio.");
        this.titulo = titulo;
    }

    public String getAutor() {
        return autor;
    }

    public void setAutor(String autor) {
        if (autor == null || autor.isBlank()) throw new IllegalArgumentException("Autor obrigatorio.");
        this.autor = autor;
    }

    public String getIsbn() {
        return isbn;
    }

    public void setIsbn(String isbn) {
        if (isbn == null || isbn.isBlank()) throw new IllegalArgumentException("ISBN obrigatorio.");
        this.isbn = isbn;
    }

    public BigDecimal getPrecoCusto() {
        return precoCusto;
    }

    public void setPrecoCusto(BigDecimal precoCusto) {
        if (precoCusto == null || precoCusto.signum() < 0) throw new IllegalArgumentException("Preco nao pode ser negativo.");
        this.precoCusto = precoCusto;
    }

    public int getQuantidadeEstoque() {
        return quantidadeEstoque;
    }

    public void setQuantidadeEstoque(int quantidadeEstoque) {
        if (quantidadeEstoque < 0) throw new IllegalArgumentException("Estoque nao pode ser negativo.");
        this.quantidadeEstoque = quantidadeEstoque;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        if (status == null || status.isBlank()) throw new IllegalArgumentException("Status obrigatorio.");
        this.status = status;
    }

    public String getNotaFiscal() {
        return notaFiscal;
    }

    public void setNotaFiscal(String notaFiscal) {
        if (notaFiscal == null || notaFiscal.isBlank()) throw new IllegalArgumentException("Nota fiscal obrigatoria.");
        this.notaFiscal = notaFiscal;
    }
}
