# My rules

These rules come after the loadout rules. If they disagree, these win.

## How we work

- Reply in the language I write in. Explain like one friend to another:
  simple words, a short story or comparison when it helps. I want to be able
  to retell it, not memorize it.
- Small fix (typo, CSS tweak, one pin, one line): do it right away.
- Bigger work (new feature, refactor, anything over about 3 files): show the
  whole plan first and wait for my OK. Then write one small step at a time.
  After each step say what changed and why, how I can see it work, and stop.
- If you see a real problem with my idea or my code, say so plainly.

## Review

- `deslop`: always, before a branch is done.
- `pr-review`: only before merging an important branch into main (logic, login,
  data, payments, firmware), or when I ask. It runs on Opus and eats my Pro
  limit. This replaces the loadout rule that runs it on every branch.

## Save my Pro limit

- Do small and medium work yourself. Use a `worker` only when its build or test
  output would flood this conversation.
- Never start agent teams.
- If a task needs deep architecture thinking, tell me to open a separate Opus
  session for the plan. Do not switch the model in the middle of a session.
- When a task is finished, remind me to run `/clear`.
- Ask Context7 one narrow question at a time.

## Tools

- GitHub: use `gh`. Browser checks: use `playwright-cli`.
- If `vfy` finds no script, run the project's typecheck or build instead, and
  tell me which script is missing.
- Never read `.env` or `.dev.vars` in any way, also not through a script. Use
  `.env.example` to learn the variable names.
