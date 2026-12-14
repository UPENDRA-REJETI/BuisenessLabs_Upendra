# AI_LOG

**Tool:** Claude (one tool only, as the rules require). The full conversation is the end-to-end log: export it from the Claude app and attach it to the submission.

> **Upendra, finish this page before you submit.** The rules say: real prompts only, and a rejection you actually made. Prompt 1 below is the real first prompt. Fill prompts 2–5 with the most useful prompts you send while you review, run and change this code. Write the rejection from your own review. Do not keep the TODO lines.

## My 5 most useful prompts
1. **Kick-off (real, 14 Dec 2026):** *"Go through the whole document carefully and observe the depth required for the assignment submission and everything required carefully and complete the full assignment in depth as if you are the recruiter and get all the requirements done for this submission…"* (with the brief PDF and the prep-guide link attached).
   Why it was useful: giving both the brief and the guide made Claude read the real help center first (sitemap: 1,560 articles, 145 folders, Freshdesk markup, robots rules) and build eval questions from real articles and screenshots instead of guesses.
2. TODO: _your prompt_ — why it helped.
3. TODO: _your prompt_ — why it helped.
4. TODO: _your prompt_ — why it helped.
5. TODO: _your prompt_ — why it helped.

## One time I rejected the AI's answer
TODO: describe a real case from your own review: what Claude produced, what was wrong, how you found out, and what you did instead.

## Mistakes in AI-written code that testing caught during the build
These were found by Claude's own tests and screenshot checks in the same conversation (details in EVALS.md §4). They are useful material for your rejection story only if you verify them yourself:
- The refund guardrail blocked "I've passed your refund request to our billing team": a false positive that would have annoyed reviewers and slowed autonomy. Replaced by a sentence-level rule with tests.
- An approved proposal became unsendable after an hours override because `2` and `2.0` hashed differently.
- The router kept comparison questions on the cheap model.
- Source snippets leaked the internal `[IMAGE 1]` marker into the chat screen.
