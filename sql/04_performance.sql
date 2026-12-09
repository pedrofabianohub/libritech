USE db_libritech;

-- Antes do indice: execute EXPLAIN SELECT id_livro, titulo FROM Livros WHERE titulo = 'Estruturas de Dados';
-- Espera-se type=ALL na tabela Livros em um acervo de tamanho suficiente.
-- O indice por prefixo atende buscas por titulo sem indexar toda a coluna VARCHAR.
CREATE INDEX idx_livros_titulo ON Livros (titulo(100));
-- Depois: repita a consulta acima; espera-se type=ref.
-- FORCE INDEX deixa a demonstracao didatica repetivel mesmo com poucos registros;
-- em producao, compare tambem sem a dica para observar a decisao do otimizador.
EXPLAIN SELECT id_livro, titulo FROM Livros FORCE INDEX (idx_livros_titulo)
WHERE titulo = 'Estruturas de Dados';

-- CPF ja possui indice UNIQUE, essencial para localizar usuarios por CPF no login.
-- Este indice acelera a busca de emprestimos ativos por usuario (historico e limite).
CREATE INDEX idx_emprestimos_usuario_prevista ON Emprestimos (id_usuario_fk, data_prevista);
-- Este indice acelera relatorios de emprestimos pendentes/atrasados.
CREATE INDEX idx_emprestimos_prevista_devolucao ON Emprestimos (data_prevista, data_devolucao);
