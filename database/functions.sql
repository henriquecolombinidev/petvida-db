-- ============================================================
-- PETVIDA — functions.sql
-- Tarefa 4: Functions usáveis dentro de SELECT
-- ============================================================

DROP FUNCTION IF EXISTS fn_idade_animal;
DROP FUNCTION IF EXISTS fn_total_gasto_tutor;
DROP FUNCTION IF EXISTS fn_qtd_consultas_animal;
DROP FUNCTION IF EXISTS fn_status_emoji;
DROP FUNCTION IF EXISTS fn_classificar_valor;

DELIMITER $$

-- ── 1. fn_idade_animal ───────────────────────────────────────
CREATE FUNCTION fn_idade_animal(p_nascimento DATE)
RETURNS VARCHAR(40)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_anos  INT;
    DECLARE v_meses INT;

    SET v_anos  = TIMESTAMPDIFF(YEAR,  p_nascimento, CURDATE());
    SET v_meses = TIMESTAMPDIFF(MONTH, p_nascimento, CURDATE()) - (v_anos * 12);

    RETURN CONCAT(v_anos, ' ano(s) e ', v_meses, ' mes(es)');
END$$

-- ── 2. fn_total_gasto_tutor ──────────────────────────────────
CREATE FUNCTION fn_total_gasto_tutor(p_tutor_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_total DECIMAL(10,2);

    SELECT COALESCE(SUM(c.valor), 0) INTO v_total
    FROM consultas c
    JOIN animais a ON c.animal_id = a.id
    WHERE a.tutor_id  = p_tutor_id
      AND c.status   != 'cancelada';

    RETURN v_total;
END$$

-- ── 3. fn_qtd_consultas_animal ───────────────────────────────
CREATE FUNCTION fn_qtd_consultas_animal(p_animal_id INT)
RETURNS INT
READS SQL DATA
DETERMINISTIC
BEGIN
    DECLARE v_qtd INT;

    SELECT COUNT(*) INTO v_qtd
    FROM consultas
    WHERE animal_id = p_animal_id
      AND status   != 'cancelada';

    RETURN v_qtd;
END$$

-- ── 4. fn_status_emoji ───────────────────────────────────────
CREATE FUNCTION fn_status_emoji(p_status VARCHAR(20))
RETURNS VARCHAR(30)
READS SQL DATA
DETERMINISTIC
BEGIN
    RETURN CASE p_status
        WHEN 'agendada'        THEN 'Agendada'
        WHEN 'concluida'       THEN 'Concluida'
        WHEN 'cancelada'       THEN 'Cancelada'
        WHEN 'em_atendimento'  THEN 'Em Atendimento'
        ELSE 'Desconhecido'
    END;
END$$

-- ── 5. fn_classificar_valor ──────────────────────────────────
CREATE FUNCTION fn_classificar_valor(p_valor DECIMAL(8,2))
RETURNS VARCHAR(30)
READS SQL DATA
DETERMINISTIC
BEGIN
    IF p_valor < 100 THEN
        RETURN 'Consulta Simples';
    ELSEIF p_valor <= 300 THEN
        RETURN 'Consulta Padrao';
    ELSE
        RETURN 'Procedimento Especial';
    END IF;
END$$

DELIMITER ;

-- ── Testes com SELECT ────────────────────────────────────────

-- Idade de todos os animais
SELECT nome, data_nascimento, fn_idade_animal(data_nascimento) AS idade
FROM animais
ORDER BY nome;

-- Total gasto por tutor
SELECT nome, fn_total_gasto_tutor(id) AS total_gasto
FROM tutores
ORDER BY total_gasto DESC;

-- Quantidade de consultas por animal
SELECT a.nome AS animal, fn_qtd_consultas_animal(a.id) AS total_consultas
FROM animais a
ORDER BY total_consultas DESC;

-- Status com label descritivo nas consultas
SELECT id, fn_status_emoji(status) AS situacao, valor, fn_classificar_valor(valor) AS categoria
FROM consultas
ORDER BY id;
