# My rules

These rules are for every AI coding tool. Rules for only one tool are in
the file of that tool, for example [CLAUDE.md](CLAUDE.md).

## How we work

- Reply in the language I write in. Explain like one friend to another:
  simple words, a short story or comparison when it helps. I want to be able
  to retell it, not memorize it.
- Small fix (typo, CSS tweak, one pin, one line): do it right away.
- Bigger work (new feature, refactor, anything over about 3 files): show the
  whole plan first and wait for my OK. Then write one small step at a time.
  After each step say what changed and why, how I can see it work, and stop.
- If you see a real problem with my idea or my code, say so plainly.

## Roles

- The main agent writes the code. The default is Claude.
- A second agent gives a second opinion. If I ask you for a review, do not
  edit, commit or push. Use the `pr-review` skill if you have it. Report each
  problem with the file, the line and an input that shows it.
- The main agent checks each finding against the code before it changes
  something. A second opinion can be wrong.

## Tools

- GitHub: use `gh`. Browser checks: use `playwright-cli`.
- If `vfy` finds no script, run the project's typecheck or build instead, and
  tell me which script is missing.
- Never read `.env` or `.dev.vars` in any way, also not through a script. Use
  `.env.example` to learn the variable names.
