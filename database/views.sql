-- ============================================================
-- PETVIDA — views.sql
-- Tarefa 2: Views para encapsular JOINs complexos
-- ============================================================

DROP VIEW IF EXISTS vw_inadimplentes;
DROP VIEW IF EXISTS vw_animais_detalhados;
DROP VIEW IF EXISTS vw_faturamento_mensal;
DROP VIEW IF EXISTS vw_agenda_hoje;
DROP VIEW IF EXISTS vw_consultas_completas;

-- ── 1. vw_consultas_completas ────────────────────────────────
-- JOIN de todas as 6 tabelas
CREATE VIEW vw_consultas_completas AS
SELECT
    c.id                AS consulta_id,
    c.data_hora,
    c.status            AS consulta_status,
    c.diagnostico,
    c.valor,
    a.nome              AS animal,
    e.nome              AS especie,
    t.nome              AS tutor,
    t.telefone          AS tutor_telefone,
    v.nome              AS veterinario,
    v.especialidade,
    p.forma_pagamento,
    p.status            AS pagamento_status,
    p.valor_pago,
    p.data_pagamento
FROM consultas c
JOIN animais      a ON c.animal_id      = a.id
JOIN especies     e ON a.especie_id     = e.id
JOIN tutores      t ON a.tutor_id       = t.id
JOIN veterinarios v ON c.veterinario_id = v.id
LEFT JOIN pagamentos p ON p.consulta_id = c.id;

-- ── 2. vw_agenda_hoje ────────────────────────────────────────
-- Consultas de hoje ordenadas por hora
CREATE VIEW vw_agenda_hoje AS
SELECT
    consulta_id,
    data_hora,
    consulta_status,
    animal,
    especie,
    tutor,
    tutor_telefone,
    veterinario,
    valor
FROM vw_consultas_completas
WHERE DATE(data_hora) = CURDATE()
ORDER BY data_hora;

-- ── 3. vw_faturamento_mensal ─────────────────────────────────
-- Faturamento agrupado por ano, mês e veterinário
CREATE VIEW vw_faturamento_mensal AS
SELECT
    YEAR(c.data_hora)       AS ano,
    MONTH(c.data_hora)      AS mes,
    v.nome                  AS veterinario,
    COUNT(c.id)             AS total_consultas,
    SUM(c.valor)            AS valor_bruto,
    SUM(CASE WHEN p.status = 'pago'     THEN p.valor_pago ELSE 0 END) AS valor_recebido,
    SUM(CASE WHEN p.status = 'pendente' THEN p.valor_pago ELSE 0 END) AS valor_pendente
FROM consultas c
JOIN veterinarios v ON c.veterinario_id = v.id
LEFT JOIN pagamentos p ON p.consulta_id = c.id
WHERE c.status != 'cancelada'
GROUP BY YEAR(c.data_hora), MONTH(c.data_hora), v.id, v.nome
ORDER BY ano DESC, mes DESC, valor_recebido DESC;

-- ── 4. vw_animais_detalhados ─────────────────────────────────
-- Animais com tutor, espécie e contagem de consultas
CREATE VIEW vw_animais_detalhados AS
SELECT
    a.id                            AS animal_id,
    a.nome                          AS animal,
    e.nome                          AS especie,
    a.raca,
    a.data_nascimento,
    t.nome                          AS tutor,
    t.telefone                      AS tutor_telefone,
    COUNT(c.id)                     AS total_consultas,
    MAX(c.data_hora)                AS ultima_consulta
FROM animais a
JOIN especies     e ON a.especie_id = e.id
JOIN tutores      t ON a.tutor_id   = t.id
LEFT JOIN consultas c ON c.animal_id = a.id AND c.status != 'cancelada'
GROUP BY a.id, a.nome, e.nome, a.raca, a.data_nascimento, t.nome, t.telefone;

-- ── 5. vw_inadimplentes ──────────────────────────────────────
-- Consultas concluídas com pagamento pendente ou sem pagamento
CREATE VIEW vw_inadimplentes AS
SELECT
    c.id            AS consulta_id,
    c.data_hora,
    c.valor,
    a.nome          AS animal,
    t.nome          AS tutor,
    t.telefone      AS tutor_telefone,
    v.nome          AS veterinario,
    COALESCE(p.status, 'sem_pagamento') AS situacao_pagamento
FROM consultas c
JOIN animais      a ON c.animal_id      = a.id
JOIN tutores      t ON a.tutor_id       = t.id
JOIN veterinarios v ON c.veterinario_id = v.id
LEFT JOIN pagamentos p ON p.consulta_id = c.id
WHERE c.status = 'concluida'
  AND (p.status = 'pendente' OR p.id IS NULL)
ORDER BY c.data_hora;

-- ── Testes das views ─────────────────────────────────────────
SELECT * FROM vw_consultas_completas;
SELECT * FROM vw_agenda_hoje;
SELECT * FROM vw_faturamento_mensal;
SELECT * FROM vw_animais_detalhados;
SELECT * FROM vw_inadimplentes;
