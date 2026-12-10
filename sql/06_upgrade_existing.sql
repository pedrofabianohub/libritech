USE db_libritech;

-- Execute uma unica vez em volumes criados por versoes anteriores do projeto.
SET PERSIST time_zone = '-03:00';

ALTER TABLE Usuarios
    ADD COLUMN usuario_banco VARCHAR(80) NULL UNIQUE;

CREATE TABLE IF NOT EXISTS Reservas (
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

UPDATE Usuarios
SET usuario_banco = 'usr_aluno'
WHERE email = 'ana.aluna@example.edu' AND tipo = 'ALUNO';

UPDATE Usuarios
SET senha = SHA2(senha, 256)
WHERE senha = 'hash-demo-substituir';
