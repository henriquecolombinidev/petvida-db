-- ============================================================
-- PETVIDA — reports.sql
-- Tarefa 7: Consultas SQL avançadas para relatórios gerenciais
-- ============================================================

-- ── 1. Ranking de tutores que mais gastam ────────────────────
SELECT
    ROW_NUMBER() OVER (ORDER BY SUM(c.valor) DESC) AS posicao,
    t.nome                                          AS tutor,
    COUNT(c.id)                                     AS qtd_consultas,
    SUM(c.valor)                                    AS total_gasto
FROM tutores t
JOIN animais   a ON a.tutor_id       = t.id
JOIN consultas c ON c.animal_id      = a.id
WHERE c.status != 'cancelada'
GROUP BY t.id, t.nome
ORDER BY total_gasto DESC;

-- ── 2. Faturamento mensal ────────────────────────────────────
SELECT
    YEAR(c.data_hora)  AS ano,
    MONTH(c.data_hora) AS mes,
    COUNT(c.id)        AS total_consultas,
    SUM(c.valor)       AS valor_bruto,
    SUM(CASE WHEN p.status = 'pago'     THEN p.valor_pago ELSE 0 END) AS valor_recebido,
    SUM(CASE WHEN p.status = 'pendente' THEN p.valor_pago ELSE 0 END) AS valor_pendente
FROM consultas c
LEFT JOIN pagamentos p ON p.consulta_id = c.id
WHERE c.status != 'cancelada'
GROUP BY YEAR(c.data_hora), MONTH(c.data_hora)
ORDER BY ano DESC, mes DESC;

-- ── 3. Animais sem consulta há 6+ meses (ou nunca consultados) ──
SELECT
    a.nome           AS animal,
    e.nome           AS especie,
    t.nome           AS tutor,
    t.telefone,
    MAX(c.data_hora) AS ultima_consulta,
    CASE
        WHEN MAX(c.data_hora) IS NULL THEN 'Nunca consultado'
        ELSE CONCAT(DATEDIFF(CURDATE(), MAX(c.data_hora)), ' dias sem consulta')
    END AS situacao
FROM animais a
JOIN especies e ON a.especie_id = e.id
JOIN tutores  t ON a.tutor_id   = t.id
LEFT JOIN consultas c ON c.animal_id = a.id AND c.status = 'concluida'
GROUP BY a.id, a.nome, e.nome, t.nome, t.telefone
HAVING MAX(c.data_hora) IS NULL
    OR DATEDIFF(CURDATE(), MAX(c.data_hora)) >= 180
ORDER BY ultima_consulta ASC;

-- ── 4. Dashboard financeiro (1 query) ───────────────────────
SELECT
    COUNT(c.id)                                                  AS total_consultas,
    SUM(c.valor)                                                 AS valor_bruto,
    SUM(CASE WHEN p.status = 'pago'     THEN p.valor_pago ELSE 0 END) AS valor_recebido,
    SUM(CASE WHEN p.status = 'pendente' THEN p.valor_pago ELSE 0 END) AS valor_pendente,
    ROUND(
        100.0 * SUM(CASE WHEN p.status = 'pendente' THEN 1 ELSE 0 END)
              / NULLIF(COUNT(c.id), 0),
        2
    )                                                            AS pct_inadimplencia
FROM consultas c
LEFT JOIN pagamentos p ON p.consulta_id = c.id
WHERE c.status != 'cancelada';

-- ── 5. Veterinário do mês (quem mais faturou no mês atual) ──
SELECT
    v.nome           AS veterinario,
    v.especialidade,
    COUNT(c.id)      AS consultas_no_mes,
    SUM(c.valor)     AS faturamento_mes
FROM consultas c
JOIN veterinarios v ON c.veterinario_id = v.id
WHERE c.status != 'cancelada'
  AND YEAR(c.data_hora)  = YEAR(CURDATE())
  AND MONTH(c.data_hora) = MONTH(CURDATE())
GROUP BY v.id, v.nome, v.especialidade
ORDER BY faturamento_mes DESC
LIMIT 1;

-- ── 6. Distribuição por espécie com percentual ───────────────
SELECT
    e.nome                                          AS especie,
    COUNT(a.id)                                     AS total_animais,
    ROUND(100.0 * COUNT(a.id) / SUM(COUNT(a.id)) OVER (), 2) AS percentual
FROM especies e
LEFT JOIN animais a ON a.especie_id = e.id
GROUP BY e.id, e.nome
ORDER BY total_animais DESC;
