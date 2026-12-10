# LibriTech — Sistema de Gestao Bibliotecaria

Projeto didatico Java 21 + MySQL 8.4, com interface Swing via `JOptionPane`.
O banco e iniciado pelo Docker Compose com fuso horario `-03:00`, alinhado a
`America/Fortaleza`; as credenciais das quatro contas de aplicacao sao definidas
fora do codigo, em `.env`.

## Iniciar o banco

1. Copie `.env.example` para `.env` e substitua todas as senhas por valores fortes
   (use apenas letras, numeros, ponto, hifen e underscore).
2. Na raiz do projeto execute:

   ```sh
   docker compose up -d
   docker compose ps
   ```

Os scripts em `sql/01_schema.sql`, `sql/02_objects.sql`, `sql/03_seed.sql` e
`docker/create-users.sh` sao executados na primeira inicializacao do volume. Para
recriar um banco de teste do zero, `docker compose down -v` apaga os dados persistidos.
Nao execute esse comando se precisar manter os dados.

Para atualizar um volume criado por uma versao anterior, sem apagar os dados, execute
uma unica vez:

```sh
docker compose exec -T db sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket -uroot' < sql/06_upgrade_existing.sql
docker compose exec -T db sh -c 'MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql --protocol=socket -uroot' < sql/02_objects.sql
docker compose exec -T db sh /docker-entrypoint-initdb.d/04_create-users.sh
```

O primeiro comando persiste o fuso horario, adiciona a associacao da conta de aluno
e a tabela de reservas, e converte o hash de demonstracao antigo, sem recriar o
volume. Nao execute o arquivo de upgrade mais de uma vez.

Contas criadas:

| Conta | Permissao |
|---|---|
| `usr_gerente` | Administracao do schema, dados financeiros, auditoria e backup |
| `usr_bibliotecario` | Operacao; nao pode apagar a auditoria nem consultar preco de custo |
| `usr_estagiario` | Consulta do acervo e execucao do procedimento de emprestimo; DELETE em Livros revogado |
| `usr_aluno` | Apenas view publica e historico proprio via procedure |

O nome de usuario e a senha digitados no login Swing sao credenciais MySQL, nao
credenciais de aplicacao. O programa nunca contem senhas de banco fixas. O menu
confere o perfil escolhido com a conta autenticada pelo MySQL. A conta `usr_aluno`
e associada ao registro de demonstracao Ana por `Usuarios.usuario_banco`; a procedure
de historico nao recebe um ID e nao permite escolher outro aluno. Como as credenciais
`usr_aluno` sao compartilhadas no exercicio, isso representa um unico aluno de
demonstracao. Para separar varios alunos em uso real, cada um precisaria de uma conta
MySQL individual (com os mesmos privilegios de leitura) ou de uma autenticacao de
aplicacao que associe identidades de forma confiavel.

## Iniciar a aplicacao

Tenha Maven e Java 21 instalados. Na raiz:

```sh
mvn compile exec:java
```

Opcionalmente, configure `DB_URL`, por exemplo:

```sh
DB_URL='jdbc:mysql://127.0.0.1:3306/db_libritech?serverTimezone=America/Fortaleza' mvn compile exec:java
```

O menu de funcionario e igual para os tres papeis; operacoes nao autorizadas sao
rejeitadas pelo MySQL. O backup usa `mysqldump` dentro do container, autenticando com
a mesma conta e senha informadas no login. A credencial vai por entrada padrao para
um arquivo temporario protegido, nao por argumento de processo; o dump so substitui
o destino escolhido se o comando terminar com sucesso. O MySQL permite o backup
integral apenas para `usr_gerente`.

## Estrutura e operacoes SQL

- `database/Conexao`: abre JDBC com as credenciais informadas.
- `view`: menus Swing; `service`: coordenacao de casos de uso; `dao`: JDBC;
  `model`: entidades e prazos polimorficos.
- `sql/01_schema.sql`: tabelas, chaves, restricoes e tabela de reservas.
- `sql/02_objects.sql`: gatilhos, views e procedures. Alem das quatro procedures
  pedidas, inclui devolucao transacional, consulta do tipo de usuario e historico
  associado a conta MySQL autenticada.
- `sql/03_seed.sql`: registros ficticios para demonstracao.
- `sql/dump_dados_teste.sql`: carga alternativa com emprestimos demonstrativos.
  Importe depois de `01_schema.sql` e antes de `02_objects.sql`, em vez de `03_seed.sql`,
  para que os triggers nao apliquem novamente as baixas de estoque.
- `sql/04_performance.sql`: EXPLAIN real antes/depois do indice por titulo e outros
  dois indices de busca. Execute uma vez em uma base de demonstracao.
- `sql/05_tests.sql`: chamadas orientadas para validar atomicidade e demais cenarios.
- `sql/06_upgrade_existing.sql`: migracao unica de volumes de versoes anteriores.
- `slides/apresentacao.pdf`: apresentacao pronta; `slides/apresentacao.html` e sua
  origem editavel. Substitua o campo de integrantes pelos nomes do grupo.

`sql/04_performance.sql` exibe as linhas reais do EXPLAIN antes e depois do indice,
sem presumir que o otimizador escolhera `ref`: com poucos registros ele pode preferir
`ALL`. Compare `type`, `key` e `rows` nos resultados gerados pelo MySQL.
Na execucao realizada neste volume (quatro livros), a busca por titulo passou de
`type=ALL`, `key=NULL`, `rows=4` para `type=ref`,
`key=idx_livros_titulo`, `rows=1`. Esse e um resultado observado neste conjunto,
nao uma garantia para outras quantidades ou distribuicoes de dados.

## Cenários de seguranca para a apresentacao

- Entre como `usr_estagiario` e selecione **Excluir livro**. A interface mostra
  “Acesso Negado”; o servidor rejeita o `DELETE` (o direito foi concedido e revogado
  no script de provisionamento para deixar a regra explicita).
- Como `usr_aluno`, `vw_acervo_publico` nao inclui `preco_custo` nem `nota_fiscal`;
  um `SELECT` direto em `Livros` nao e concedido.
- Para testar renovacao, crie em `Reservas` uma reserva `ATIVA` para outro usuario
  e o livro do emprestimo; a procedure consulta essa relacao, nao um texto de status.
- Como `usr_gerente`, exclua um livro sem emprestimos e consulte `Log_Auditoria`.
- A procedure de emprestimo consulta o tipo do usuario por uma rotina com privilegio
  restrito. O Java calcula 7/14 dias polimorficamente e o MySQL valida o prazo,
  atomicidade, limite e estoque.
- Para emprestimo, "pendencia" significa multa nao paga ou emprestimo ativo vencido.
- Para simular o horario fora do expediente sem alterar o relogio do container,
  rode numa sessao MySQL: `SET timestamp=UNIX_TIMESTAMP(CONCAT(CURRENT_DATE, ' 22:00:00'));`
  seguido por `UPDATE Livros SET status=status WHERE id_livro=1`; o trigger deve falhar. Restaure com
  `SET timestamp=0`.

Os dados de exemplo e senhas sao exclusivamente para demonstracao; configure
credenciais proprias antes de iniciar o Docker pela primeira vez.
