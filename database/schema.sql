-- ============================================================
-- PETVIDA — schema.sql
-- Tarefa 1: Criação do banco e das 6 tabelas
-- ============================================================

-- Limpeza para reexecução segura
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS pagamentos;
DROP TABLE IF EXISTS consultas;
DROP TABLE IF EXISTS animais;
DROP TABLE IF EXISTS especies;
DROP TABLE IF EXISTS tutores;
DROP TABLE IF EXISTS veterinarios;
DROP TABLE IF EXISTS log_auditoria;
SET FOREIGN_KEY_CHECKS = 1;

-- ── 1. veterinarios ──────────────────────────────────────────
CREATE TABLE veterinarios (
    id            INT          NOT NULL AUTO_INCREMENT,
    nome          VARCHAR(100) NOT NULL,
    crmv          VARCHAR(20)  NOT NULL,
    especialidade VARCHAR(80)  NOT NULL,
    telefone      VARCHAR(20),
    PRIMARY KEY (id),
    UNIQUE KEY uq_crmv (crmv)
);

-- ── 2. tutores ───────────────────────────────────────────────
CREATE TABLE tutores (
    id       INT          NOT NULL AUTO_INCREMENT,
    nome     VARCHAR(100) NOT NULL,
    cpf      CHAR(11)     NOT NULL,
    email    VARCHAR(120),
    telefone VARCHAR(20),
    PRIMARY KEY (id),
    UNIQUE KEY uq_cpf (cpf)
);

-- ── 3. especies ──────────────────────────────────────────────
CREATE TABLE especies (
    id   INT         NOT NULL AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_especie_nome (nome)
);

-- ── 4. animais ───────────────────────────────────────────────
CREATE TABLE animais (
    id              INT         NOT NULL AUTO_INCREMENT,
    nome            VARCHAR(60) NOT NULL,
    especie_id      INT         NOT NULL,
    raca            VARCHAR(60),
    data_nascimento DATE,
    tutor_id        INT         NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_animal_especie FOREIGN KEY (especie_id) REFERENCES especies  (id),
    CONSTRAINT fk_animal_tutor   FOREIGN KEY (tutor_id)   REFERENCES tutores    (id)
);

-- ── 5. consultas ─────────────────────────────────────────────
CREATE TABLE consultas (
    id             INT          NOT NULL AUTO_INCREMENT,
    animal_id      INT          NOT NULL,
    veterinario_id INT          NOT NULL,
    data_hora      DATETIME     NOT NULL,
    diagnostico    TEXT,
    valor          DECIMAL(8,2) NOT NULL,
    status         ENUM('agendada','em_atendimento','concluida','cancelada') NOT NULL DEFAULT 'agendada',
    PRIMARY KEY (id),
    INDEX idx_data_hora (data_hora),
    CONSTRAINT fk_consulta_animal      FOREIGN KEY (animal_id)      REFERENCES animais      (id),
    CONSTRAINT fk_consulta_veterinario FOREIGN KEY (veterinario_id) REFERENCES veterinarios (id)
);

-- ── 6. pagamentos ────────────────────────────────────────────
CREATE TABLE pagamentos (
    id               INT          NOT NULL AUTO_INCREMENT,
    consulta_id      INT          NOT NULL,
    valor_pago       DECIMAL(8,2) NOT NULL,
    forma_pagamento  ENUM('pix','cartao','dinheiro','convenio') NOT NULL,
    data_pagamento   DATE,
    status           ENUM('pago','pendente','cancelado') NOT NULL DEFAULT 'pendente',
    PRIMARY KEY (id),
    UNIQUE KEY uq_pagamento_consulta (consulta_id),
    CONSTRAINT fk_pagamento_consulta FOREIGN KEY (consulta_id) REFERENCES consultas (id)
);
