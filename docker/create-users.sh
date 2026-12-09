#!/bin/bash
set -eu

for name in USR_GERENTE_PASSWORD USR_BIBLIOTECARIO_PASSWORD USR_ESTAGIARIO_PASSWORD USR_ALUNO_PASSWORD; do
  value="$(printenv "$name")"
  case "$value" in
    *[!A-Za-z0-9._-]*|'') echo "$name must contain only letters, digits, dot, underscore or hyphen" >&2; exit 1 ;;
  esac
done

mysql --protocol=socket -uroot -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE" <<SQL
CREATE USER 'usr_gerente'@'%' IDENTIFIED BY '${USR_GERENTE_PASSWORD}';
CREATE USER 'usr_bibliotecario'@'%' IDENTIFIED BY '${USR_BIBLIOTECARIO_PASSWORD}';
CREATE USER 'usr_estagiario'@'%' IDENTIFIED BY '${USR_ESTAGIARIO_PASSWORD}';
CREATE USER 'usr_aluno'@'%' IDENTIFIED BY '${USR_ALUNO_PASSWORD}';

GRANT ALL PRIVILEGES ON ${MYSQL_DATABASE}.* TO 'usr_gerente'@'%';

GRANT SELECT ON ${MYSQL_DATABASE}.vw_acervo_publico TO 'usr_bibliotecario'@'%';
GRANT SELECT ON ${MYSQL_DATABASE}.vw_livros_atrasados TO 'usr_bibliotecario'@'%';
GRANT SELECT ON ${MYSQL_DATABASE}.vw_ranking_leitura TO 'usr_bibliotecario'@'%';
GRANT SELECT ON ${MYSQL_DATABASE}.vw_dashboard_financeiro TO 'usr_gerente'@'%';
GRANT SELECT (id_livro, titulo, autor, isbn, quantidade_estoque, status)
  ON ${MYSQL_DATABASE}.Livros TO 'usr_bibliotecario'@'%';
GRANT INSERT ON ${MYSQL_DATABASE}.Livros TO 'usr_bibliotecario'@'%';
GRANT UPDATE (quantidade_estoque, status) ON ${MYSQL_DATABASE}.Livros TO 'usr_bibliotecario'@'%';
GRANT SELECT ON ${MYSQL_DATABASE}.Usuarios TO 'usr_bibliotecario'@'%';
GRANT SELECT ON ${MYSQL_DATABASE}.Emprestimos TO 'usr_bibliotecario'@'%';
GRANT SELECT, INSERT, UPDATE ON ${MYSQL_DATABASE}.Emprestimos TO 'usr_bibliotecario'@'%';
GRANT DELETE ON ${MYSQL_DATABASE}.Log_Auditoria TO 'usr_bibliotecario'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_transacao_emprestimo TO 'usr_bibliotecario'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_renovar_emprestimo TO 'usr_bibliotecario'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_transacao_devolucao TO 'usr_bibliotecario'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_transacao_cadastro_completo TO 'usr_bibliotecario'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_historico_usuario TO 'usr_bibliotecario'@'%';
REVOKE DELETE ON ${MYSQL_DATABASE}.Log_Auditoria FROM 'usr_bibliotecario'@'%';

GRANT SELECT ON ${MYSQL_DATABASE}.vw_acervo_publico TO 'usr_estagiario'@'%';
GRANT DELETE ON ${MYSQL_DATABASE}.Log_Auditoria TO 'usr_estagiario'@'%';
GRANT DELETE ON ${MYSQL_DATABASE}.Livros TO 'usr_estagiario'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_transacao_emprestimo TO 'usr_estagiario'@'%';
REVOKE DELETE ON ${MYSQL_DATABASE}.Livros FROM 'usr_estagiario'@'%';
REVOKE DELETE ON ${MYSQL_DATABASE}.Log_Auditoria FROM 'usr_estagiario'@'%';

GRANT SELECT ON ${MYSQL_DATABASE}.vw_acervo_publico TO 'usr_aluno'@'%';
GRANT EXECUTE ON PROCEDURE ${MYSQL_DATABASE}.sp_historico_usuario TO 'usr_aluno'@'%';
SQL
