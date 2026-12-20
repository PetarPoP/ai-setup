# Other tools

Claude Code is the main tool. This page says what works in other tools.

| Part | Claude Code | T3 Code with Claude | Another agent, such as Codex |
| --- | --- | --- | --- |
| `AGENTS.md` in a project | Yes | Yes | Yes, if the tool reads `AGENTS.md` |
| My global rules | Yes | Yes | No. The project file has the important ones |
| loadout skills | Yes | Yes | Only `pr-review` |
| Hooks and token protection | Yes | Yes | **No** |
| Blocked commands and questions | Yes | Yes, see the permission mode | **No** |

## T3 Code

[T3 Code](https://github.com/pingdotgg/t3code) is a window for the agents
on the computer. It runs the installed Claude Code with the same sign-in,
skills and plugins.

1. Run the setup of this repository first.
2. Install T3 Code: `winget install T3Tools.T3Code` on Windows. For Linux
   see its [install page](https://github.com/pingdotgg/t3code/blob/main/docs/user/install.md).
3. Open **Settings > Threads > New threads > Permissions**. Change
   **Full access** to **Supervised** or **Auto-accept edits**. The default
   runs commands and edits without a question.

## A second agent for a review

1. Finish the work with Claude and commit it on a branch.
2. Open a new thread with the other agent in the same project. Use the
   **Supervised** mode.
3. Write: `Review this branch against main. Use the pr-review skill. Do not
   change files.`
4. Give the findings to Claude: `Check each finding. Fix only the real ones.`

The other agent has no token protection. Do not paste a token there.
