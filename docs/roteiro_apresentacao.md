# Roteiro de apresentação — LibriTech

Baseado no ponto 8 do [roteiro oficial do projeto](./Roteiro%20do%20Projeto%202%20%281%29%20%281%29.pdf).

**Duração sugerida:** 7–9 minutos de slides e 5–7 minutos de demonstração.

**Antes da apresentação:** preencher os nomes dos integrantes na capa e conferir o ambiente de demonstração.

## 1. Capa — LibriTech (20 segundos)

**Fala sugerida:**

“Nosso projeto é o LibriTech, um sistema de gestão bibliotecária para a disciplina de Banco de Dados Orientado a Objetos. O foco é mostrar as regras de empréstimo e as permissões sendo aplicadas pelo MySQL, com Java Swing como interface.”

Apresentar o tema e os integrantes. Não exibir senhas nem valores do arquivo `.env`.

## 2. Arquitetura (1 minuto)

**Fala sugerida:**

“A aplicação está dividida em apresentação, serviços, modelos e DAOs. A interface usa `JOptionPane`; os serviços coordenam os casos de uso; os DAOs usam JDBC, `PreparedStatement` e `CallableStatement`. A conexão usa a conta MySQL informada no login. Procedures, triggers e grants fazem as validações críticas no banco.”

Apontar o fluxo:

`view → service → model/DAO → JDBC → MySQL`

Explicar brevemente a herança: `Usuario` é abstrata, `Aluno` e `Funcionario` implementam prazos diferentes por `getDiasPrazoEmprestimo()`.

## 3. Modelo relacional e objetos SQL (1 minuto e 20 segundos)

**Fala sugerida:**

“Usuários e endereços ficam separados; empréstimos relacionam usuário e livro; multas e auditoria registram os efeitos das operações. Uma tabela de reservas permite distinguir uma reserva ativa feita por outro usuário.”

Mostrar as tabelas principais e destacar:

- A view pública não expõe preço de custo nem nota fiscal.
- A view de atrasos e o ranking apoiam a administração.
- O dashboard financeiro é acessível ao gerente.
- Triggers bloqueiam operações fora do horário, empréstimos acima do limite, estoque negativo e registram exclusões de livros.

## 4. Procedures e transações (1 minuto e 20 segundos)

**Fala sugerida:**

“No empréstimo, o Java consulta o tipo do usuário, calcula a data usando o método polimórfico e envia essa data. O MySQL valida o prazo, verifica pendências e estoque, e só confirma a transação se tudo estiver correto. O estoque é decrementado pelo trigger de empréstimo.”

Explicar também:

- O cadastro de usuário e endereço usa uma única transação; falha no endereço causa rollback.
- A devolução calcula R$ 2,00 por dia de atraso, registra a multa pendente e repõe o estoque.
- A renovação adiciona sete dias e falha quando há reserva ativa de outro usuário.
- Neste projeto, “pendência” significa multa não paga ou empréstimo ativo vencido.

## 5. Segurança e privilégios (1 minuto e 20 segundos)

**Fala sugerida:**

“A aplicação conecta com credenciais reais do MySQL. Os funcionários veem o mesmo menu; quem autoriza a operação é o banco. O estagiário, por exemplo, vê a opção de excluir, mas não tem o privilégio `DELETE`.”

Resumir os perfis:

- **Gerente:** administração, dados financeiros e backup.
- **Bibliotecário:** consulta do acervo e procedimentos operacionais, sem exclusão da auditoria.
- **Estagiário:** consulta pública e empréstimo pelo procedimento; `DELETE` em livros revogado.
- **Aluno:** view pública e procedure de histórico próprio, sem acesso direto às tabelas físicas.

**Ponto de demonstração:** a mensagem esperada ao tentar excluir como estagiário é:

“ERRO: Acesso Negado! Seu perfil de usuário não tem permissão para excluir registros do sistema.”

Observação: no ambiente demonstrativo, `usr_aluno` está associado ao registro de Ana. Como essa conta é compartilhada no exercício, isso não representa autenticação individual de vários alunos.

## 6. Desempenho — EXPLAIN (1 minuto)

**Fala sugerida:**

“Executamos a mesma busca por título antes e depois do índice, sem forçar o otimizador. No MySQL 8.4, com quatro livros, observamos `type=ALL`, `key=NULL`, `rows=4` antes; depois, `type=ref`, `key=idx_livros_titulo`, `rows=1`.”

Ressaltar que esse resultado foi medido no conjunto atual e não garante o mesmo plano para outro volume ou distribuição de dados. O script [04_performance.sql](../sql/04_performance.sql) executa a comparação; rode-o uma única vez em uma base de demonstração sem o índice de título.

## 7. Demonstração ao vivo (5–7 minutos)

### Preparação

1. Confirmar que o banco está saudável com `docker compose ps`.
2. Iniciar a aplicação com `mvn compile exec:java`.
3. Usar contas de demonstração configuradas no `.env`, sem projetar ou falar as senhas.
4. Fazer testes que alteram dados em uma base de demonstração. O fuso do banco é `-03:00`.

### Sequência sugerida

1. **Aluno:** consultar o acervo e mostrar que preço de custo não aparece; abrir “Meus empréstimos”. Em uma sessão MySQL com `usr_aluno`, tentar `SELECT preco_custo FROM Livros` e mostrar a recusa.
2. **Bibliotecário:** realizar um empréstimo e mostrar o prazo e a mudança de estoque; registrar a devolução.
3. **Reserva:** manter um empréstimo ativo, criar em `Reservas` uma reserva `ATIVA` para outro usuário e tentar renová-lo. A procedure deve rejeitar a renovação.
4. **Estagiário:** escolher “Excluir livro”, informar um ID existente e mostrar a mensagem de acesso negado. A tentativa deve chegar ao MySQL.
5. **Gerente:** excluir um livro de teste sem empréstimos e consultar `Log_Auditoria` para mostrar o usuário e os dados antigos.
6. **Regras adicionais, se houver tempo:** simular horário às 22h e demonstrar atomicidade do cadastro. Para limite e multa, seguir os passos isolados comentados em [05_tests.sql](../sql/05_tests.sql).
7. **Performance:** mostrar a saída real do `EXPLAIN` e comparar `type`, `key` e `rows`.

### Comandos SQL úteis para a demonstração

Horário comercial (o `UPDATE` deve falhar; execute `SET timestamp=0` depois):

```sql
SET timestamp=UNIX_TIMESTAMP(CONCAT(CURRENT_DATE, ' 22:00:00'));
UPDATE Livros SET status=status WHERE id_livro=1;
SET timestamp=0;
```

Atomicidade (a chamada deve falhar por endereço nulo; depois a contagem deve ser zero):

```sql
CALL sp_transacao_cadastro_completo(
  'Teste Atomicidade', '99999999999', 'atomicidade@example.edu',
  'senha-teste', 'ALUNO', NULL, 'Centro', 'Campina Grande', 'PB'
);
SELECT COUNT(*) FROM Usuarios WHERE cpf='99999999999';
```

Para a renovação, use os IDs do empréstimo ativo e de outro usuário. A reserva deve ser criada antes da chamada:

```sql
INSERT INTO Reservas (id_usuario_fk, id_livro_fk)
VALUES (<id_outro_usuario>, <id_livro>);
CALL sp_renovar_emprestimo(<id_emprestimo>);
```

## Encerramento

**Fala sugerida:**

“O principal resultado é que as restrições de acesso e as regras críticas não dependem apenas dos botões da interface: são verificadas pelo MySQL. Obrigado; estamos disponíveis para perguntas.”

## Checklist final

- [ ] Integrantes preenchidos na capa.
- [ ] Banco iniciado e credenciais de demonstração testadas.
- [ ] Livro de teste disponível para exclusão/auditoria.
- [ ] IDs de usuário, livro, empréstimo e reserva anotados.
- [ ] Comparação real de `EXPLAIN` disponível.
- [ ] Não há senhas ou conteúdo do `.env` nos slides ou na projeção.
