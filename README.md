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
- Daily check: in PowerShell, in this folder, register the task that runs `watch` every morning at 7:00, or as soon as the computer is on if it was off then. It runs only while you are signed in to Windows, and Chrome must be open:

  ```powershell
  $action   = New-ScheduledTaskAction -Execute powershell.exe -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$((Get-Location).Path)\scripts\watch.ps1`"" -WorkingDirectory (Get-Location).Path
  $trigger  = New-ScheduledTaskTrigger -Daily -At 7:00
  $settings = New-ScheduledTaskSettingsSet -StartWhenAvailable
  Register-ScheduledTask -TaskName "WindowShopper watch" -Action $action -Trigger $trigger -Settings $settings
  ```

  `scripts/watch.ps1` runs `claude --chrome -p "watch"` and prints one timed line per step in its window (opening a store, reading the page, saving), then the run's summary, so a long check doesn't look stuck.
- Then run `claude --chrome -p "watch"` once by hand in this folder. It must finish without asking for any permission: `.claude/settings.json` allows every tool it uses, the page's four `db` tools included, and sets `CLAUDE_CODE_ARTIFACT=1`, without which a run started by Task Scheduler has no `db` tools. If anything asks, the morning run would stop there. Run it from a plain PowerShell window, not an editor's terminal: an editor passes along settings that turn the `db` tools on and would hide a missing one. To test the task itself: `Start-ScheduledTask -TaskName "WindowShopper watch"`.
- Notifier: in Claude Code run `/schedule` and make a cloud scheduled task with this repo, no connectors, the prompt below with `<page URL>` replaced by the URL from `reports/page.html`, running at 7:30, 10:30, 13:30, 16:30 and 19:30 your time (cron with your own time zone, so the times hold through clock changes, e.g. `CRON_TZ=America/Toronto 30 7,10,13,16,19 * * *`), and allowed tools exactly `Read`, `mcp__claude-artifacts__db_list`, `mcp__claude-artifacts__db_get`, `mcp__claude-artifacts__db_query`, `mcp__claude-artifacts__db_write` and `PushNotification`. Allowed tools only pre-approve, so the prompt limits it to them:

  ```text
  notify <page URL>: first read the notify rules in the comment above the Watching view in templates/page.html and follow only them, using only Read, the four db tools and PushNotification; if checks is empty or holds no alert not yet pushed, send nothing.
  ```

  The URL lives only in that task and in `reports/page.html`; never commit it, as this repo is public.

## Builds

- `.claude/settings.json` allows no Bash, git or gh, so during a build the builder's and Checker's Bash, git and gh calls come to you as permission prompts.
