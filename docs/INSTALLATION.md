# Installation and rollback

Follow the [PowerShell quick start](../README.md#try-it-in-codex) from the directory containing this repository's README. The destination is a separate development workspace. No CSP installation or Lua interpreter is needed to read the skill.

| Scope | Expected entry file |
| --- | --- |
| One Git workspace | `<root>/.agents/skills/ac-lua-dashboard-developer/SKILL.md` |
| Personal, optional | `$HOME/.agents/skills/ac-lua-dashboard-developer/SKILL.md` |

For a personal installation, use `$project = $HOME` in the quick start. Pick one scope to avoid duplicate names. Only repository discovery was tested here. See [OpenAI's directory rules](https://learn.chatgpt.com/docs/build-skills).

1. Copy the whole folder including the digit atlas. Keep the directory name unchanged.
2. Open a new Codex CLI session inside the target repository. Check `/skills` and try the [read-only example](USAGE.md).
3. If missing, check for an extra enclosing folder, disabled skill or duplicate copy. Restart Codex after correcting the path.
4. Before upgrading, preserve local edits and move the previous folder outside the discovery path. Restore it to roll back. To uninstall, move only the added folder out of scope and restart Codex.

Never use a vehicle folder as the installation destination.
