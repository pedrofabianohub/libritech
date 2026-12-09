USE db_libritech;

-- A) Atomicidade: endereco NOT NULL invalido falha depois do INSERT em Usuarios.
-- Espere o erro, depois rode: SELECT COUNT(*) FROM Usuarios WHERE cpf = '99999999999';
-- O resultado esperado e zero. Rode esta chamada isoladamente.
CALL sp_transacao_cadastro_completo(
  'Teste Atomicidade', '99999999999', 'atomicidade@example.edu', 'hash-teste', 'ALUNO',
  NULL, 'Centro', 'Campina Grande', 'PB'
);

-- B) Emprestimo: confirme os IDs de usuario/livro usando os dados de exemplo.
-- CALL sp_transacao_emprestimo(1, 1, DATE_ADD(CURRENT_DATE, INTERVAL 7 DAY));

-- C) Limite: depois de tres emprestimos ativos de um aluno, o quarto deve falhar.
-- D) Renovacao: marque um livro como RESERVADO e renove um emprestimo desse livro; deve falhar.
-- E) Multa: devolucao apos data_prevista gera R$ 2,00 por dia.
-- F) Auditoria: como gerente, delete um livro sem emprestimos e confira Log_Auditoria.
-- G) Horario: teste em ambiente de teste com o relogio do container fora de 08:00-18:00.
