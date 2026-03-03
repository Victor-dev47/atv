-- Evita erros de FK durante DROP
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS ConsultaTipoServico;
DROP TABLE IF EXISTS Consulta;
DROP TABLE IF EXISTS TipoServico;
DROP TABLE IF EXISTS Animal;
DROP TABLE IF EXISTS ContatoTelefonico;
DROP TABLE IF EXISTS Veterinario;
DROP TABLE IF EXISTS Cliente;

SET FOREIGN_KEY_CHECKS = 1;
 
 -- 1) Cliente
CREATE TABLE Cliente (
  idCliente INT PRIMARY KEY AUTO_INCREMENT,
  nomeCliente VARCHAR(50) NOT NULL,
  cpf CHAR(11) NOT NULL UNIQUE,
  celular CHAR(11) NOT NULL,
  email VARCHAR(50) NOT NULL,
  cidade VARCHAR(50) NOT NULL,
  estado CHAR(2) NOT NULL,
  cep CHAR(8),
  tipoLogradouro VARCHAR(15) NOT NULL,
  nomeLogradouro VARCHAR(60) NOT NULL,
  numero VARCHAR(6) NOT NULL,
  complemento VARCHAR(30)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 2) ContatoTelefonico
CREATE TABLE ContatoTelefonico (
  idContatoTelefonico INT PRIMARY KEY AUTO_INCREMENT,
  idCliente INT NOT NULL,
  ddi VARCHAR(5) NOT NULL,
  ddd VARCHAR(5) NOT NULL,
  numero CHAR(9) NOT NULL,
  CONSTRAINT fk_ContatoTelefonico_Cliente
    FOREIGN KEY (idCliente) REFERENCES Cliente(idCliente)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 3) Veterinario
CREATE TABLE Veterinario (
  idVeterinario INT PRIMARY KEY AUTO_INCREMENT,
  nomeVeterinario VARCHAR(50) NOT NULL,
  crmv VARCHAR(20) NOT NULL,
  celular CHAR(11) NOT NULL,
  especialidade VARCHAR(50)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 4) Animal
CREATE TABLE Animal (
  idAnimal INT PRIMARY KEY AUTO_INCREMENT,
  idCliente INT NOT NULL,
  nomeAnimal VARCHAR(50) NOT NULL,
  especie VARCHAR(50) NOT NULL,
  raca VARCHAR(50) NOT NULL,
  peso DECIMAL(5,2) NOT NULL,
  porte CHAR(1),
  sexo CHAR(1),
  anoNascimento INT NOT NULL,
  CONSTRAINT fk_animal_cliente FOREIGN KEY (idCliente)
    REFERENCES Cliente (idCliente)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 5) Consulta
CREATE TABLE Consulta (
  idConsulta INT PRIMARY KEY AUTO_INCREMENT,
  idAnimal INT NOT NULL,
  idVeterinario INT NOT NULL,
  dataHora DATETIME NOT NULL,
  pago TINYINT(1) NOT NULL, -- 0/1
  formaPagto ENUM('DINHEIRO','DEBITO','CREDITO','PIX','BOLETO') NOT NULL,
  qtdVezes TINYINT, -- se precisar validar 1..12, terá que ser por trigger/aplicação no MySQL 5.5
  valorTotal DECIMAL(10,2) NOT NULL,
  valorPago DECIMAL(10,2),
  CONSTRAINT fk_consultaAnimal FOREIGN KEY (idAnimal)
    REFERENCES Animal (idAnimal)
      ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_consultaVet FOREIGN KEY (idVeterinario)
    REFERENCES Veterinario (idVeterinario)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 6) TipoServico
CREATE TABLE TipoServico (
  idTipoServico INT PRIMARY KEY AUTO_INCREMENT,
  nomeServico VARCHAR(50) NOT NULL,
  valor DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

-- 7) ConsultaTipoServico (tabela de relação)
CREATE TABLE ConsultaTipoServico (
  idConsultaTipoServico INT PRIMARY KEY AUTO_INCREMENT,
  idConsulta INT NOT NULL,
  idTipoServico INT NOT NULL,
  valorServico DECIMAL(10,2),
  CONSTRAINT fk_cts_consulta FOREIGN KEY (idConsulta)
    REFERENCES Consulta (idConsulta)
      ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_cts_tiposervico FOREIGN KEY (idTipoServico)
    REFERENCES TipoServico (idTipoServico)
      ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8;
``


ALTER TABLE Cliente
  ADD COLUMN tipoMoradia ENUM('CASA','APARTAMENTO','OUTRO') NULL AFTER complemento;

/* 2) Tabelas auxiliares do cenário de aluguel de praia */

/* Funcionário */
CREATE TABLE IF NOT EXISTS Funcionario (
  idFuncionario INT PRIMARY KEY AUTO_INCREMENT,
  nomeFuncionario VARCHAR(50) NOT NULL,
  celular CHAR(11)
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/* Equipamento */
CREATE TABLE IF NOT EXISTS Equipamento (
  idEquipamento INT PRIMARY KEY AUTO_INCREMENT,
  nomeEquipamento VARCHAR(60) NOT NULL,
  quantidadeEstoque INT NOT NULL,
  valorUnitario DECIMAL(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/* Aluguel – cria com idEquipamento  */
CREATE TABLE IF NOT EXISTS Aluguel (
  idAluguel INT PRIMARY KEY AUTO_INCREMENT,
  idCliente INT NOT NULL,
  idFuncionario INT NOT NULL,
  idEquipamento INT,
  dataAluguel DATE NOT NULL,
  CONSTRAINT fk_aluguel_cliente FOREIGN KEY (idCliente)
    REFERENCES Cliente(idCliente) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_aluguel_func FOREIGN KEY (idFuncionario)
    REFERENCES Funcionario(idFuncionario) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8;

/* 2) Apagar da Tabela Aluguel o atributo idEquipamento */
ALTER TABLE Aluguel DROP COLUMN idEquipamento;

/* 2) Criar tabela associativa AluguelEquipamento */
CREATE TABLE IF NOT EXISTS AluguelEquipamento (
  idAluguelEquipamento INT PRIMARY KEY AUTO_INCREMENT,
  idAluguel INT NOT NULL,
  idEquipamento INT NOT NULL,
  valorUnitario DECIMAL(10,2) NOT NULL,
  valorItem DECIMAL(10,2) NOT NULL,
  quantidade INT NOT NULL,
  CONSTRAINT fk_ae_aluguel FOREIGN KEY (idAluguel)
    REFERENCES Aluguel (idAluguel) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_ae_equip FOREIGN KEY (idEquipamento)
    REFERENCES Equipamento (idEquipamento) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8;


INSERT INTO Cliente
  (nomeCliente, cpf, celular, email, cidade, estado, cep, tipoLogradouro, nomeLogradouro, numero, complemento, tipoMoradia)
VALUES
('Donald',             '00000000001', '13970000001', 'donald@uol.com.br',           'Santos',         'SP', '11000000', 'Rua', 'Atlântica',      '100', NULL, 'CASA'),
('Margarida',          '00000000002', '13970000002', 'margarida@uol.com.br',        'São Vicente',    'SP', '11300000', 'Rua', 'das Flores',     '200', NULL, NULL),
('Patinhas',           '00000000003', '48970000003', 'patinhas@uol.com.br',         'Florianópolis',  'SC', '88000000', 'Av.', 'Beira Mar',      '300', NULL, 'CASA'),
('Huguinho',           '00000000004', '13970000004', 'huguinho@gmail.com',          'Santos',         'SP', '11000001', 'Rua', 'do Sol',         '120', NULL, NULL),
('Luizinho',           '00000000005', '13970000005', 'luizinho@gmail.com',          'Praia Grande',   'SP', '11700000', 'Rua', 'das Ondas',      '130', NULL, NULL),
('Zezinho',            '00000000006', '13970000006', 'zezinho@gmail.com',           'São Vicente',    'SP', '11300001', 'Rua', 'das Gaivotas',   '140', NULL, 'CASA'),
('Pardal',             '00000000007', '13970000007', 'pardal@uol.com.br',           'Santos',         'SP', '11000002', 'Rua', 'do Farol',       '150', NULL, 'CASA'),
('Zé Carioca',         '00000000008', '21970000008', 'zecarioca@gmail.com',         'Rio de Janeiro', 'RJ', '20000000', 'Rua', 'do Samba',       '160', NULL, 'CASA'),
('Mickey',             '00000000009', '81970000009', 'mickey@hotmail.com',          'Recife',         'PE', '50000000', 'Av.', 'Boa Viagem',     '170', NULL, NULL),
('Minie',              '00000000010', '81970000010', 'minie@gmail.com',             'Recife',         'PE', '50000001', 'Rua', 'das Rosas',      '180', NULL, NULL),
('Pateta',             '00000000011', '11970000011', 'pateta@gmail.com',            'São Paulo',      'SP', '01000000', 'Rua', 'dos Brincos',    '190', NULL, NULL),
('Branca de Neve',     '00000000012', '49970000012', 'branca.neve@hotmail.com',     'São Joaquim',    'SC', '88600000', 'Rua', 'das Maçãs',      '210', NULL, NULL),
('Aladin',             '00000000013', '91970000013', 'aladin@gmail.com',            'Belém',          'PA', '66000000', 'Rua', 'da Lâmpada',     '220', NULL, NULL),
('Cinderela',          '00000000014', '62970000014', 'cinderela@hotmail.com',       'Goiania',        'GO', '74000000', 'Rua', 'da Abóbora',     '230', NULL, 'CASA'),
('Mulan',              '00000000015', '22970000015', 'mulan@gmail.com',             'Rio das Ostras', 'RJ', '28890000', 'Rua', 'da Honra',       '240', NULL, NULL),
('Moana',              '00000000016', '24970000016', 'moana@gmail.com',             'Parati',         'RJ', '23970000', 'Rua', 'do Mar',         '250', NULL, NULL),
('Asnésio',            '00000000017', '31970000017', 'asnesio@uol.com.br',          'Belo Horizonte', 'MG', '30000000', 'Av.', 'Afonso Pena',    '260', NULL, NULL),
('Maga Patalógica',    '00000000018', '13970000018', 'maga.patalogica@gmail.com',   'Cubatão',        'SP', '11500000', 'Rua', 'da Magia',       '270', NULL, NULL),
('Capitão Boeing',     '00000000019', '92970000019', 'capitao.boeing@uol.com.br',   'Manaus',         'AM', '69000000', 'Av.', 'da Amazônia',    '280', NULL, 'CASA'),
('Pão Duro Mac Money', '00000000020', '11970000020', 'paoduro@ig.com.br',           'Osasco',         'SP', '06000000', 'Rua', 'da Economia',    '290', NULL, NULL);

/* 
   INSERÇÕES – FUNCIONÁRIOS (3)
    */
INSERT INTO Funcionario (nomeFuncionario, celular) VALUES
('Cebolinha',  '11988880001'),
('Cascão',     '11988880002'),
('Chico Bento','11988880003');

/* 
   INSERÇÕES – EQUIPAMENTOS (5)
    */
INSERT INTO Equipamento (nomeEquipamento, quantidadeEstoque, valorUnitario) VALUES
('Cadeiras 02 posições',  50, 2.00),
('Cadeiras 04 posições', 100, 3.50),
('Guarda Sol P',           40, 2.00),
('Guarda Sol G',           60, 3.00),
('Mesinha',                30, 1.50);

/* 
   INSERÇÕES – ALUGUÉIS E ITENS
   Regras:
   - Atualiza o estoque após cada item.
   - valorItem = valorUnitario * quantidade (captura o preço do dia).
    */

/* 6) 1 cadeira 2 posições para o Pateta feita pelo Cebolinha, em 08/12/24 */
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Pateta' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Cebolinha' LIMIT 1),
  '2024-12-08'
);
SET @aluguel1 := LAST_INSERT_ID();

INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel1, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e
WHERE e.nomeEquipamento='Cadeiras 02 posições';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Cadeiras 02 posições';

/* 7) 2 cadeiras 4 posições e 1 guarda sol G para o Mickey feita pelo Chico Bento, em 10/12/24 */
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Mickey' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-10'
);
SET @aluguel2 := LAST_INSERT_ID();

/* Item 1: 2 cadeiras 4 posições */
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel2, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e WHERE e.nomeEquipamento='Cadeiras 04 posições';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 2 WHERE nomeEquipamento='Cadeiras 04 posições';

/* Item 2: 1 guarda sol G */
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel2, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol G';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol G';

/* 8) 1 guarda sol P para 3 pessoas quaisquer feita pelo Cebolinha, em 27/12/24.
      Vou registrar 3 aluguéis individuais (um para cada cliente), todos pelo Cebolinha. */
-- Pessoa 1: Donald
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Donald' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Cebolinha' LIMIT 1),
  '2024-12-27'
);
SET @aluguel3a := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel3a, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol P';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol P';

-- Pessoa 2: Margarida
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Margarida' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Cebolinha' LIMIT 1),
  '2024-12-27'
);
SET @aluguel3b := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel3b, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol P';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol P';

-- Pessoa 3: Luizinho
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Luizinho' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Cebolinha' LIMIT 1),
  '2024-12-27'
);
SET @aluguel3c := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel3c, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol P';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol P';

/* 9) 2 cadeiras 4 posições e 1 guarda sol G para 6 pessoas aleatórias, feitas pelo Chico Bento, em 28/12/24.
      Registrando 6 aluguéis (clientes diferentes). */
-- Lista: Zezinho, Pardal, Branca de Neve, Aladin, Mulan, Moana
-- Função auxiliar: insere dois itens (2x cadeiras 4 pos + 1x guarda sol G) para o @aluguelX
-- (vamos repetir o bloco para cada cliente)

-- 9.1 Zezinho
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Zezinho' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-28'
);
SET @aluguel4a := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4a, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e WHERE e.nomeEquipamento='Cadeiras 04 posições';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 2 WHERE nomeEquipamento='Cadeiras 04 posições';
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4a, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol G';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol G';

-- 9.2 Pardal
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Pardal' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-28'
);
SET @aluguel4b := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4b, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e WHERE e.nomeEquipamento='Cadeiras 04 posições';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 2 WHERE nomeEquipamento='Cadeiras 04 posições';
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4b, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol G';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol G';

-- 9.3 Branca de Neve
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Branca de Neve' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-28'
);
SET @aluguel4c := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4c, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e WHERE e.nomeEquipamento='Cadeiras 04 posições';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 2 WHERE nomeEquipamento='Cadeiras 04 posições';
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4c, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e WHERE e.nomeEquipamento='Guarda Sol G';
UPDATE Equipamento SET quantidadeEstoque = quantidadeEstoque - 1 WHERE nomeEquipamento='Guarda Sol G';

-- 9.4 Aladin
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Aladin' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-28'
);
SET @aluguel4d := LAST_INSERT_ID();
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4d, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e WHERE e.nomeEquipamento='Cadeiras 04 posições';

UPDATE Equipamento
SET quantidadeEstoque = quantidadeEstoque - 2
WHERE nomeEquipamento = 'Cadeiras 04 posições';

-- Item 2 do Aladin: 1 Guarda Sol G
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4d, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e
WHERE e.nomeEquipamento = 'Guarda Sol G';

-- Atualiza estoque: -1 guarda sol G (Aladin)
UPDATE Equipamento
SET quantidadeEstoque = quantidadeEstoque - 1
WHERE nomeEquipamento = 'Guarda Sol G';


/* ==========================
   9.5 Mulan
   ========================== */
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Mulan' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-28'
);
SET @aluguel4e := LAST_INSERT_ID();

-- Item 1: 2 cadeiras 04 posições
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4e, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e
WHERE e.nomeEquipamento='Cadeiras 04 posições';

-- Atualiza estoque: -2 cadeiras 04 posições (Mulan)
UPDATE Equipamento
SET quantidadeEstoque = quantidadeEstoque - 2
WHERE nomeEquipamento = 'Cadeiras 04 posições';

-- Item 2: 1 guarda sol G
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4e, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e
WHERE e.nomeEquipamento='Guarda Sol G';

-- Atualiza estoque: -1 guarda sol G (Mulan)
UPDATE Equipamento
SET quantidadeEstoque = quantidadeEstoque - 1
WHERE nomeEquipamento = 'Guarda Sol G';


/* ==========================
   9.6 Moana
   ========================== */
INSERT INTO Aluguel (idCliente, idFuncionario, dataAluguel)
VALUES (
  (SELECT idCliente FROM Cliente WHERE nomeCliente='Moana' LIMIT 1),
  (SELECT idFuncionario FROM Funcionario WHERE nomeFuncionario='Chico Bento' LIMIT 1),
  '2024-12-28'
);
SET @aluguel4f := LAST_INSERT_ID();

-- Item 1: 2 cadeiras 04 posições
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4f, e.idEquipamento, e.valorUnitario, e.valorUnitario*2, 2
FROM Equipamento e
WHERE e.nomeEquipamento='Cadeiras 04 posições';

-- Atualiza estoque: -2 cadeiras 04 posições (Moana)
UPDATE Equipamento
SET quantidadeEstoque = quantidadeEstoque - 2
WHERE nomeEquipamento = 'Cadeiras 04 posições';

-- Item 2: 1 guarda sol G
INSERT INTO AluguelEquipamento (idAluguel, idEquipamento, valorUnitario, valorItem, quantidade)
SELECT @aluguel4f, e.idEquipamento, e.valorUnitario, e.valorUnitario*1, 1
FROM Equipamento e
WHERE e.nomeEquipamento='Guarda Sol G';

-- Atualiza estoque: -1 guarda sol G (Moana)
UPDATE Equipamento
SET quantidadeEstoque = quantidadeEstoque - 1
WHERE nomeEquipamento = 'Guarda Sol G';
``
-- 10) Clientes e contatos (email + celular) em ordem alfabética
SELECT nomeCliente, email 

FROM Cliente 

ORDER BY nomeCliente ASC;
 -- 11) Funcionários e contatos
SELECT nomeFuncionario, celular 

FROM Funcionario 

ORDER BY nomeFuncionario ASC;
 -- 12) Aluguéis (mais antigo → mais novo)
SELECT * FROM Aluguel 

ORDER BY dataHoraRetirada ASC;
 -- 13) Clientes da Baixada Santista
SELECT nomeCliente, cidade, estado 

FROM Cliente 

WHERE cidade IN ('Santos', 'São Vicente', 'Praia Grande', 'Cubatão') 

ORDER BY nomeCliente ASC;
 -- 14) Produtos e estoque (maior → menor)
SELECT nomeEquipamento, qtd 

FROM Equipamento 

ORDER BY qtd DESC;
 -- 15) Clientes que moram em casa
SELECT nomeCliente, cidade, estado 

FROM Cliente 

WHERE complemento IS NULL 

ORDER BY nomeCliente ASC;
 -- 16) Clientes fora do estado de SP
SELECT nomeCliente, estado 

FROM Cliente 

WHERE estado != 'SP';
 -- 17) Clientes que começam com A
SELECT nomeCliente 

FROM Cliente 

WHERE nomeCliente LIKE 'A%';
 
-- 18) Clientes que começam com M e vivem em PE
SELECT * FROM Cliente 

WHERE nomeCliente LIKE 'M%' AND estado = 'PE';
 -- 19) Apenas as cadeiras (maior → menor)
SELECT nomeEquipamento, qtd 

FROM Equipamento 

WHERE nomeEquipamento LIKE '%Cadeira%' 

ORDER BY qtd DESC;
 -- 20) Aluguéis entre 25/12 e 31/12/2024 (cronológico)
SELECT * FROM Aluguel 

WHERE dataHoraRetirada BETWEEN '2024-12-25 00:00:00' AND '2024-12-31 23:59:59' 

ORDER BY dataHoraRetirada ASC;
