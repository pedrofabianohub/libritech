-- Carga alternativa de dados demonstrativos.
-- Execute depois de 01_schema.sql e antes de 02_objects.sql; nao combine com 03_seed.sql.
/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

LOCK TABLES `Usuarios` WRITE;
INSERT INTO `Usuarios`
(`id_usuario`, `nome`, `cpf`, `email`, `senha`, `tipo`, `usuario_banco`, `criado_em`)
VALUES
(1, 'Ana Exemplo', '11111111111', 'ana.aluna@example.edu', SHA2('demo-nao-utilizar', 256), 'ALUNO', 'usr_aluno', '2026-12-09 00:45:56'),
(2, 'Bruno Bibliotecario', '22222222222', 'bruno.biblioteca@example.edu', SHA2('demo-nao-utilizar', 256), 'BIBLIOTECARIO', NULL, '2026-12-09 00:45:56'),
(3, 'Carla Estagiaria', '33333333333', 'carla.estagio@example.edu', SHA2('demo-nao-utilizar', 256), 'ESTAGIARIO', NULL, '2026-12-09 00:45:56'),
(4, 'Daniel Gerente', '44444444444', 'daniel.gerente@example.edu', SHA2('demo-nao-utilizar', 256), 'GERENTE', NULL, '2026-12-09 00:45:56');
UNLOCK TABLES;

LOCK TABLES `Enderecos` WRITE;
INSERT INTO `Enderecos`
(`id_endereco`, `logradouro`, `bairro`, `cidade`, `uf`, `id_usuario_fk`)
VALUES
(1, 'Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 1),
(2, 'Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 2),
(3, 'Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 3),
(4, 'Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 4);
UNLOCK TABLES;

LOCK TABLES `Livros` WRITE;
INSERT INTO `Livros`
(`id_livro`, `titulo`, `autor`, `isbn`, `preco_custo`, `quantidade_estoque`, `status`, `nota_fiscal`)
VALUES
(1, 'Banco de Dados: Projeto e Implementacao', 'Carlos Silva', '9780000000001', 89.90, 3, 'DISPONIVEL', 'NF-DEMO-001'),
(2, 'Programacao Java Orientada a Objetos', 'Mariana Costa', '9780000000002', 75.50, 2, 'DISPONIVEL', 'NF-DEMO-002'),
(3, 'Fundamentos de Sistemas de Banco de Dados', 'R. Elmasri', '9780000000003', 120.00, 2, 'DISPONIVEL', 'NF-DEMO-003'),
(4, 'Estruturas de Dados', 'Paulo Santos', '9780000000004', 64.00, 1, 'DISPONIVEL', 'NF-DEMO-004');
UNLOCK TABLES;

LOCK TABLES `Emprestimos` WRITE;
INSERT INTO `Emprestimos`
(`id_emprestimo`, `id_usuario_fk`, `id_livro_fk`, `data_saida`, `data_prevista`, `data_devolucao`)
VALUES
(1, 2, 2, '2026-12-09 12:00:00', '2026-12-23', NULL),
(2, 1, 1, '2026-12-09 12:00:00', '2026-12-16', NULL);
UNLOCK TABLES;

/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;
/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;
