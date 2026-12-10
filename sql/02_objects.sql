USE db_libritech;
DELIMITER $$

DROP TRIGGER IF EXISTS trg_trava_horario_comercial_insert$$
DROP TRIGGER IF EXISTS trg_trava_horario_comercial_update$$
DROP TRIGGER IF EXISTS trg_auditoria_delecao$$
DROP TRIGGER IF EXISTS trg_limite_emprestimos$$
DROP TRIGGER IF EXISTS trg_preventiva_estoque$$

CREATE TRIGGER trg_trava_horario_comercial_insert
BEFORE INSERT ON Livros
FOR EACH ROW
BEGIN
    IF TIME(CURRENT_TIMESTAMP) < '08:00:00' OR TIME(CURRENT_TIMESTAMP) >= '18:00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Operacao permitida somente entre 08:00 e 18:00';
    END IF;
END$$

CREATE TRIGGER trg_trava_horario_comercial_update
BEFORE UPDATE ON Livros
FOR EACH ROW
BEGIN
    IF TIME(CURRENT_TIMESTAMP) < '08:00:00' OR TIME(CURRENT_TIMESTAMP) >= '18:00:00' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Operacao permitida somente entre 08:00 e 18:00';
    END IF;
END$$

CREATE TRIGGER trg_auditoria_delecao
AFTER DELETE ON Livros
FOR EACH ROW
BEGIN
    INSERT INTO Log_Auditoria (tabela_afetada, acao, usuario_responsavel, dados_antigos)
    VALUES ('Livros', 'DELETE', USER(),
            JSON_OBJECT('id_livro', OLD.id_livro, 'titulo', OLD.titulo, 'autor', OLD.autor,
                        'isbn', OLD.isbn, 'preco_custo', OLD.preco_custo,
                        'quantidade_estoque', OLD.quantidade_estoque, 'status', OLD.status,
                        'nota_fiscal', OLD.nota_fiscal));
END$$

CREATE TRIGGER trg_limite_emprestimos
BEFORE INSERT ON Emprestimos
FOR EACH ROW
BEGIN
    DECLARE v_tipo VARCHAR(20);
    DECLARE v_ativos INT DEFAULT 0;
    DECLARE v_estoque INT DEFAULT 0;
    SELECT tipo INTO v_tipo FROM Usuarios WHERE id_usuario = NEW.id_usuario_fk FOR UPDATE;
    IF v_tipo = 'ALUNO' THEN
        SELECT COUNT(*) INTO v_ativos FROM Emprestimos
        WHERE id_usuario_fk = NEW.id_usuario_fk AND data_devolucao IS NULL;
        IF v_ativos >= 3 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Aluno ja possui o limite de 3 emprestimos ativos';
        END IF;
    END IF;
    SELECT quantidade_estoque INTO v_estoque FROM Livros WHERE id_livro = NEW.id_livro_fk FOR UPDATE;
    IF v_estoque <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Livro indisponivel ou sem estoque';
    END IF;
    UPDATE Livros
       SET quantidade_estoque = quantidade_estoque - 1,
           status = IF(quantidade_estoque - 1 = 0, 'INDISPONIVEL', 'DISPONIVEL')
     WHERE id_livro = NEW.id_livro_fk;
END$$

CREATE TRIGGER trg_preventiva_estoque
BEFORE UPDATE ON Livros
FOR EACH ROW
BEGIN
    IF NEW.quantidade_estoque < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Estoque nao pode ficar negativo';
    END IF;
END$$

CREATE OR REPLACE VIEW vw_acervo_publico AS
SELECT id_livro, titulo, autor, isbn, quantidade_estoque, status
FROM Livros;

CREATE OR REPLACE VIEW vw_livros_atrasados AS
SELECT e.id_emprestimo, e.id_usuario_fk, u.nome, u.email, e.id_livro_fk,
       l.titulo, e.data_prevista, DATEDIFF(CURRENT_DATE, e.data_prevista) AS dias_atraso
FROM Emprestimos e
JOIN Usuarios u ON u.id_usuario = e.id_usuario_fk
JOIN Livros l ON l.id_livro = e.id_livro_fk
WHERE e.data_devolucao IS NULL AND e.data_prevista < CURRENT_DATE;

CREATE OR REPLACE VIEW vw_ranking_leitura AS
SELECT l.id_livro, l.titulo, l.autor, COUNT(e.id_emprestimo) AS total_emprestimos
FROM Livros l
LEFT JOIN Emprestimos e ON e.id_livro_fk = l.id_livro
GROUP BY l.id_livro, l.titulo, l.autor
ORDER BY total_emprestimos DESC, l.titulo
LIMIT 10;

CREATE OR REPLACE VIEW vw_dashboard_financeiro AS
SELECT COALESCE(SUM(CASE WHEN pago = TRUE THEN valor ELSE 0 END), 0.00) AS total_multas_arrecadadas,
       COALESCE(SUM(CASE WHEN pago = FALSE THEN valor ELSE 0 END), 0.00) AS total_multas_pendentes
FROM Multas;

DROP PROCEDURE IF EXISTS sp_transacao_emprestimo$$
DROP PROCEDURE IF EXISTS sp_renovar_emprestimo$$
DROP PROCEDURE IF EXISTS sp_calcular_multa$$
DROP PROCEDURE IF EXISTS sp_transacao_cadastro_completo$$
DROP PROCEDURE IF EXISTS sp_transacao_devolucao$$
DROP PROCEDURE IF EXISTS sp_historico_usuario$$
DROP PROCEDURE IF EXISTS sp_obter_tipo_usuario$$

CREATE PROCEDURE sp_transacao_emprestimo(
    IN p_id_usuario INT,
    IN p_id_livro INT,
    IN p_data_prevista DATE
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_estoque INT;
    DECLARE v_pendencias INT DEFAULT 0;
    DECLARE v_atrasados INT DEFAULT 0;
    DECLARE v_user_tipo VARCHAR(20);
    DECLARE v_prazo_dias INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    SELECT tipo INTO v_user_tipo FROM Usuarios WHERE id_usuario = p_id_usuario FOR UPDATE;
    IF v_user_tipo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario nao encontrado';
    END IF;
    SET v_prazo_dias = IF(v_user_tipo = 'ALUNO', 7, 14);
    SELECT COUNT(*) INTO v_pendencias FROM Multas m
      JOIN Emprestimos e ON e.id_emprestimo = m.id_emprestimo_fk
      WHERE e.id_usuario_fk = p_id_usuario AND m.pago = FALSE;
    SELECT COUNT(*) INTO v_atrasados
      FROM Emprestimos
      WHERE id_usuario_fk = p_id_usuario
        AND data_devolucao IS NULL
        AND data_prevista < CURRENT_DATE;
    SET v_pendencias = v_pendencias + v_atrasados;
    IF v_pendencias > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario possui pendencias de emprestimo ou multa';
    END IF;
    SELECT quantidade_estoque INTO v_estoque FROM Livros WHERE id_livro = p_id_livro FOR UPDATE;
    IF v_estoque IS NULL OR v_estoque <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Livro indisponivel ou sem estoque';
    END IF;
    IF p_data_prevista IS NULL
       OR p_data_prevista <> DATE_ADD(CURRENT_DATE, INTERVAL v_prazo_dias DAY) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Data prevista invalida para o tipo de usuario';
    END IF;
    INSERT INTO Emprestimos (id_usuario_fk, id_livro_fk, data_prevista)
    VALUES (p_id_usuario, p_id_livro, p_data_prevista);
    COMMIT;
END$$

CREATE PROCEDURE sp_renovar_emprestimo(IN p_id_emprestimo INT)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_data_prevista DATE;
    DECLARE v_id_livro INT;
    DECLARE v_id_usuario INT;
    DECLARE v_reservas INT DEFAULT 0;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT e.data_prevista, e.id_livro_fk, e.id_usuario_fk
      INTO v_data_prevista, v_id_livro, v_id_usuario
      FROM Emprestimos e JOIN Livros l ON l.id_livro = e.id_livro_fk
      WHERE e.id_emprestimo = p_id_emprestimo AND e.data_devolucao IS NULL
      FOR UPDATE;
    IF v_id_livro IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Emprestimo ativo nao encontrado';
    END IF;
    SELECT COUNT(*) INTO v_reservas
      FROM Reservas
      WHERE id_livro_fk = v_id_livro
        AND id_usuario_fk <> v_id_usuario
        AND status = 'ATIVA';
    IF v_reservas > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Renovacao negada: livro reservado por outro usuario';
    END IF;
    UPDATE Emprestimos
       SET data_prevista = DATE_ADD(GREATEST(v_data_prevista, CURRENT_DATE), INTERVAL 7 DAY)
     WHERE id_emprestimo = p_id_emprestimo;
    COMMIT;
END$$

CREATE PROCEDURE sp_calcular_multa(IN p_id_emprestimo INT, OUT p_valor_multa DECIMAL(10,2))
SQL SECURITY DEFINER
BEGIN
    DECLARE v_data_prevista DATE;
    DECLARE v_data_devolucao DATETIME;
    SET p_valor_multa = NULL;
    SELECT data_prevista, data_devolucao INTO v_data_prevista, v_data_devolucao
      FROM Emprestimos WHERE id_emprestimo = p_id_emprestimo;
    IF v_data_prevista IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Emprestimo nao encontrado';
    END IF;
    SET p_valor_multa = GREATEST(DATEDIFF(COALESCE(DATE(v_data_devolucao), CURRENT_DATE), v_data_prevista), 0) * 2.00;
END$$

CREATE PROCEDURE sp_transacao_cadastro_completo(
    IN p_nome VARCHAR(150),
    IN p_cpf CHAR(11),
    IN p_email VARCHAR(180),
    IN p_senha VARCHAR(255),
    IN p_tipo VARCHAR(20),
    IN p_logradouro VARCHAR(180),
    IN p_bairro VARCHAR(100),
    IN p_cidade VARCHAR(100),
    IN p_uf CHAR(2)
)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_usuario INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    INSERT INTO Usuarios (nome, cpf, email, senha, tipo)
    VALUES (p_nome, p_cpf, p_email, SHA2(p_senha, 256), p_tipo);
    SET v_id_usuario = LAST_INSERT_ID();
    INSERT INTO Enderecos (logradouro, bairro, cidade, uf, id_usuario_fk)
    VALUES (p_logradouro, p_bairro, p_cidade, p_uf, v_id_usuario);
    COMMIT;
END$$

CREATE PROCEDURE sp_transacao_devolucao(IN p_id_emprestimo INT)
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_livro INT;
    DECLARE v_data_prevista DATE;
    DECLARE v_valor_multa DECIMAL(10,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    START TRANSACTION;
    SELECT id_livro_fk, data_prevista INTO v_id_livro, v_data_prevista
      FROM Emprestimos WHERE id_emprestimo = p_id_emprestimo AND data_devolucao IS NULL FOR UPDATE;
    IF v_id_livro IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Emprestimo ativo nao encontrado';
    END IF;
    SET v_valor_multa = GREATEST(DATEDIFF(CURRENT_DATE, v_data_prevista), 0) * 2.00;
    UPDATE Emprestimos SET data_devolucao = CURRENT_TIMESTAMP
      WHERE id_emprestimo = p_id_emprestimo AND data_devolucao IS NULL;
    IF v_valor_multa > 0 THEN
        INSERT INTO Multas (id_emprestimo_fk, valor, pago)
        VALUES (p_id_emprestimo, v_valor_multa, FALSE)
        ON DUPLICATE KEY UPDATE valor = VALUES(valor), pago = FALSE;
    END IF;
    UPDATE Livros SET quantidade_estoque = quantidade_estoque + 1, status = 'DISPONIVEL'
      WHERE id_livro = v_id_livro;
    COMMIT;
END$$

CREATE PROCEDURE sp_obter_tipo_usuario(IN p_id_usuario INT, OUT p_tipo VARCHAR(20))
SQL SECURITY DEFINER
BEGIN
    SET p_tipo = NULL;
    SELECT tipo INTO p_tipo FROM Usuarios WHERE id_usuario = p_id_usuario;
    IF p_tipo IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Usuario nao encontrado';
    END IF;
END$$

CREATE PROCEDURE sp_historico_usuario()
SQL SECURITY DEFINER
BEGIN
    DECLARE v_id_usuario INT DEFAULT NULL;
    SELECT id_usuario INTO v_id_usuario
      FROM Usuarios
      WHERE usuario_banco = SUBSTRING_INDEX(USER(), '@', 1)
        AND tipo = 'ALUNO';
    IF v_id_usuario IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Conta MySQL sem aluno associado';
    END IF;
    SELECT e.id_emprestimo, l.titulo, e.data_saida, e.data_prevista, e.data_devolucao
    FROM Emprestimos e JOIN Livros l ON l.id_livro = e.id_livro_fk
    WHERE e.id_usuario_fk = v_id_usuario
    ORDER BY e.data_saida DESC;
END$$

DELIMITER ;
