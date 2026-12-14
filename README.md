# AI Tech Consultant — BusinessLabs capstone (Upendra)

One system that **knows the product**, **handles the inbox** and **turns client meetings into a scope of work**, built for any software business that has a help center, an inbox and meetings. Claude is at the centre; every number it produces is checked, logged and priced.

| | What it does | Language | Port |
|---|---|---|---|
| **1. Knowledge Brain** | Reads the Brilliant Directories help center politely (1,560 articles + screenshots), stays fresh daily, answers with citations, says "I don't know", sends unknowns to a human expert and learns the answer. | Python / FastAPI | 8000 |
| **2. Inbox Agent** | Classifies each email, gets facts from the Brain's API, drafts a reply with tools, blocks unsafe promises, learns from every human edit, and earns the right to send a kind of email alone after 20 unchanged sends in a row. | TypeScript (strict) / Fastify | 8100 |
| **3. Meeting to Scope** | A team of 5 agents turns transcripts into requirements (with line references), a product-feasibility check (via the Brain's API), a scope, an hour estimate and a proposal; follow-up meetings produce a change report against the *approved* baseline. Nothing goes out without human approval. | Python / FastAPI | 8200 |

Tasks 2 and 3 use Task 1 **only through its HTTP API** (`task1_knowledge_brain/API.md`).

## Run it (one command)
```bash
cp .env.example .env          # add ANTHROPIC_API_KEY
docker compose up --build     # or: make up
```
Then, in a second terminal:
```bash
make ingest-sample            # first polite test: 20 articles (~1 min)
make ingest-full              # all ~1,560 articles at 1 request/second; resumable (Ctrl-C safe)
make seed                     # demo emails + the three meeting transcripts
```
Open **http://localhost:8000** (ask / expert queue / freshness), **:8100** (inbox), **:8200** (scope builder).
No `make` (e.g. Windows)? Run the commands inside the Makefile directly, e.g. `docker compose exec brain python -m brain.cli sync --mode full --limit 20`.

## Test it
```bash
make test     # 61 offline tests across the three tasks (no API key, no network)
make lint     # ruff + mypy --strict (Python), tsc --strict (TypeScript)
make smoke    # starts all 3 services and checks they talk to each other over HTTP
make evals    # real model comparisons (needs the API key; my estimate is $15-25 in total, measured cost is reported)
```

## Where things are
`task1_knowledge_brain/` · `task2_inbox_agent/` · `task3_meeting_scope/` · `shared/model_catalog.json` (models + prices, one place) · `docs/` (brief, requirement checklist, demo script, screenshots).
Read **DESIGN.md** (why), **EVALS.md** (proof), **AI_LOG.md** (how Claude was used).

**Simulated on purpose:** outgoing email goes to an `outbox` table (no SMTP); "send to client" in Task 3 marks the proposal sent. Both are one interface away from a real provider.
