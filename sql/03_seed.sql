USE db_libritech;

INSERT INTO Usuarios (nome, cpf, email, senha, tipo, usuario_banco) VALUES
('Ana Exemplo', '11111111111', 'ana.aluna@example.edu', SHA2('demo-nao-utilizar', 256), 'ALUNO', 'usr_aluno'),
('Bruno Bibliotecario', '22222222222', 'bruno.biblioteca@example.edu', SHA2('demo-nao-utilizar', 256), 'BIBLIOTECARIO', NULL),
('Carla Estagiaria', '33333333333', 'carla.estagio@example.edu', SHA2('demo-nao-utilizar', 256), 'ESTAGIARIO', NULL),
('Daniel Gerente', '44444444444', 'daniel.gerente@example.edu', SHA2('demo-nao-utilizar', 256), 'GERENTE', NULL);

INSERT INTO Enderecos (logradouro, bairro, cidade, uf, id_usuario_fk) VALUES
('Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 1),
('Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 2),
('Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 3),
('Rua das Acacias, 100', 'Centro', 'Campina Grande', 'PB', 4);

INSERT INTO Livros (titulo, autor, isbn, preco_custo, quantidade_estoque, status, nota_fiscal) VALUES
('Banco de Dados: Projeto e Implementacao', 'Carlos Silva', '9780000000001', 89.90, 4, 'DISPONIVEL', 'NF-DEMO-001'),
('Programacao Java Orientada a Objetos', 'Mariana Costa', '9780000000002', 75.50, 3, 'DISPONIVEL', 'NF-DEMO-002'),
('Fundamentos de Sistemas de Banco de Dados', 'R. Elmasri', '9780000000003', 120.00, 2, 'DISPONIVEL', 'NF-DEMO-003'),
('Estruturas de Dados', 'Paulo Santos', '9780000000004', 64.00, 1, 'DISPONIVEL', 'NF-DEMO-004');
