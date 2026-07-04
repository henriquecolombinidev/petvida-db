# 🐾 PetVida — Sistema de Gerenciamento de Clínica Veterinária

![MySQL](https://img.shields.io/badge/MySQL-8.0-blue?logo=mysql)
![Node.js](https://img.shields.io/badge/Node.js-18+-green?logo=node.js)
![Express](https://img.shields.io/badge/Express-4.18-lightgrey?logo=express)
![License](https://img.shields.io/badge/License-MIT-yellow)

## 📋 Descrição

O **PetVida** é um sistema completo de banco de dados para gerenciamento de clínicas veterinárias, desenvolvido como projeto final da disciplina de Banco de Dados. O sistema controla veterinários, tutores, animais, consultas e pagamentos, com automações via Triggers, Stored Procedures e Functions.

O projeto evoluiu ao longo de 9 tarefas — desde a modelagem e criação das tabelas até a exposição dos dados via API REST com Node.js e Express, seguindo boas práticas de segurança (GRANT/REVOKE por perfil de usuário) e auditoria automática de alterações.

---

## 🗂️ Estrutura de Pastas

```
petvida-db/
├── database/
│   ├── schema.sql       # Criação das 6 tabelas e constraints
│   ├── seed.sql         # Dados de exemplo (5 espécies, 3 vets, 8 tutores, 15 animais, 20 consultas)
│   ├── views.sql        # 5 Views com JOINs complexos
│   ├── procedures.sql   # 5 Stored Procedures com transações
│   ├── functions.sql    # 5 Functions usáveis em SELECT
│   ├── triggers.sql     # Tabela de log + 5 Triggers automáticos
│   ├── reports.sql      # 6 Relatórios gerenciais avançados
│   ├── security.sql     # GRANT/REVOKE por perfil de usuário
│   └── backup.sh        # Script de backup com data no nome
├── src/
│   └── index.js         # API Express com 8 endpoints
├── docs/
│   └── der.png          # Diagrama Entidade-Relacionamento
├── backups/             # Arquivos de backup gerados
├── package.json
├── .gitignore
└── README.md
```

---

## 🛠️ Tecnologias Utilizadas

| Tecnologia | Uso |
|------------|-----|
| MySQL 8.0  | Banco de dados principal |
| Node.js 18 | Runtime da API |
| Express 4  | Framework HTTP |
| mysql2     | Driver MySQL para Node.js |

---

## 🚀 Instalação e Execução

### Pré-requisitos
- MySQL 8.0+
- Node.js 18+

### 1. Clonar o repositório
```bash
git clone https://github.com/seu-usuario/petvida-db.git
cd petvida-db
```

### 2. Importar o banco de dados
```sql
-- No MySQL Workbench ou terminal MySQL:
SOURCE database/schema.sql;
SOURCE database/seed.sql;
SOURCE database/views.sql;
SOURCE database/procedures.sql;
SOURCE database/functions.sql;
SOURCE database/triggers.sql;
```

### 3. Instalar dependências e iniciar a API
```bash
npm install
npm start
```

A API estará disponível em `http://localhost:3000`.

---

## 📡 Endpoints da API

| Método | Endpoint | Descrição |
|--------|----------|-----------|
| GET    | `/api/veterinarios` | Lista todos os veterinários |
| GET    | `/api/animais` | Lista animais com detalhes (via view) |
| GET    | `/api/agenda/:data` | Agenda de uma data (YYYY-MM-DD) |
| POST   | `/api/consultas` | Agenda nova consulta (via procedure) |
| PUT    | `/api/consultas/:id/concluir` | Conclui consulta com diagnóstico |
| POST   | `/api/pagamentos/:consulta_id` | Registra pagamento |
| GET    | `/api/relatorios/dashboard` | Dashboard financeiro |
| GET    | `/api/relatorios/inadimplentes` | Consultas com pagamento pendente |

---

## 🗄️ Modelo de Dados (DER)

> Veja o diagrama completo em `docs/der.png`

As 6 tabelas do sistema:

- **veterinarios** — cadastro de médicos veterinários (crmv único)
- **tutores** — donos dos animais (cpf único)
- **especies** — tabela de domínio (Cachorro, Gato, Pássaro, Peixe, Réptil)
- **animais** — animais vinculados a tutores e espécies
- **consultas** — atendimentos com status ENUM e índice em data_hora
- **pagamentos** — um pagamento por consulta (FK UNIQUE), com forma e status ENUM

---

## 🔐 Perfis de Usuário

| Perfil | Permissões |
|--------|-----------|
| `recepcionista` | SELECT/INSERT em tutores, animais, consultas; EXECUTE em sp_agendar e sp_cadastrar |
| `veterinario_usr` | SELECT em tudo; UPDATE(diagnostico, status) em consultas; EXECUTE em sp_concluir |
| `gerente` | SELECT/INSERT/UPDATE em tudo; DELETE em consultas canceladas; EXECUTE em todas as procedures |
| `admin_petvida` | ALL PRIVILEGES |

---

## 👤 Autor

**Seu Nome**
- LinkedIn: [linkedin.com/in/seu-perfil](https://linkedin.com)
- GitHub: [@seu-usuario](https://github.com)

---

## 📄 Licença

Este projeto está sob a licença MIT. Veja o arquivo [LICENSE](LICENSE) para mais detalhes.
