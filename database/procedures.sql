-- ============================================================
-- PETVIDA — procedures.sql
-- Tarefa 3: Stored Procedures com validações e transações
-- ============================================================

DROP PROCEDURE IF EXISTS sp_agendar_consulta;
DROP PROCEDURE IF EXISTS sp_concluir_consulta;
DROP PROCEDURE IF EXISTS sp_registrar_pagamento;
DROP PROCEDURE IF EXISTS sp_cancelar_consulta;
DROP PROCEDURE IF EXISTS sp_cadastrar_animal;

DELIMITER $$

-- ── 1. sp_agendar_consulta ───────────────────────────────────
CREATE PROCEDURE sp_agendar_consulta(
    IN p_animal_id      INT,
    IN p_vet_id         INT,
    IN p_data_hora      DATETIME,
    IN p_valor          DECIMAL(8,2)
)
BEGIN
    DECLARE v_animal_existe INT DEFAULT 0;
    DECLARE v_vet_existe    INT DEFAULT 0;
    DECLARE v_horario_livre INT DEFAULT 0;
    DECLARE v_nova_id       INT;

    -- Valida animal
    SELECT COUNT(*) INTO v_animal_existe FROM animais WHERE id = p_animal_id;
    IF v_animal_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Animal nao encontrado.';
    END IF;

    -- Valida veterinario
    SELECT COUNT(*) INTO v_vet_existe FROM veterinarios WHERE id = p_vet_id;
    IF v_vet_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Veterinario nao encontrado.';
    END IF;

    -- Valida horario livre (margem de 30 min)
    SELECT COUNT(*) INTO v_horario_livre
    FROM consultas
    WHERE veterinario_id = p_vet_id
      AND status NOT IN ('cancelada')
      AND ABS(TIMESTAMPDIFF(MINUTE, data_hora, p_data_hora)) < 30;

    IF v_horario_livre > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Horario indisponivel para este veterinario.';
    END IF;

    -- Transação: insere consulta + pagamento pendente
    START TRANSACTION;

        INSERT INTO consultas (animal_id, veterinario_id, data_hora, valor, status)
        VALUES (p_animal_id, p_vet_id, p_data_hora, p_valor, 'agendada');

        SET v_nova_id = LAST_INSERT_ID();

        INSERT INTO pagamentos (consulta_id, valor_pago, forma_pagamento, status)
        VALUES (v_nova_id, p_valor, 'pix', 'pendente');

    COMMIT;

    SELECT CONCAT('Consulta agendada com sucesso! ID: ', v_nova_id) AS resultado;
END$$

-- ── 2. sp_concluir_consulta ──────────────────────────────────
CREATE PROCEDURE sp_concluir_consulta(
    IN p_consulta_id INT,
    IN p_diagnostico TEXT
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;

    SELECT COUNT(*) INTO v_existe FROM consultas WHERE id = p_consulta_id;
    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Consulta nao encontrada.';
    END IF;

    UPDATE consultas
    SET status      = 'concluida',
        diagnostico = p_diagnostico
    WHERE id = p_consulta_id;

    SELECT CONCAT('Consulta ', p_consulta_id, ' concluida com sucesso.') AS resultado;
END$$

-- ── 3. sp_registrar_pagamento ────────────────────────────────
CREATE PROCEDURE sp_registrar_pagamento(
    IN p_consulta_id    INT,
    IN p_forma          ENUM('pix','cartao','dinheiro','convenio')
)
BEGIN
    DECLARE v_existe     INT DEFAULT 0;
    DECLARE v_ja_pago    INT DEFAULT 0;

    SELECT COUNT(*) INTO v_existe FROM pagamentos WHERE consulta_id = p_consulta_id;
    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Pagamento nao encontrado para esta consulta.';
    END IF;

    SELECT COUNT(*) INTO v_ja_pago
    FROM pagamentos WHERE consulta_id = p_consulta_id AND status = 'pago';
    IF v_ja_pago > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Esta consulta ja esta paga.';
    END IF;

    UPDATE pagamentos
    SET status          = 'pago',
        forma_pagamento = p_forma,
        data_pagamento  = CURDATE()
    WHERE consulta_id = p_consulta_id;

    SELECT CONCAT('Pagamento da consulta ', p_consulta_id, ' registrado com sucesso.') AS resultado;
END$$

-- ── 4. sp_cancelar_consulta ──────────────────────────────────
CREATE PROCEDURE sp_cancelar_consulta(
    IN p_consulta_id INT
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;

    SELECT COUNT(*) INTO v_existe FROM consultas WHERE id = p_consulta_id;
    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Consulta nao encontrada.';
    END IF;

    START TRANSACTION;

        UPDATE consultas
        SET status = 'cancelada'
        WHERE id = p_consulta_id;

        UPDATE pagamentos
        SET status = 'cancelado'
        WHERE consulta_id = p_consulta_id;

    COMMIT;

    SELECT CONCAT('Consulta ', p_consulta_id, ' cancelada com sucesso.') AS resultado;
END$$

-- ── 5. sp_cadastrar_animal ───────────────────────────────────
CREATE PROCEDURE sp_cadastrar_animal(
    IN  p_nome            VARCHAR(60),
    IN  p_especie_id      INT,
    IN  p_raca            VARCHAR(60),
    IN  p_nascimento      DATE,
    IN  p_tutor_id        INT
)
BEGIN
    DECLARE v_tutor_existe   INT DEFAULT 0;
    DECLARE v_especie_existe INT DEFAULT 0;
    DECLARE v_novo_id        INT;

    SELECT COUNT(*) INTO v_tutor_existe   FROM tutores  WHERE id = p_tutor_id;
    SELECT COUNT(*) INTO v_especie_existe FROM especies WHERE id = p_especie_id;

    IF v_tutor_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Tutor nao encontrado.';
    END IF;

    IF v_especie_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Especie nao encontrada.';
    END IF;

    INSERT INTO animais (nome, especie_id, raca, data_nascimento, tutor_id)
    VALUES (p_nome, p_especie_id, p_raca, p_nascimento, p_tutor_id);

    SET v_novo_id = LAST_INSERT_ID();
    SELECT CONCAT('Animal cadastrado! ID: ', v_novo_id) AS resultado;
END$$

DELIMITER ;

-- ── Testes ───────────────────────────────────────────────────

-- Sucesso: agendar nova consulta
CALL sp_agendar_consulta(1, 1, '2025-07-10 09:00:00', 180.00);

-- Erro: animal inexistente
CALL sp_agendar_consulta(999, 1, '2025-07-11 09:00:00', 150.00);

-- Concluir consulta agendada (id=15)
CALL sp_concluir_consulta(15, 'Exame concluido, animal saudavel.');

-- Registrar pagamento (consulta id=16)
CALL sp_registrar_pagamento(16, 'cartao');

-- Erro: tentar pagar consulta ja paga (id=1)
CALL sp_registrar_pagamento(1, 'pix');

-- Cancelar consulta (id=18)
CALL sp_cancelar_consulta(18);

-- Cadastrar novo animal
CALL sp_cadastrar_animal('Simba', 2, 'Leao Africano', '2022-01-15', 3);

-- Erro: tutor inexistente
CALL sp_cadastrar_animal('Bolota', 1, 'Vira-lata', '2021-06-10', 999);
