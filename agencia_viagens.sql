-- ============================================================
-- AGÊNCIA DE VIAGENS - IMPLEMENTAÇÃO SQL COMPLETA
-- MySQL 8.x
-- ============================================================

-- 1. CRIAÇÃO DO BANCO DE DADOS
CREATE DATABASE IF NOT EXISTS agencia_viagens
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE agencia_viagens;

-- 2. CRIAÇÃO DAS TABELAS (DDL)
CREATE TABLE FORNECEDOR (
  CNPJ VARCHAR(14) NOT NULL,
  NomeEmpresa VARCHAR(200) NOT NULL,
  Contato VARCHAR(100),
  Endereco VARCHAR(255),
  Email VARCHAR(150) NOT NULL,
  Telefone VARCHAR(20),
  CONSTRAINT PK_Fornecedor PRIMARY KEY (CNPJ)
) ENGINE=InnoDB;

CREATE TABLE SERVICO (
  CodigoServico INT AUTO_INCREMENT NOT NULL,
  Descricao TEXT,
  Categoria ENUM('AEREO','HOTEL','TRANSFER','SEGURO','OUTRO') NOT NULL,
  PrecoBase DECIMAL(10,2) NOT NULL,
  CNPJ_Fornecedor VARCHAR(14) NOT NULL,
  CONSTRAINT PK_Servico PRIMARY KEY (CodigoServico),
  CONSTRAINT FK_Servico_Fornecedor FOREIGN KEY (CNPJ_Fornecedor) 
    REFERENCES FORNECEDOR(CNPJ) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PACOTE (
  CodigoPacote INT AUTO_INCREMENT NOT NULL,
  Nome VARCHAR(150) NOT NULL,
  Descricao TEXT,
  PrecoTotal DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_Pacote PRIMARY KEY (CodigoPacote)
) ENGINE=InnoDB;

CREATE TABLE PACOTE_SERVICO (
  CodigoPacote INT NOT NULL,
  CodigoServico INT NOT NULL,
  Quantidade TINYINT UNSIGNED NOT NULL DEFAULT 1,
  PrecoUnitario DECIMAL(10,2) NOT NULL,
  CONSTRAINT PK_PacoteServico PRIMARY KEY (CodigoPacote, CodigoServico),
  CONSTRAINT FK_PacSvc_Pacote FOREIGN KEY (CodigoPacote) 
    REFERENCES PACOTE(CodigoPacote) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT FK_PacSvc_Servico FOREIGN KEY (CodigoServico) 
    REFERENCES SERVICO(CodigoServico) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE VENDEDOR (
  Matricula CHAR(8) NOT NULL,
  Nome VARCHAR(100) NOT NULL,
  PercentualComissao DECIMAL(5,2) NOT NULL DEFAULT 5.00,
  CONSTRAINT PK_Vendedor PRIMARY KEY (Matricula)
) ENGINE=InnoDB;

CREATE TABLE VENDA (
  NumVenda INT AUTO_INCREMENT NOT NULL,
  DataVenda DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  ValorTotal DECIMAL(10,2) NOT NULL,
  Status ENUM('PENDENTE','CONFIRMADA','CANCELADA') NOT NULL DEFAULT 'PENDENTE',
  Matricula CHAR(8) NOT NULL,
  CodigoPacote INT NOT NULL,
  CONSTRAINT PK_Venda PRIMARY KEY (NumVenda),
  CONSTRAINT FK_Venda_Vendedor FOREIGN KEY (Matricula) 
    REFERENCES VENDEDOR(Matricula) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT FK_Venda_Pacote FOREIGN KEY (CodigoPacote) 
    REFERENCES PACOTE(CodigoPacote) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE RECEBIMENTO_CLIENTE (
  IdRecebimento INT AUTO_INCREMENT NOT NULL,
  NumVenda INT NOT NULL,
  FormaPagamento ENUM('PIX','CREDITO','DEBITO','BOLETO','DINHEIRO') NOT NULL,
  Valor DECIMAL(10,2) NOT NULL,
  Status ENUM('PENDENTE','RECEBIDO','ESTORNADO') NOT NULL DEFAULT 'PENDENTE',
  DataPagamento DATE NOT NULL,
  NumParcelas TINYINT UNSIGNED NOT NULL DEFAULT 1,
  CONSTRAINT PK_Recebimento PRIMARY KEY (IdRecebimento),
  CONSTRAINT UQ_Receb_Venda UNIQUE (NumVenda),
  CONSTRAINT FK_Receb_Venda FOREIGN KEY (NumVenda) 
    REFERENCES VENDA(NumVenda) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE COMISSAO (
  IdComissao INT AUTO_INCREMENT NOT NULL,
  NumVenda INT NOT NULL,
  Matricula CHAR(8) NOT NULL,
  ValorLiquido DECIMAL(10,2) NOT NULL,
  DataCalculo DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  StatusPagamento ENUM('PENDENTE','PAGO','CANCELADO') NOT NULL DEFAULT 'PENDENTE',
  CONSTRAINT PK_Comissao PRIMARY KEY (IdComissao),
  CONSTRAINT UQ_Comissao_Venda UNIQUE (NumVenda),
  CONSTRAINT FK_Comissao_Venda FOREIGN KEY (NumVenda) 
    REFERENCES VENDA(NumVenda) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT FK_Comissao_Vendedor FOREIGN KEY (Matricula) 
    REFERENCES VENDEDOR(Matricula) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

CREATE TABLE PAGAMENTO_FORNECEDOR (
  IdPagamento INT AUTO_INCREMENT NOT NULL,
  NumVenda INT NOT NULL,
  CNPJ_Fornecedor VARCHAR(14) NOT NULL,
  ValorCusto DECIMAL(10,2) NOT NULL,
  DataLimiteRepasse DATE,
  StatusPagamento ENUM('PENDENTE','PAGO','CANCELADO') NOT NULL DEFAULT 'PENDENTE',
  CONSTRAINT PK_PagFornecedor PRIMARY KEY (IdPagamento),
  CONSTRAINT FK_PagForn_Venda FOREIGN KEY (NumVenda) 
    REFERENCES VENDA(NumVenda) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT FK_PagForn_Fornecedor FOREIGN KEY (CNPJ_Fornecedor) 
    REFERENCES FORNECEDOR(CNPJ) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB;

-- 3. INSERÇÃO DE DADOS (DML)
INSERT INTO FORNECEDOR (CNPJ, NomeEmpresa, Contato, Endereco, Email, Telefone) VALUES
('12345678000195','BrasilAir S.A.','João Operações','Av. Ibirapuera 1000-SP','ops@brasilair.com','08001110001'),
('98765432000111','Paradise Resort','Maria Reservas','Rua Orlando 55-FL','stay@paradise.com','08001110002'),
('11223344000133','SeguraViagem Ltda','Pedro Seguros','Rua Seguro 10-SP','seg@segurav.com','08001110003');

INSERT INTO SERVICO (Descricao, Categoria, PrecoBase, CNPJ_Fornecedor) VALUES
('Passagem aérea GRU-MCO ida e volta','AEREO',2100.00,'12345678000195'),
('Hospedagem 7 noites hotel 4 estrelas','HOTEL',2800.00,'98765432000111'),
('Transfer in/out aeroporto-hotel','TRANSFER',120.00,'12345678000195'),
('Seguro viagem cobertura USD 30.000','SEGURO',280.00,'11223344000133');

INSERT INTO PACOTE (Nome, Descricao, PrecoTotal) VALUES
('Orlando Completo 7N','Aéreo + Hotel 7N + Transfer + Seguro',6200.00),
('Orlando Econômico 7N','Aéreo + Hotel 7N (sem extras)',5600.00);

INSERT INTO PACOTE_SERVICO (CodigoPacote, CodigoServico, Quantidade, PrecoUnitario) VALUES
(1,1,1,2100.00),(1,2,1,2800.00),(1,3,1,120.00),(1,4,1,280.00),
(2,1,1,2100.00),(2,2,1,2800.00);

INSERT INTO VENDEDOR (Matricula, Nome, PercentualComissao) VALUES
('VND00001','Ana Paula Souza',8.00),
('VND00002','Carlos Mendes',6.50),
('VND00003','Fernanda Lima',5.00);

INSERT INTO VENDA (DataVenda, ValorTotal, Status, Matricula, CodigoPacote) VALUES
('2024-09-05 14:00:00',6200.00,'CONFIRMADA','VND00001',1),
('2024-09-10 10:30:00',5600.00,'CONFIRMADA','VND00002',2);

INSERT INTO RECEBIMENTO_CLIENTE (NumVenda, FormaPagamento, Valor, Status, DataPagamento, NumParcelas) VALUES
(1,'CREDITO',6200.00,'RECEBIDO','2024-09-05',10),
(2,'PIX',5600.00,'RECEBIDO','2024-09-10',1);

INSERT INTO COMISSAO (NumVenda, Matricula, ValorLiquido, StatusPagamento) VALUES
(1,'VND00001',496.00,'PAGO'),
(2,'VND00002',364.00,'PENDENTE');

INSERT INTO PAGAMENTO_FORNECEDOR (NumVenda, CNPJ_Fornecedor, ValorCusto, DataLimiteRepasse, StatusPagamento) VALUES
(1,'12345678000195',2100.00,'2024-09-07','PAGO'),
(1,'98765432000111',2800.00,'2024-09-07','PAGO'),
(1,'11223344000133',280.00,'2024-09-07','PAGO'),
(2,'12345678000195',2100.00,'2024-09-12','PAGO'),
(2,'98765432000111',2800.00,'2024-09-12','PENDENTE');

-- 4. CONSULTA DE RASTREABILIDADE FINANCEIRA (DQL)
SELECT
  v.NumVenda AS 'Nº Venda',
  DATE_FORMAT(v.DataVenda,'%d/%m/%Y') AS 'Data da Venda',
  vd.Nome AS 'Vendedor',
  p.Nome AS 'Pacote',
  v.ValorTotal AS 'Valor Total Cliente (R$)',
  COALESCE(rc.Valor, 0.00) AS 'Valor Recebido (R$)',
  rc.FormaPagamento AS 'Forma de Pagamento',
  COALESCE(custo.TotalCusto, 0.00) AS 'Custo Fornecedores (R$)',
  COALESCE(c.ValorLiquido, 0.00) AS 'Comissão Consultor (R$)',
  ROUND(v.ValorTotal - COALESCE(custo.TotalCusto,0) - COALESCE(c.ValorLiquido,0), 2) AS 'Margem Bruta (R$)',
  v.Status AS 'Status Venda',
  COALESCE(c.StatusPagamento,'—') AS 'Status Comissão'
FROM VENDA v
INNER JOIN VENDEDOR vd ON v.Matricula = vd.Matricula
INNER JOIN PACOTE p ON v.CodigoPacote = p.CodigoPacote
LEFT JOIN RECEBIMENTO_CLIENTE rc ON rc.NumVenda = v.NumVenda
LEFT JOIN (
  SELECT NumVenda, SUM(ValorCusto) AS TotalCusto
  FROM PAGAMENTO_FORNECEDOR
  GROUP BY NumVenda
) custo ON custo.NumVenda = v.NumVenda
LEFT JOIN COMISSAO c ON c.NumVenda = v.NumVenda
ORDER BY v.DataVenda DESC;
