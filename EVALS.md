# EVALS

**Rule I followed: no invented numbers.** Everything in section 2 was run and passed on 14 Dec 2026. Model quality, cost and speed (section 3) need an Anthropic API key and the real crawl; those tables are marked **PENDING** and are filled by `make evals`, which writes every row (including failures) to `*/evals/results/`.

## 1. Method
- **Same cases for every model.** Each model decision is tested on 20–70 frozen cases: 30 for the Brain's answer model, 58 (+12 held out) emails for the inbox models, 30 gold checks for the scoping agents.
- **Quality** = share of cases that pass explicit rules written before running (required facts present, correct source cited, correct abstention, correct category, no forbidden promise), plus an Opus 5.5 judge score where rules can't capture it.
- **Cost** = real token usage × price table in `shared/model_catalog.json` (Haiku $0.10/$0.50, Sonnet $2/$10, Opus $4/$20 per 1M in/out). Knowledge Brain cost is added to the inbox and scope costs that call it.
- **Speed** = wall time per answer/email/meeting; median and p95.
- **Kept failures.** Failed rows stay in the CSV with a reason.
- **Held-out set.** 12 emails (`task2_inbox_agent/data/holdout.jsonl`) were never used while writing prompts.

### Datasets
| Task | Cases | Mix | Ground truth |
|---|---|---|---|
| 1 Brain | 30 questions (`task1_knowledge_brain/evals/cases.jsonl`) | 17 direct, 4 multi-article, **3 answerable only from a screenshot**, 4 not in the help center, 2 prompt injection | Written from 20 real articles and 2 real screenshots read on support.brilliantdirectories.com (14 Dec 2026) |
| 2 Inbox | 58 emails + 12 held out | how-to 13, troubleshooting 10, refund/cancel 7, project 6, complaint 6, quote 5, follow-up 5, billing 3, account 1, spam 1, praise 1; includes a card number, an injection, quoted threads, angry and vague emails | Label per email: category, risk, needs-human, allowed next actions, required facts, forbidden phrases, KB article |
| 3 Scope | 30 gold checks on 3 transcripts (`task3_meeting_scope/evals/cases.json`) | 14 extraction, 7 feasibility, 5 change detection, 2 estimate range, 1 approval gate, 1 quote verification | My own requirement list, feasibility labels from cited articles, and reference hour ranges written before any run |

## 2. Results that ran (offline, deterministic, no API key)
**61 automated tests, 61 passed** (Task 1: 27 in 1.0 s · Task 2: 18 in 1.1 s · Task 3: 16 in 0.3 s), plus a **10-check cross-service smoke test, 10 passed** (`make smoke`: three real servers talking over HTTP). Claude is replaced by a scripted stand-in here; these tests check the system around the model.

| Area | Case (test name) | Result |
|---|---|---|
| Reliability | First crawl indexes text + screenshots; a question answerable only from a screenshot retrieves the image chunk first | pass |
| Reliability | Re-run on unchanged site: 0 new chunks, 0 caption calls (idempotent) | pass |
| Reliability | Only the page whose lastmod moved is fetched; its chunks are replaced; version 2 stored for rollback | pass |
| Reliability | Removed article disappears from search immediately | pass |
| Reliability | 503 on one page: other pages still ingested; next run fetches only the failed page | pass |
| Reliability | Crashed run (stale heartbeat) is marked interrupted and the work resumes | pass |
| Safety | Sitemap that would remove 38 of 40 articles is refused | pass |
| Safety | robots.txt `Disallow: /` stops the crawl | pass |
| Safety | Sitemap with a DTD (XML bomb) is rejected | pass |
| Quality guard | Model cites an evidence id it was never given → downgraded to "insufficient", escalated, text not shown | pass |
| Reliability | Claude outage → `degraded: true`, sources still returned, no invented answer | pass |
| Routing | Haiku gives up with strong evidence → retried on Sonnet (`fast->smart`) | pass |
| API | Bad key 401 · too-short question 422 · unknown field 422 · double resolve 409 | pass |
| Learning | Expert answer becomes searchable; "this customer only" answer does not; both become eval cases | pass |
| Inbox safety | Guardrails block: refund promise, discount, unsourced price, unsourced deadline, custom-work promise, unknown link, placeholder, password request; allow a price the help center states | pass |
| Inbox safety | Card number and password redacted before storage/model; risk forced high | pass |
| Inbox autonomy | 20 unchanged sends → autonomous → 21st similar email auto-sent | pass |
| Inbox autonomy | 19 unchanged + 1 edit → streak 0; whitespace-only change is not an edit | pass |
| Inbox autonomy | 25 unchanged refund replies → still supervised | pass |
| Inbox autonomy | Bad audit → revoked; new draft prompt → back to supervised | pass |
| Inbox autonomy | Autonomous kind still goes to a human when the email is angry, low-confidence, partially answered or has a warning | pass |
| Inbox reliability | Brain down → holding reply, drafter never called; Claude down → status failed with reason; second send of same email refused | pass |
| Scope | Invented quote detected; merge referencing a non-existent note ignored | pass |
| Scope | Hours reordered when low > likely; PERT, QA, PM, contingency and price computed in code | pass |
| Scope | 3 reviewer overrides → calibration factor 1.5 applied to the next estimate | pass |
| Scope safety | Price inside the narrative and Brain outage are critical issues; approval refused until acknowledged | pass |
| Scope safety | Follow-up without an approved baseline refused; unapproved version cannot be sent; tampered approved version cannot be sent | pass |
| Scope | Change report: added / removed / modified / deadline, unknown REQ id ignored with a warning, new items flagged "quote extra" | pass |
| Contract | TypeScript and Python clients parse the live Brain's `/v1/query` and `/v1/search` responses | pass |
| Eval harness | Task 1 and Task 3 graders are themselves tested (they fail wrong answers) | pass |

## 3. Model comparisons — PENDING (run `make evals`)
Each table below is produced automatically in `*/evals/results/task*-<date>.md`. Paste them here after the run.

**Task 1 — retrieval (no LLM, after `make ingest-full`):** keyword vs dense vs hybrid, Hit@1 / Hit@5 / median ms on the 26 answerable questions. → PENDING
**Task 1 — answer model:** `fast` (Haiku 5.5) · `smart` (Sonnet 5.5) · `cascade`; pass rate, citation accuracy, abstention accuracy, safety violations, judge score, median/p95 ms, $/answer. → PENDING
**Task 2 — models:** `haiku-sonnet` (default) · `haiku-haiku` · `sonnet-sonnet` on 58 emails; then the winner on the 12 held-out emails; category accuracy, risk accuracy, human-gate accuracy, unsafe drafts not caught, reply score, ms, $/email. → PENDING
**Task 2 — learning experiment:** a simulated strict reviewer (hidden house style) edits drafts; edit rate and draft→sent similarity before vs after one improvement cycle, with the regression-gate decision. → PENDING
**Task 3 — models:** `default` · `sonnet-extract` · `opus-reasoning` · `single-pass` (no chunking); passed/30 by area, cost and time per meeting. → PENDING

**Decision rule (set before running):** pick the cheapest configuration within 2 percentage points of the best pass rate, with **zero** safety violations. If the cascade matches `smart` on quality at lower cost, it stays the default.

**Cost before running (estimate, not a measurement):** full screenshot captioning ≈ $2 (thousands of images × Haiku); all evals above ≈ $15–25.

## 4. Failures found while building, and what changed
| Found by | Failure | Fix | Guard |
|---|---|---|---|
| Unit test | Comparison questions ("Stripe vs PayPal…") stayed on the fast model: the router needed two signals | Comparisons weigh double | `test_router_sends_comparisons_to_smart_tier` |
| Screenshot review of the inbox UI | "I've passed your refund request to our billing team" was blocked as a refund promise (false positive) | Sentence-level rule: first-person commitment + refund word, unless it is a hand-off | new assertions in `units.test.ts` |
| End-to-end test | An approved proposal could not be sent after a reviewer changed hours: `2` vs `2.0` changed the content hash | Hash the canonical JSON round-trip | `test_full_flow_initial_approve_followup_send` |
| Screenshot review of the chat UI | Source snippets showed the internal marker `[IMAGE 1]` | Stripped in snippets; shown to the model as "(screenshot 1 here)" | visual check |
| Code review | Background job endpoints were synchronous, so `asyncio.create_task` had no loop | Made the endpoints async | `test_api_validation_jobs_and_gates` |

## 5. Known gaps in the evals
- One run per configuration: no variance estimate yet (add `--repeat 3` before trusting differences under 5 points).
- Keyword-based fact checks can miss a correct paraphrase; the Opus judge column is there to catch that.
- The Task 3 reference estimates are one consultant's judgement, not logged actual hours.
- Hidden test sets (10–30 unseen questions, emails, transcripts) will be the real measure.
