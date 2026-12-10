USE db_libritech;

-- Execute isoladamente como usr_gerente durante o horario permitido.
-- O erro do endereco e esperado; depois confirme que o usuario foi desfeito.
CALL sp_transacao_cadastro_completo(
  'Teste Atomicidade', '99999999999', 'atomicidade@example.edu', 'hash-teste', 'ALUNO',
  NULL, 'Centro', 'Campina Grande', 'PB'
);
-- SELECT COUNT(*) FROM Usuarios WHERE cpf = '99999999999'; -- esperado: 0

-- Emprestimo: Java consulta o tipo pela procedure, calcula 7/14 dias e envia a data prevista.
-- Para testar diretamente, escolha usuario/livro validos e passe a data correta:
-- CALL sp_transacao_emprestimo(<id_usuario>, <id_livro>, DATE_ADD(CURRENT_DATE, INTERVAL 7 DAY));

-- Limite: com tres emprestimos ativos do aluno, a quarta chamada deve falhar sem baixar estoque.
-- Renovacao: crie uma reserva ATIVA para outro usuario e o mesmo livro; renove o emprestimo
-- ativo e confirme que a procedure falha sem alterar data_prevista.
-- Multa: simule atraso em uma base descartavel; confira OUT e devolucao.
-- Auditoria: como usr_gerente, exclua um livro sem dependencias e consulte Log_Auditoria.
-- Horario: SET timestamp=UNIX_TIMESTAMP(CONCAT(CURRENT_DATE, ' 22:00:00'));
-- UPDATE Livros SET status=status WHERE id_livro=1;
-- Restaure com SET timestamp=0. Execute em uma sessao de teste.
-- Acesso: como usr_estagiario, tente DELETE em Livros; o esperado e erro 1142.
-- Como usr_aluno, SELECT em vw_acervo_publico funciona e SELECT direto em Livros falha.
-- Historico: usr_aluno chama sp_historico_usuario() sem ID; o banco associa a conta MySQL.
