-- ============================================================
-- PETVIDA — triggers.sql
-- Tarefa 5: Tabela de log e Triggers automáticos
-- ============================================================

-- ── Tabela de auditoria ──────────────────────────────────────
DROP TABLE IF EXISTS log_auditoria;
CREATE TABLE log_auditoria (
    id              INT          NOT NULL AUTO_INCREMENT,
    tabela_afetada  VARCHAR(50)  NOT NULL,
    acao            VARCHAR(20)  NOT NULL,
    registro_id     INT          NOT NULL,
    detalhes        TEXT,
    data_hora       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
);

DROP TRIGGER IF EXISTS trg_after_insert_consulta;
DROP TRIGGER IF EXISTS trg_after_update_consulta_status;
DROP TRIGGER IF EXISTS trg_before_delete_consulta;
DROP TRIGGER IF EXISTS trg_after_insert_animal;
DROP TRIGGER IF EXISTS trg_before_update_pagamento;

DELIMITER $$

-- ── a. AFTER INSERT em consultas → loga no auditoria ─────────
CREATE TRIGGER trg_after_insert_consulta
AFTER INSERT ON consultas
FOR EACH ROW
BEGIN
    INSERT INTO log_auditoria (tabela_afetada, acao, registro_id, detalhes)
    VALUES (
        'consultas',
        'INSERT',
        NEW.id,
        CONCAT('Animal ID: ', NEW.animal_id,
               ' | Vet ID: ', NEW.veterinario_id,
               ' | Status: ', NEW.status,
               ' | Valor: R$ ', NEW.valor)
    );
END$$

-- ── b. AFTER UPDATE em consultas → loga mudança de status ────
CREATE TRIGGER trg_after_update_consulta_status
AFTER UPDATE ON consultas
FOR EACH ROW
BEGIN
    IF OLD.status != NEW.status THEN
        INSERT INTO log_auditoria (tabela_afetada, acao, registro_id, detalhes)
        VALUES (
            'consultas',
            'UPDATE',
            NEW.id,
            CONCAT('Status alterado de "', OLD.status, '" para "', NEW.status, '"')
        );
    END IF;
END$$

-- ── c. BEFORE DELETE em consultas → bloqueia se pago ─────────
CREATE TRIGGER trg_before_delete_consulta
BEFORE DELETE ON consultas
FOR EACH ROW
BEGIN
    DECLARE v_pago INT DEFAULT 0;

    SELECT COUNT(*) INTO v_pago
    FROM pagamentos
    WHERE consulta_id = OLD.id AND status = 'pago';

    IF v_pago > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'ERRO: Nao e possivel excluir uma consulta com pagamento confirmado.';
    END IF;
END$$

-- ── d. AFTER INSERT em animais → loga no auditoria ───────────
CREATE TRIGGER trg_after_insert_animal
AFTER INSERT ON animais
FOR EACH ROW
BEGIN
    INSERT INTO log_auditoria (tabela_afetada, acao, registro_id, detalhes)
    VALUES (
        'animais',
        'INSERT',
        NEW.id,
        CONCAT('Nome: ', NEW.nome,
               ' | Especie ID: ', NEW.especie_id,
               ' | Tutor ID: ', NEW.tutor_id)
    );
END$$

-- ── e. BEFORE UPDATE em pagamentos → preenche data se pago ───
CREATE TRIGGER trg_before_update_pagamento
BEFORE UPDATE ON pagamentos
FOR EACH ROW
BEGIN
    IF OLD.status != 'pago' AND NEW.status = 'pago' THEN
        SET NEW.data_pagamento = CURDATE();
    END IF;
END$$

DELIMITER ;

-- ── Testes dos triggers ──────────────────────────────────────

-- Inserir consulta → trigger a deve logar
INSERT INTO consultas (animal_id, veterinario_id, data_hora, valor, status)
VALUES (1, 1, '2025-08-01 10:00:00', 200.00, 'agendada');

-- Inserir animal → trigger d deve logar
INSERT INTO animais (nome, especie_id, raca, data_nascimento, tutor_id)
VALUES ('Pipoca', 1, 'Vira-lata', '2022-03-10', 2);

-- Atualizar status → trigger b deve logar
UPDATE consultas SET status = 'em_atendimento' WHERE id = 15;
UPDATE consultas SET status = 'concluida'      WHERE id = 15;

-- Marcar pagamento como pago → trigger e preenche data
UPDATE pagamentos SET status = 'pago', forma_pagamento = 'pix' WHERE consulta_id = 17;

-- Tentar deletar consulta com pagamento pago → trigger c bloqueia
DELETE FROM consultas WHERE id = 1;

-- Ver log completo
SELECT * FROM log_auditoria ORDER BY data_hora DESC;
