# Agent Skill — n8n Easy Setup

This folder contains a skill for AI coding assistants that understand the
[Anthropic Skills format](https://docs.claude.com/en/docs/claude-code/skills) (Claude Code, Claude Agent SDK, etc.). The same `SKILL.md` is also a useful drop-in for Cursor, Copilot Chat, or any other tool that accepts a Markdown system prompt — point your tool at it.

## Install for Claude Code

Either:
- Copy `n8n-easy-setup/` into `~/.claude/skills/` (user-scope), or
- Symlink it from the repo: `ln -s "$(pwd)/n8n-easy-setup" ~/.claude/skills/n8n-easy-setup`

Then in Claude Code, the skill will auto-load whenever the user's request matches the trigger ("install n8n", "set up n8n", "n8n docker", etc.).

## Install for other tools

The file you want is `n8n-easy-setup/SKILL.md`. Drop its body into:
- Cursor: project rules / `.cursorrules`
- GitHub Copilot Chat: `.github/copilot-instructions.md`
- Generic: feed as a system prompt or context document

The frontmatter (`name`, `description`) is Claude-specific routing metadata; other tools will ignore it harmlessly.
