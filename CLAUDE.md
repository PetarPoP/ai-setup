@AGENTS.md

# Only for Claude

These rules, and the rules in AGENTS.md, come after the loadout rules. If they
disagree, these win.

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
