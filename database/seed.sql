-- ============================================================
-- PETVIDA — seed.sql
-- Tarefa 1: Dados de exemplo
-- ============================================================

-- ── 5 Espécies ───────────────────────────────────────────────
INSERT INTO especies (nome) VALUES
('Cachorro'),
('Gato'),
('Passaro'),
('Peixe'),
('Reptil');

-- ── 3 Veterinários ───────────────────────────────────────────
INSERT INTO veterinarios (nome, crmv, especialidade, telefone) VALUES
('Dra. Ana Luiza Ferreira', 'SP-12345', 'Clinica Geral',  '(11) 91234-5678'),
('Dr. Bruno Castelo',       'MG-67890', 'Cardiologia',    '(31) 98765-4321'),
('Dra. Camila Rocha',       'RJ-11223', 'Dermatologia',   '(21) 97654-3210');

-- ── 8 Tutores ────────────────────────────────────────────────
INSERT INTO tutores (nome, cpf, email, telefone) VALUES
('Joao Paulo Santos',   '11122233344', 'joao@email.com',     '(71) 91111-2222'),
('Maria Clara Souza',   '22233344455', 'maria@email.com',    '(71) 93333-4444'),
('Carlos Eduardo Lima', '33344455566', 'carlos@email.com',   '(71) 95555-6666'),
('Fernanda Oliveira',   '44455566677', 'fernanda@email.com', '(71) 97777-8888'),
('Ricardo Alves',       '55566677788', 'ricardo@email.com',  '(71) 99999-0000'),
('Patricia Mendes',     '66677788899', 'patricia@email.com', '(71) 92222-3333'),
('Lucas Ferreira',      '77788899900', 'lucas@email.com',    '(71) 94444-5555'),
('Juliana Costa',       '88899900011', 'juliana@email.com',  '(71) 96666-7777');

-- ── 15 Animais ───────────────────────────────────────────────
-- especie_id: 1=Cachorro 2=Gato 3=Passaro 4=Peixe 5=Reptil
INSERT INTO animais (nome, especie_id, raca, data_nascimento, tutor_id) VALUES
('Rex',       1, 'Labrador',       '2019-03-15', 1),
('Bolinha',   1, 'Poodle',         '2021-07-20', 1),
('Mimi',      2, 'Siames',         '2020-01-10', 2),
('Fofinho',   2, 'Persa',          '2018-11-05', 2),
('Toto',      1, 'Beagle',         '2022-04-30', 3),
('Pipa',      3, 'Calopsita',      '2021-09-12', 4),
('Nemo',      4, 'Peixe-palhaco',  '2023-02-01', 5),
('Mel',       1, 'Golden',         '2020-06-15', 6),
('Thor',      1, 'Husky',          '2019-08-22', 6),
('Luna',      2, 'Maine Coon',     '2021-03-10', 7),
('Bob',       5, 'Iguana',         '2020-12-01', 7),
('Nina',      2, 'Ragdoll',        '2022-07-18', 8),
('Max',       1, 'Bulldog',        '2018-05-30', 3),
('Kiko',      3, 'Papagaio',       '2017-11-14', 4),
('Dory',      4, 'Beta',           '2023-05-20', 8);

-- ── 20 Consultas ─────────────────────────────────────────────
INSERT INTO consultas (animal_id, veterinario_id, data_hora, diagnostico, valor, status) VALUES
( 1, 1, '2025-01-10 09:00:00', 'Vacinacao anual em dia.',              150.00, 'concluida'),
( 1, 2, '2025-02-14 10:30:00', 'Sopro cardiaco grau 1.',               280.00, 'concluida'),
( 2, 1, '2025-01-15 11:00:00', 'Check-up geral, saudavel.',            120.00, 'concluida'),
( 3, 1, '2025-01-20 14:00:00', 'Infeccao urinaria leve.',              200.00, 'concluida'),
( 3, 3, '2025-03-05 09:30:00', 'Dermatite alergica.',                  250.00, 'concluida'),
( 4, 3, '2025-02-01 16:00:00', 'Queda de pelo excessiva.',             220.00, 'concluida'),
( 5, 1, '2025-01-25 08:00:00', 'Vacinacao polivalente.',               160.00, 'concluida'),
( 5, 2, '2025-04-10 14:30:00', 'Arritmia leve, monitorar.',            310.00, 'concluida'),
( 6, 1, '2025-03-18 10:00:00', 'Asa com leve inflamacao.',             130.00, 'concluida'),
( 7, 1, '2025-04-22 15:00:00', 'Saudavel, sem parasitas.',             100.00, 'concluida'),
( 8, 1, '2025-05-02 09:00:00', 'Consulta preventiva.',                 150.00, 'concluida'),
( 9, 2, '2025-05-10 11:00:00', 'Problema cardiaco investigado.',        300.00, 'concluida'),
(10, 3, '2025-05-15 14:00:00', 'Alergia cutanea tratada.',              180.00, 'concluida'),
(11, 1, '2025-05-20 16:00:00', 'Check-up reptil.',                      90.00, 'concluida'),
(12, 1, '2025-06-01 10:00:00', NULL,                                   140.00, 'agendada'),
(13, 2, '2025-06-01 11:00:00', NULL,                                   260.00, 'agendada'),
(14, 3, '2025-06-02 09:00:00', NULL,                                   120.00, 'agendada'),
( 2, 2, '2025-06-02 14:00:00', NULL,                                   280.00, 'agendada'),
( 4, 1, '2025-04-05 09:00:00', 'Consulta cancelada pelo tutor.',        150.00, 'cancelada'),
( 6, 3, '2025-04-15 15:00:00', NULL,                                   110.00, 'em_atendimento');

-- ── 20 Pagamentos ────────────────────────────────────────────
INSERT INTO pagamentos (consulta_id, valor_pago, forma_pagamento, data_pagamento, status) VALUES
( 1, 150.00, 'pix',      '2025-01-10', 'pago'),
( 2, 280.00, 'cartao',   '2025-02-14', 'pago'),
( 3, 120.00, 'dinheiro', '2025-01-15', 'pago'),
( 4, 200.00, 'pix',      '2025-01-20', 'pago'),
( 5, 250.00, 'convenio', '2025-03-05', 'pago'),
( 6, 220.00, 'cartao',   '2025-02-01', 'pago'),
( 7, 160.00, 'pix',      '2025-01-25', 'pago'),
( 8, 310.00, 'cartao',   '2025-04-10', 'pago'),
( 9, 130.00, 'dinheiro', '2025-03-18', 'pago'),
(10, 100.00, 'pix',      '2025-04-22', 'pago'),
(11, 150.00, 'convenio', '2025-05-02', 'pago'),
(12, 300.00, 'cartao',   '2025-05-10', 'pago'),
(13, 180.00, 'pix',      '2025-05-15', 'pago'),
(14,  90.00, 'dinheiro', '2025-05-20', 'pago'),
(15, 140.00, 'pix',       NULL,        'pendente'),
(16, 260.00, 'cartao',    NULL,        'pendente'),
(17, 120.00, 'convenio',  NULL,        'pendente'),
(18, 280.00, 'pix',       NULL,        'pendente'),
(19, 150.00, 'dinheiro',  NULL,        'cancelado'),
(20, 110.00, 'pix',       NULL,        'pendente');
