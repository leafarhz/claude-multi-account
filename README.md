# Run two Claude Code accounts side-by-side (no more account flipping)

Ever hit this? You open one terminal and log Claude Code into your **work** account,
open another terminal and log into your **personal** account — and suddenly *both*
terminals are on the personal account. Log back into work, and now everything's on
work. Only one account can be "active" at a time, and it drags every terminal with it.

That breaks anything account-specific — most painfully **MCP connectors** (Atlassian/
Confluence/Jira, Slack, Gmail, etc.), which follow whichever account is currently
logged in. You end up re-authenticating constantly and getting "invalid account" / 404
errors from connectors that were fine five minutes ago.

**The fix is two lines.** Claude Code reads its login/config from a folder pointed to by
the `CLAUDE_CONFIG_DIR` environment variable (default: `~/.claude`). Give each account
its **own** config folder and each terminal keeps its **own** independent login — and its
own MCP connectors — with zero flipping.

---

## TL;DR

Add to your `~/.zshrc` (or `~/.bashrc`):

```bash
alias claude-work='CLAUDE_CONFIG_DIR="$HOME/.claude-work" claude'
alias claude-me='CLAUDE_CONFIG_DIR="$HOME/.claude-personal" claude'
```

Then:

```bash
source ~/.zshrc          # reload your shell config
claude-work              # first run: /login as your WORK account
# ...open a second terminal...
claude-me                # first run: /login as your PERSONAL account
```

**Golden rule:** always launch via `claude-work` / `claude-me`. **Never** plain `claude`
again — plain `claude` uses the shared default `~/.claude` folder and is the thing that
flips.

---

## Why this works (and the macOS gotcha)

- On **Linux / Windows**, credentials live in a file inside the config dir
  (`<config-dir>/.credentials.json`), so a different `CLAUDE_CONFIG_DIR` = a different
  credential file = fully isolated. Straightforward.
- On **macOS**, credentials live in the **system Keychain**, which is global to your
  user — so for a while the common wisdom was "you can't isolate accounts per terminal
  on a Mac." **That's now outdated:** current Claude Code namespaces the Keychain entry
  **per config directory** (you'll see multiple `Claude Code-credentials-<hash>` items in
  Keychain Access), so each `CLAUDE_CONFIG_DIR` gets its own login even on macOS.

Because the behavior differs by OS/version, **run the test below to confirm** before you
trust it for anything important (like a live demo).

---

## Setup (step by step)

1. **Add the aliases.** Run the helper, or paste the two lines above into `~/.zshrc`:
   ```bash
   ./setup.sh          # appends the aliases to your shell config (idempotent)
   ```
2. **Reload your shell:** `source ~/.zshrc` (or open a new terminal window).
3. **Start your work profile:** `claude-work` → it'll prompt a fresh `/login` (the folder
   is empty on first use) → sign in with your **work** account.
4. **Open a second terminal, start your personal profile:** `claude-me` → `/login` →
   **personal** account.

That's it. From now on, each alias remembers its own login.

---

## Verify it actually isolated (2-minute test)

1. Terminal A: `claude-work` → `/login` as **work**.
2. Terminal B (new window): `claude-me` → `/login` as **personal**.
3. Back in **Terminal A**, ask it: *"what account am I on?"*
   - ✅ **Still work** → isolation works. You're done — use the aliases forever.
   - ❌ **Flipped to personal** → your version/OS isn't isolating the login; see
     *Fallbacks* below.

Or run the included checker in each terminal:
```bash
./whoami-claude.sh      # prints which account that config dir is on
```

---

## Naming more than two accounts

Same pattern — one folder + one alias per account:

```bash
alias claude-clientA='CLAUDE_CONFIG_DIR="$HOME/.claude-clientA" claude'
alias claude-clientB='CLAUDE_CONFIG_DIR="$HOME/.claude-clientB" claude'
```

---

## Troubleshooting

- **"It still flipped."** Make sure you actually launched via the alias, not plain
  `claude`. Check with `alias | grep claude`. Also confirm the shell reloaded
  (`source ~/.zshrc`).
- **Alias not found in an already-open terminal.** Aliases only load when the shell
  reads its config — run `source ~/.zshrc` or open a new window.
- **MCP connectors still wrong.** Connectors are per-config-dir too: authorize the work
  connectors while running `claude-work`, and the personal ones under `claude-me`. They
  live in separate folders and won't bleed into each other.
- **Check which account a folder is on:** the active account email is in
  `<config-dir>/.claude.json` under `oauthAccount.emailAddress` (or run
  `./whoami-claude.sh`).

---

## Fallbacks (only if the test fails on your setup)

- **Separate macOS user account** — each OS user has its own Keychain, so a second login
  user gives you true isolation with no per-terminal tricks.
- **SSH into a second machine** — different machine = different Keychain. Cleanest data
  separation (e.g. keep personal usage entirely off a managed work laptop), but heavier,
  and check your employer's policy before enabling inbound SSH on work hardware.

---

## What this does NOT change

- Your actual Anthropic subscription/billing — this only separates *which account is
  logged in per terminal*, using folders you own. Nothing is shared or exposed.
- Only `~/.claude-*` config folders are involved; your projects, repos, and code are
  untouched.

---

_Made after losing an afternoon to "why does Confluence keep 404ing" 😅 — turned out to be
plain `claude` riding the wrong login. Two aliases fixed it for good._
