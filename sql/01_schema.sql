CREATE DATABASE IF NOT EXISTS db_libritech CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE db_libritech;

CREATE TABLE Usuarios (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    email VARCHAR(180) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    tipo ENUM('ALUNO', 'GERENTE', 'BIBLIOTECARIO', 'ESTAGIARIO') NOT NULL,
    usuario_banco VARCHAR(80) NULL UNIQUE,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE Enderecos (
    id_endereco INT AUTO_INCREMENT PRIMARY KEY,
    logradouro VARCHAR(180) NOT NULL,
    bairro VARCHAR(100) NOT NULL,
    cidade VARCHAR(100) NOT NULL,
    uf CHAR(2) NOT NULL,
    id_usuario_fk INT NOT NULL,
    CONSTRAINT fk_endereco_usuario FOREIGN KEY (id_usuario_fk)
        REFERENCES Usuarios(id_usuario) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Livros (
    id_livro INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    autor VARCHAR(180) NOT NULL,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    preco_custo DECIMAL(10,2) NOT NULL,
    quantidade_estoque INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'DISPONIVEL',
    nota_fiscal VARCHAR(80) NOT NULL,
    CONSTRAINT chk_livro_preco CHECK (preco_custo >= 0),
    CONSTRAINT chk_livro_estoque CHECK (quantidade_estoque >= 0)
) ENGINE=InnoDB;

CREATE TABLE Emprestimos (
    id_emprestimo INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario_fk INT NOT NULL,
    id_livro_fk INT NOT NULL,
    data_saida DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_prevista DATE NOT NULL,
    data_devolucao DATETIME NULL,
    CONSTRAINT fk_emprestimo_usuario FOREIGN KEY (id_usuario_fk)
        REFERENCES Usuarios(id_usuario) ON DELETE RESTRICT,
    CONSTRAINT fk_emprestimo_livro FOREIGN KEY (id_livro_fk)
        REFERENCES Livros(id_livro) ON DELETE RESTRICT,
    INDEX idx_emprestimos_usuario_ativo (id_usuario_fk, data_devolucao),
    INDEX idx_emprestimos_livro_ativo (id_livro_fk, data_devolucao)
) ENGINE=InnoDB;

CREATE TABLE Reservas (
    id_reserva INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario_fk INT NOT NULL,
    id_livro_fk INT NOT NULL,
    data_reserva DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status ENUM('ATIVA', 'CANCELADA', 'ATENDIDA') NOT NULL DEFAULT 'ATIVA',
    CONSTRAINT fk_reserva_usuario FOREIGN KEY (id_usuario_fk)
        REFERENCES Usuarios(id_usuario) ON DELETE RESTRICT,
    CONSTRAINT fk_reserva_livro FOREIGN KEY (id_livro_fk)
        REFERENCES Livros(id_livro) ON DELETE RESTRICT,
    INDEX idx_reservas_livro_status_usuario (id_livro_fk, status, id_usuario_fk)
) ENGINE=InnoDB;

CREATE TABLE Multas (
    id_multa INT AUTO_INCREMENT PRIMARY KEY,
    id_emprestimo_fk INT NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    pago BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT fk_multa_emprestimo FOREIGN KEY (id_emprestimo_fk)
        REFERENCES Emprestimos(id_emprestimo) ON DELETE RESTRICT,
    CONSTRAINT chk_multa_valor CHECK (valor >= 0),
    UNIQUE KEY uq_multa_emprestimo (id_emprestimo_fk)
) ENGINE=InnoDB;

CREATE TABLE Log_Auditoria (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    tabela_afetada VARCHAR(64) NOT NULL,
    acao VARCHAR(64) NOT NULL,
    usuario_responsavel VARCHAR(288) NOT NULL,
    dados_antigos JSON NOT NULL,
    data_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
