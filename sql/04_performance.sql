USE db_libritech;

-- Execute uma vez em uma base de demonstracao. Compare type, key e rows nos dois resultados.
-- O resultado depende do volume real e da decisao do otimizador; nao se presume uma melhoria.
EXPLAIN SELECT id_livro, titulo FROM Livros WHERE titulo = 'Estruturas de Dados';

-- Busca por titulo, usada na localizacao de itens do acervo.
CREATE INDEX idx_livros_titulo ON Livros (titulo(100));
EXPLAIN SELECT id_livro, titulo FROM Livros WHERE titulo = 'Estruturas de Dados';

-- Emprestimos por usuario e prazo sao usados no historico e na checagem de atraso.
CREATE INDEX idx_emprestimos_usuario_prevista ON Emprestimos (id_usuario_fk, data_prevista);
-- Relatorios de atraso filtram por data prevista e ausencia de devolucao.
CREATE INDEX idx_emprestimos_prevista_devolucao ON Emprestimos (data_prevista, data_devolucao);

EXPLAIN SELECT id_emprestimo FROM Emprestimos
WHERE id_usuario_fk = 1 AND data_prevista >= CURRENT_DATE;
EXPLAIN SELECT id_emprestimo FROM Emprestimos
WHERE data_prevista < CURRENT_DATE AND data_devolucao IS NULL;
