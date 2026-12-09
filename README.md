# LibriTech — Sistema de Gestao Bibliotecaria

Projeto didatico Java 21 + MySQL 8.4, com interface Swing via `JOptionPane`.
O banco e iniciado pelo Docker Compose; as credenciais das quatro contas de aplicacao
sao definidas fora do codigo, em `.env`.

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

Contas criadas:

| Conta | Permissao |
|---|---|
| `usr_gerente` | Administracao do schema, dados financeiros, auditoria e backup |
| `usr_bibliotecario` | Operacao; nao pode apagar a auditoria nem consultar preco de custo |
| `usr_estagiario` | Consulta do acervo e execucao do procedimento de emprestimo; DELETE em Livros revogado |
| `usr_aluno` | Apenas view publica e historico via procedure |

O nome de usuario e a senha digitados no login Swing sao credenciais MySQL, nao
credenciais de aplicacao. O programa nunca contem senhas de banco fixas. O MySQL
armazena apenas um papel comum `usr_aluno`, portanto a identificacao do aluno para
consultar historico e solicitada na tela; em um sistema real, cada pessoa precisaria
de identidade propria no banco ou de um mecanismo de autenticacao de aplicacao.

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
rejeitadas pelo MySQL. O menu de relatorios tenta consultar views especificas. O backup usa `mysqldump`
dentro do container do banco, sem expor senhas em argumentos de processo, e pede o
caminho de destino; somente `usr_gerente` gera o dump integral.

## Estrutura e operacoes SQL

- `sql/01_schema.sql`: tabelas, chaves, restricoes e indices de integridade.
- `sql/02_objects.sql`: gatilhos, views e procedures. Alem das quatro procedures
  pedidas, inclui devolucao transacional e historico para suportar os menus.
- `sql/03_seed.sql`: registros ficticios para demonstracao.
- `sql/dump_dados_teste.sql`: exportacao somente dos dados de demonstracao; requer
  que o schema ja tenha sido criado.
- `sql/04_performance.sql`: roteiro de `EXPLAIN` antes/depois e tres indices de busca.
- `sql/05_tests.sql`: chamadas orientadas para validar atomicidade e demais cenarios.
- `slides/apresentacao.pdf`: apresentacao pronta; `slides/apresentacao.html` e sua
  origem editavel. Substitua o campo de integrantes pelos nomes do grupo.

Para demonstrar `EXPLAIN`, rode primeiro:

```sql
EXPLAIN SELECT id_livro, titulo FROM Livros WHERE titulo = 'Estruturas de Dados';
```

Depois execute `sql/04_performance.sql`. O script inclui uma consulta `EXPLAIN` com
`FORCE INDEX` para tornar `ref` visivel mesmo no pequeno conjunto de exemplo. Compare
tambem sem essa dica: com poucos registros o otimizador pode continuar preferindo
`ALL`; em producao a escolha deve ser medida com volume representativo.

## Cenários de seguranca para a apresentacao

- Entre como `usr_estagiario` e selecione **Excluir livro**. A interface mostra
  “Acesso Negado”; o servidor rejeita o `DELETE` (o direito foi concedido e revogado
  no script de provisionamento para deixar a regra explicita).
- Como `usr_aluno`, `vw_acervo_publico` nao inclui `preco_custo` nem `nota_fiscal`;
  um `SELECT` direto em `Livros` nao e concedido.
- Como `usr_gerente`, exclua um livro sem emprestimos e consulte `Log_Auditoria`.
- A procedure de emprestimo calcula o prazo em Java usando o tipo concreto (`Aluno`
  ou `Funcionario`), e o banco controla atomicidade, limite, estoque e multas.
- Para simular o horario fora do expediente sem alterar o relogio do container,
  rode numa sessao MySQL: `SET timestamp=UNIX_TIMESTAMP('2026-12-09 22:00:00');`
  seguido por um `UPDATE Livros ...`; o trigger deve falhar. Restaure com
  `SET timestamp=0`.

Os dados de exemplo e senhas sao exclusivamente para demonstracao; configure
credenciais proprias antes de iniciar o Docker pela primeira vez.
