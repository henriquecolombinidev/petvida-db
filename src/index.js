// ============================================================
// PETVIDA — src/index.js
// Tarefa 8: API Express conectada ao MySQL
// ============================================================

const express = require('express');
const mysql   = require('mysql2/promise');

const app  = express();
app.use(express.json());

// ── Conexão com o banco ──────────────────────────────────────
const pool = mysql.createPool({
    host:     process.env.DB_HOST     || 'localhost',
    user:     process.env.DB_USER     || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME     || 'petvida',
    waitForConnections: true,
    connectionLimit:    10,
});

// ── Helper ────────────────────────────────────────────────────
const query = (sql, params) => pool.execute(sql, params);

// ============================================================
// GET /api/veterinarios — lista todos os veterinários
// ============================================================
app.get('/api/veterinarios', async (req, res) => {
    try {
        const [rows] = await query('SELECT * FROM veterinarios ORDER BY nome');
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
});

// ============================================================
// GET /api/animais — usa vw_animais_detalhados
// ============================================================
app.get('/api/animais', async (req, res) => {
    try {
        const [rows] = await query('SELECT * FROM vw_animais_detalhados ORDER BY animal');
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
});

// ============================================================
// GET /api/agenda/:data — consultas de uma data (YYYY-MM-DD)
// ============================================================
app.get('/api/agenda/:data', async (req, res) => {
    try {
        const { data } = req.params;
        const [rows] = await query(
            `SELECT * FROM vw_consultas_completas
             WHERE DATE(data_hora) = ?
             ORDER BY data_hora`,
            [data]
        );
        res.json({ success: true, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
});

// ============================================================
// POST /api/consultas — agenda via sp_agendar_consulta
// Body: { animal_id, veterinario_id, data_hora, valor }
// ============================================================
app.post('/api/consultas', async (req, res) => {
    try {
        const { animal_id, veterinario_id, data_hora, valor } = req.body;
        await query(
            'CALL sp_agendar_consulta(?, ?, ?, ?)',
            [animal_id, veterinario_id, data_hora, valor]
        );
        res.status(201).json({ success: true, message: 'Consulta agendada com sucesso.' });
    } catch (err) {
        res.status(400).json({ success: false, error: err.message });
    }
});

// ============================================================
// PUT /api/consultas/:id/concluir — via sp_concluir_consulta
// Body: { diagnostico }
// ============================================================
app.put('/api/consultas/:id/concluir', async (req, res) => {
    try {
        const { id } = req.params;
        const { diagnostico } = req.body;
        await query('CALL sp_concluir_consulta(?, ?)', [id, diagnostico]);
        res.json({ success: true, message: `Consulta ${id} concluída.` });
    } catch (err) {
        res.status(400).json({ success: false, error: err.message });
    }
});

// ============================================================
// POST /api/pagamentos/:consulta_id — via sp_registrar_pagamento
// Body: { forma_pagamento }
// ============================================================
app.post('/api/pagamentos/:consulta_id', async (req, res) => {
    try {
        const { consulta_id } = req.params;
        const { forma_pagamento } = req.body;
        await query('CALL sp_registrar_pagamento(?, ?)', [consulta_id, forma_pagamento]);
        res.json({ success: true, message: 'Pagamento registrado com sucesso.' });
    } catch (err) {
        res.status(400).json({ success: false, error: err.message });
    }
});

// ============================================================
// GET /api/relatorios/dashboard — dashboard financeiro
// ============================================================
app.get('/api/relatorios/dashboard', async (req, res) => {
    try {
        const [rows] = await query(`
            SELECT
                COUNT(c.id)   AS total_consultas,
                SUM(c.valor)  AS valor_bruto,
                SUM(CASE WHEN p.status = 'pago'     THEN p.valor_pago ELSE 0 END) AS valor_recebido,
                SUM(CASE WHEN p.status = 'pendente' THEN p.valor_pago ELSE 0 END) AS valor_pendente,
                ROUND(
                    100.0 * SUM(CASE WHEN p.status = 'pendente' THEN 1 ELSE 0 END)
                          / NULLIF(COUNT(c.id), 0), 2
                ) AS pct_inadimplencia
            FROM consultas c
            LEFT JOIN pagamentos p ON p.consulta_id = c.id
            WHERE c.status != 'cancelada'
        `);
        res.json({ success: true, data: rows[0] });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
});

// ============================================================
// GET /api/relatorios/inadimplentes — usa vw_inadimplentes
// ============================================================
app.get('/api/relatorios/inadimplentes', async (req, res) => {
    try {
        const [rows] = await query('SELECT * FROM vw_inadimplentes');
        res.json({ success: true, total: rows.length, data: rows });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
});

// ── Iniciar servidor ─────────────────────────────────────────
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
    console.log(`PetVida API rodando na porta ${PORT}`);
});
