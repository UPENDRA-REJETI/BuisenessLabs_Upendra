# Everything you need, in order. `make up` is the one-command run.
.PHONY: up down setup test lint ingest-sample ingest-full seed evals-retrieval evals smoke

up:            ## build and start all three services (needs Docker + .env)
	@test -f .env || cp .env.example .env
	docker compose up --build

down:
	docker compose down

setup:         ## local (no Docker) install of all dev dependencies
	pip install -r task1_knowledge_brain/requirements-dev.txt -r task3_meeting_scope/requirements-dev.txt
	cd task2_inbox_agent && npm install && npm run build

test:          ## all unit + integration tests, offline (no API key needed)
	cd task1_knowledge_brain && python -m pytest -q
	cd task2_inbox_agent && npm test
	cd task3_meeting_scope && python -m pytest -q

lint:
	cd task1_knowledge_brain && ruff check brain tests evals && mypy brain
	cd task2_inbox_agent && npm run typecheck
	cd task3_meeting_scope && ruff check scope tests evals && mypy scope

ingest-sample: ## polite first test: 20 articles
	docker compose exec brain python -m brain.cli sync --mode full --limit 20

ingest-full:   ## full read of ~1,560 articles at 1 req/s (~30-40 min incl. screenshots). Resumable.
	docker compose exec brain python -m brain.cli sync --mode full

seed:          ## load demo emails and transcripts into the running apps
	cd task2_inbox_agent && npm run seed -- --limit 15
	cd task3_meeting_scope && python -m scope.seed_demo

evals-retrieval: ## Task 1 retrieval evals (no API key needed)
	docker compose exec brain python -m evals.run_evals --retrieval-only

evals:         ## all LLM evals (real money: estimated $15-25 in total; the runs report measured cost)
	docker compose exec brain python -m evals.run_evals --configs fast,smart,cascade --judge
	cd task2_inbox_agent && BRAIN_URL=http://localhost:8000 npm run evals -- --configs haiku-sonnet,haiku-haiku,sonnet-sonnet
	cd task2_inbox_agent && BRAIN_URL=http://localhost:8000 npm run evals -- --split holdout --configs haiku-sonnet
	cd task2_inbox_agent && BRAIN_URL=http://localhost:8000 npm run evals -- --learning
	cd task3_meeting_scope && BRAIN_URL=http://localhost:8000 python -m evals.run_evals --configs default,sonnet-extract,opus-reasoning,single-pass

smoke:         ## end-to-end check across the three services (no Docker, no API key)
	bash scripts/smoke_local.sh
