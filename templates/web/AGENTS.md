# {{NAME}}

<!-- First session: fill every TODO from the code, show me, then delete this line. -->

## Project

- What it is: TODO
- Stack: TODO (framework, styling, data, hosting)
- Package manager: {{PM}} (use only this one)

## Commands

{{SCRIPTS}}

## Before you say it works

1. Run `vfy` (typecheck and lint) and the build.
2. Open the changed page with `playwright-cli`. Check a 390 px and a 1440 px
   width, the console, and the loading, empty and error states.
3. Say what you could not check.

## React

- Follow the patterns that already exist in `src/`. Search before you add a
  component, a hook or a dependency.
- Derive state during render. Use an effect only to sync with something
  outside React.
- Semantic HTML first, visible focus, and `prefers-reduced-motion` for motion.
- No `any` and no `@ts-ignore` to silence an error. Fix the type.

## Agents

- The main agent writes the code. A second agent only reviews: it does not
  edit, commit or push.
- Never read `.env` or `.dev.vars`. Use `.env.example` for the names.
