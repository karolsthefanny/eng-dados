# Engenharia-de-Dados-UFS
Repositório do projeto da disciplina de Engenharia de Dados (Universidade Federal de Sergipe), dividido em três etapas: persistência relacional no PostgreSQL, modelagem e CRUD orientado a documentos no MongoDB e pipelines de ETL no Apache Hop para carga de um Data Warehouse.

## O que foi construído

O projeto gira em torno do domínio acadêmico de uma universidade (usuários, professores, disciplinas, turmas e alocações) e cobre o ciclo completo do dado:
1. **Banco Relacional (PostgreSQL na AWS RDS):** criação do schema `universidade` e implementação de uma interface de linha de comando (CLI) em Python para manipular os registros.
2. **Banco NoSQL (MongoDB Atlas):** migração do modelo relacional para 11 coleções validadas com `$jsonSchema` e operações CRUD sobre documentos.
3. **ETL e Data Warehouse (Apache Hop):** extração dos dados brutos (CSVs institucionais, PostgreSQL e MongoDB), limpeza e carga em um esquema estrela (`dw_universidade`).

## CRUD Relacional (PostgreSQL / AWS RDS)

Aplicação de terminal em Python (`psycopg2-binary` e `python-dotenv`) que realiza operações CRUD (inserir, listar, atualizar e deletar) nas tabelas `usuario`, `professor`, `turma` e `leciona` do schema `universidade` definido em `universidade.sql`, utilizando conexão segura com `sslmode="require"`.

### Arquivos principais

- `universidade.sql`: script DDL/DML do schema `universidade`.
- `setup_db.py`: executa `universidade.sql` no PostgreSQL para criar e popular as tabelas iniciais.
- `db.py`: conexão com o banco via `.env` (`sslmode="require"`) e formatação de resultados no terminal.
- `crud.py`: operações de inserção, listagem, atualização e exclusão para `usuario`, `professor`, `turma` e `leciona`.
- `main.py`: menu interativo de terminal.
- `.env.example`: modelo de variáveis de ambiente.

### Instalação e execução

1. Crie e ative um ambiente virtual e instale as dependências:

```bash
python -m venv .venv
```

- **Windows (PowerShell):**
```powershell
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
```

- **Linux / macOS:**
```bash
source .venv/bin/activate
pip install -r requirements.txt
```

2. Configure as credenciais do banco copiando `.env.example` para `.env`:

```bash
cp .env.example .env
```

Preencha `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` e `DB_PASSWORD` com os dados da sua instância PostgreSQL (AWS RDS).

3. Crie e popule as tabelas iniciais:

```bash
python setup_db.py
```

4. Execute o menu CRUD no terminal:

```bash
python main.py
```

## Parte 2 — NoSQL (MongoDB Atlas / AWS)

A pasta `mongo/` mapeia todas as 16 tabelas de `universidade.sql` para **11 coleções** no MongoDB Atlas, com validadores `$jsonSchema`, índices únicos, script de migração (via PostgreSQL ou fallback direto do `universidade.sql`) e aplicação CRUD de terminal para `usuario`, `estudante`, `vinculo` e `curso`.

### Arquivos principais (`mongo/`)

- `mongo/MAPEAMENTO.md`: justificativa de embedding vs. referência tabela por tabela, exemplos JSON de cada coleção e estratégia de garantia das restrições.
- `mongo/mongo_db.py`: conexão PyMongo via `.env` (`MONGO_URI`, `MONGO_DB`) e formatação JSON.
- `mongo/criar_colecoes.py`: cria as 11 coleções com validadores `$jsonSchema` e índices únicos.
- `mongo/migrar_postgres_para_mongo.py`: migra os dados do PostgreSQL (via `psycopg2`) para o MongoDB no formato mapeado; aceita fallback direto de `universidade.sql` (`--fonte auto|postgres|sql`).
- `mongo/crud_mongo.py`: menu interativo de terminal para CRUD de `usuario`, `estudante`, `vinculo` e `curso`, exibindo o documento afetado e a contagem antes/depois.

### Configuração e execução (Parte 2)

1. Instale/atualize as dependências no ambiente virtual:

```bash
pip install -r requirements.txt
```

2. Preencha `MONGO_URI` e `MONGO_DB` no `.env` (na raiz do repositório ou em `mongo/.env`, usando `.env.example` como modelo).

3. Crie as coleções com `$jsonSchema` e índices únicos:

```bash
python mongo/criar_colecoes.py
```

4. Migre os dados do PostgreSQL para o MongoDB (ou use `--fonte sql` para carregar direto de `universidade.sql`):

```bash
python mongo/migrar_postgres_para_mongo.py
# Ou forçando leitura direta de universidade.sql:
python mongo/migrar_postgres_para_mongo.py --fonte sql
```

5. Execute o menu CRUD no MongoDB:

```bash
python mongo/crud_mongo.py
```

## Parte 3 — ETL no Apache Hop

O esquema estrela e as pipelines ficam em `hop/`. Execute `hop/sql/criar_esquema_estrela.sql`
em uma instalacao nova. Para o DW ja existente, execute `hop/sql/migrar_fato_turma_com_ponte.sql`
no banco `dw_universidade` antes de abrir `hop/fato_turma.hpl`.

A pipeline `fato_turma.hpl` le os CSVs de turmas em `hop/dados/`, procura disciplina e semestre
nas dimensoes e grava uma linha de fato por linha de origem. Ela retorna o `sk_fato` gerado,
separa os docentes por virgula e grava as associacoes em `bridge_turma_professor`. Nomes vazios
ou sem correspondencia em `dim_professor` sao registrados em `etl_docente_nao_encontrado`.
O carregamento da fato confirma cada linha antes de enviar sua chave gerada para a ponte e a
tabela de auditoria, preservando a integridade das chaves estrangeiras.

Execute primeiro as pipelines das dimensoes e depois `fato_turma.hpl`, usando a conexao Hop
`dw_destino`. Antes de recarregar os dados, esvazie as tabelas da carga anterior:

```sql
TRUNCATE etl_docente_nao_encontrado, bridge_turma_professor, fato_turma RESTART IDENTITY;
```

A combinacao `codigo_turma`, `codigo_componente`, `ano`, `periodo`, `campus_turma` e `local`
se repete em 12 pares nos CSVs atuais. A pipeline preserva cada linha de origem com um `sk_fato`
proprio, sem descartar registros automaticamente. Revise essas repeticoes antes de interpretar
somas agregadas.

## Equipe

Trabalho prático desenvolvido sob a orientação do **Prof. Dr. André Britto de Carvalho**.

- Iago Soares de Macedo
- João Paulo Amorim Bastos
- Karol Stheffany da Cruz Menezes

## Informações Acadêmicas

**Universidade Federal de Sergipe (UFS)**  
Centro de Ciências Exatas e Tecnologia (CCET)  
Departamento de Computação (DCOMP)

> **Disciplina:** Engenharia de Dados  
**Período:** 2026.2
