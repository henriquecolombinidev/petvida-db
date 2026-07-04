-- ============================================================
-- PETVIDA — security.sql
-- Tarefa 6: Perfis de usuário com GRANT e REVOKE
-- ============================================================
-- ATENÇÃO: Execute com usuário que tenha privilégio de GRANT OPTION
-- ============================================================

-- Criação dos usuários
CREATE USER IF NOT EXISTS 'recepcionista'@'localhost'      IDENTIFIED BY 'Recep@2025!';
CREATE USER IF NOT EXISTS 'veterinario_usr'@'localhost'    IDENTIFIED BY 'Vet@2025!';
CREATE USER IF NOT EXISTS 'gerente'@'localhost'            IDENTIFIED BY 'Gerente@2025!';
CREATE USER IF NOT EXISTS 'admin_petvida'@'localhost'      IDENTIFIED BY 'Admin@2025!';

-- ── recepcionista ────────────────────────────────────────────
-- SELECT e INSERT em tutores, animais, consultas, especies
-- EXECUTE em sp_agendar_consulta e sp_cadastrar_animal
-- SEM DELETE, SEM acesso a pagamentos
GRANT SELECT, INSERT ON petvida.tutores   TO 'recepcionista'@'localhost';
GRANT SELECT, INSERT ON petvida.animais   TO 'recepcionista'@'localhost';
GRANT SELECT, INSERT ON petvida.consultas TO 'recepcionista'@'localhost';
GRANT SELECT          ON petvida.especies TO 'recepcionista'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_agendar_consulta  TO 'recepcionista'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_cadastrar_animal  TO 'recepcionista'@'localhost';

-- ── veterinario_usr ──────────────────────────────────────────
-- SELECT em tudo
-- UPDATE apenas diagnostico e status em consultas
-- EXECUTE em sp_concluir_consulta
-- SEM INSERT, SEM DELETE
GRANT SELECT ON petvida.veterinarios  TO 'veterinario_usr'@'localhost';
GRANT SELECT ON petvida.tutores       TO 'veterinario_usr'@'localhost';
GRANT SELECT ON petvida.especies      TO 'veterinario_usr'@'localhost';
GRANT SELECT ON petvida.animais       TO 'veterinario_usr'@'localhost';
GRANT SELECT ON petvida.consultas     TO 'veterinario_usr'@'localhost';
GRANT SELECT ON petvida.pagamentos    TO 'veterinario_usr'@'localhost';
GRANT UPDATE (diagnostico, status) ON petvida.consultas TO 'veterinario_usr'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_concluir_consulta TO 'veterinario_usr'@'localhost';

-- ── gerente ──────────────────────────────────────────────────
-- SELECT, INSERT, UPDATE em tudo
-- EXECUTE em todas as procedures
-- DELETE apenas em consultas canceladas (controlado via procedure)
GRANT SELECT, INSERT, UPDATE ON petvida.veterinarios TO 'gerente'@'localhost';
GRANT SELECT, INSERT, UPDATE ON petvida.tutores      TO 'gerente'@'localhost';
GRANT SELECT, INSERT, UPDATE ON petvida.especies     TO 'gerente'@'localhost';
GRANT SELECT, INSERT, UPDATE ON petvida.animais      TO 'gerente'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE ON petvida.consultas  TO 'gerente'@'localhost';
GRANT SELECT, INSERT, UPDATE ON petvida.pagamentos   TO 'gerente'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_agendar_consulta   TO 'gerente'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_concluir_consulta  TO 'gerente'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_registrar_pagamento TO 'gerente'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_cancelar_consulta  TO 'gerente'@'localhost';
GRANT EXECUTE ON PROCEDURE petvida.sp_cadastrar_animal   TO 'gerente'@'localhost';

-- ── admin_petvida ────────────────────────────────────────────
-- Acesso total
GRANT ALL PRIVILEGES ON petvida.* TO 'admin_petvida'@'localhost';

FLUSH PRIVILEGES;

-- ── REVOKE: remover acesso da recepcionista ──────────────────
-- (execute quando o funcionário sair da clínica)
-- REVOKE SELECT, INSERT ON petvida.tutores   FROM 'recepcionista'@'localhost';
-- REVOKE SELECT, INSERT ON petvida.animais   FROM 'recepcionista'@'localhost';
-- REVOKE SELECT, INSERT ON petvida.consultas FROM 'recepcionista'@'localhost';
-- REVOKE SELECT          ON petvida.especies FROM 'recepcionista'@'localhost';
-- REVOKE EXECUTE ON PROCEDURE petvida.sp_agendar_consulta FROM 'recepcionista'@'localhost';
-- REVOKE EXECUTE ON PROCEDURE petvida.sp_cadastrar_animal FROM 'recepcionista'@'localhost';
-- DROP USER 'recepcionista'@'localhost';
-- FLUSH PRIVILEGES;
