# WindowShopper

Read BRIEF.html

## Setup

- Run Claude Code on your computer, in this folder. Chrome, `reports/` and the session all live there. Cloud sessions are not supported.
- Install the Claude in Chrome extension and sign it in to the same claude.ai account as Claude Code. Keep Chrome open while the session runs.
- In Claude Code run `/chrome` and turn on "Enabled by default" (or start with `claude --chrome`). Running `/chrome` once without that does not keep Chrome connected in later sessions.
- For sites Chrome can't read, connect the Lupa MCP server once, for all your projects: `claude mcp add --scope user lupa -- uv run --directory <Lupa folder> lupa`, with your own path to Lupa in place of `<Lupa folder>`. Keep the name `lupa`: `.claude/settings.json` allows its tools by that name.
- When Chrome isn't connected or can't read a page, the session tries Lupa, then WebFetch, then search results. That includes when Claude in Chrome refuses a site and says not to try it another way. A price found only in search results is tagged "Not verified".
- From your phone: reach the same session through Claude Code remote access, and read the published "WindowShopper reports" page on claude.ai while signed in.
- `.claude/settings.json` allows no Bash, git or gh, so during a build the builder's and Checker's Bash, git and gh calls come to you as permission prompts.
