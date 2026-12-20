# Decisions

Why the setup looks like this. Checked in 2026-12.

| Decision | Reason |
| --- | --- |
| loadout stays a separate clone | Updates come from the original repository, and my files never conflict with it. |
| Shared rules in `AGENTS.md`, Claude rules in `CLAUDE.md` | Many tools read `AGENTS.md`. I can change the tool and keep the rules. |
| One agent writes, a second agent only reviews | Two agents that edit the same files undo the work of each other. |
| Native Windows, not WSL | The Windows patch makes loadout work there. Projects stay in place, plugins work in the desktop app, and the serial ports are direct. The cost: no sandbox. |
| Sonnet by default | The default on the Pro plan is Opus, and Opus costs twice as much per token. Use Opus in a separate session for hard plans. |
| `pr-review` only for important branches | The skill runs on Opus with high effort. |
| Cache time for subagents stays at the default | A one-hour cache costs more to write. Look at `/usage` before you change it. |
| No automatic push or pull | loadout hooks run code on the computer, so a person looks at the changes first. |
| Espressif MCP only in IoT projects | Web projects do not need it. Its limit is 40 requests per hour. |
| No build in a global Stop hook | It would run a firmware build after each answer. |
