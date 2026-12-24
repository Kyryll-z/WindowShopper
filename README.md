# WindowShopper

Read BRIEF.html

## Setup

- Run Claude Code on your computer, in this folder. Chrome, `reports/`, the session and the daily check all live there. Cloud sessions are not supported; only the notifier below runs in the cloud.
- Install the Claude in Chrome extension and sign it in to the same claude.ai account as Claude Code. Keep Chrome open while the session runs.
- In Claude Code run `/chrome` and turn on "Enabled by default" (or start with `claude --chrome`). Running `/chrome` once without that does not keep Chrome connected in later sessions.
- For sites Chrome can't read, connect the Lupa MCP server once, for all your projects: `claude mcp add --scope user lupa -- uv run --directory <Lupa folder> lupa`, with your own path to Lupa in place of `<Lupa folder>`. Keep the name `lupa`: `.claude/settings.json` allows its tools by that name.
- When Chrome isn't connected or can't read a page, the session tries Lupa, then WebFetch, then search results. That includes when Claude in Chrome refuses a site and says not to try it another way. A price found only in search results is tagged "Not verified".
- From your phone: reach the same session through Claude Code remote access, and read the published "WindowShopper reports" page on claude.ai while signed in.

## Watching: daily check and phone pushes

Set these up after the first find, once `reports/page.html` has the page's claude.ai URL in its `artifact-url` meta.

- Phone: install the Claude app, sign in to the same claude.ai account, and allow its notifications. In Claude Code run `/config` and turn on "Push when Claude decides" (saved to your account, so it holds on every device).
- Daily check: in your editor, open a new Claude Code session in this folder, switch it to auto mode, and say `watch daily`. It schedules `watch` every morning at about 7:00 in that session and tells you the next run time. Leave that session and Chrome open. The schedule lives only in that session: if the editor closes or restarts, or after 30 days, say `watch daily` again; saying it again replaces the schedule rather than adding a second one. Use that session for nothing else, so its conversation stays short.
  It runs there, not from Windows Task Scheduler, because saving prices read from store pages needs an approval an unattended `claude -p` run can't get. `.claude/settings.json` allows every tool it uses and sets `CLAUDE_CODE_ARTIFACT=1`, which a session started outside the editor needs for the page's `db` tools.
- Notifier: in Claude Code run `/schedule` and make a cloud scheduled task with this repo, no connectors, the prompt below with `<page URL>` replaced by the URL from `reports/page.html`, running at 7:30, 10:30, 13:30, 16:30 and 19:30 your time (cron with your own time zone, so the times hold through clock changes, e.g. `CRON_TZ=America/Toronto 30 7,10,13,16,19 * * *`), and allowed tools exactly `Read`, `mcp__claude-artifacts__db_list`, `mcp__claude-artifacts__db_get`, `mcp__claude-artifacts__db_query`, `mcp__claude-artifacts__db_write` and `PushNotification`. Allowed tools only pre-approve, so the prompt limits it to them:

  ```text
  notify <page URL>: first read the notify rules in the comment above the Watching view in templates/page.html and follow only them, using only Read, the four db tools and PushNotification; if checks is empty or holds no alert not yet pushed, send nothing.
  ```

  The URL lives only in that task and in `reports/page.html`; never commit it, as this repo is public.

## Builds

- `.claude/settings.json` allows no Bash, git or gh, so during a build the builder's and Checker's Bash, git and gh calls come to you as permission prompts.
