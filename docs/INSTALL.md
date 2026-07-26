# Install the agentic workspace — step by step (Mac)

A plain-English guide to go from nothing to a working workspace. Every command is
copy-paste, and every step tells you what you should see. No terminal experience needed.

> **Before you share this:** replace `https://agentic-workspace-one.vercel.app/latest.tgz` below with your real
> hosted URL (see [Share the framework](../README.md#share-the-framework-maintainers)), or
> tell the person which `.tgz` file to use (the **file** variant is noted at each step).

---

## 1 · Get the tools you need (one-time)

**Open Terminal.** Press `⌘ + Space`, type `Terminal`, press Return. The black window that
opens is where every command below goes.

Check each tool by pasting the "check" command. A version number = you have it. `command
not found` = run the "install" command, then check again.

| Tool | Check | If missing |
|---|---|---|
| **Homebrew** (the Mac "app store" for dev tools) | `brew --version` | Install from [brew.sh](https://brew.sh) (it asks for your Mac password — normal) |
| **Node** (runs the installer) | `node --version` | `brew install node` — need v18 or higher |
| **Git** (versions your files) | `git --version` | If macOS offers "command line developer tools", click **Install** |
| **Claude Code** (the AI agent) | open the app | Install from [claude.com/claude-code](https://claude.com/claude-code), sign in once |

That's everything. You do **not** need a GitHub account or an npm account to install.

---

## 2 · Create your workspace

Go to wherever you keep projects — for example your Documents folder:

```sh
cd ~/Documents
```

Then run the installer. Pick the line that matches how you were given it:

**A — you were given a link (most common):**

If the link opens a **web page**, that's the install page: click its **copy** button and paste
the command it gives you (that command always fetches the newest build). Otherwise paste this,
swapping in the link you were given:

```sh
npx -y https://agentic-workspace-one.vercel.app/latest.tgz my-project
```

**B — you were given a file** (e.g. `create-agentic-workspace-0.1.0.tgz` in Downloads):

```sh
npx -y "file:$HOME/Downloads/create-agentic-workspace-0.1.0.tgz" my-project
```

Two things that matter — copy the shape exactly:

- **Keep the `file:` prefix** in variant B (without it, some npm versions try to *run* the
  file and fail with "Permission denied").
- **No spaces in the project name.** `my-project` ✓ — `my project` ✗ (a space splits it into
  two things). If you want a space, quote it: `"my project"`.

You should see:

```
  mode:   bundled snapshot → fresh repo (no upstream)
  ✓ new git repo created with an initial commit
  ✓ 'discovery' role composed (.claude/ + CLAUDE.md ready)

Done! Your agentic workspace is ready at …
```

`npx` may ask `Ok to proceed? (y)` the first time — the `-y` already answers it, but if it
still asks, press `y`.

---

## 3 · Open it in Claude Code

**Open the folder the installer just made** — `my-project`, *not* the folder you were
standing in:

```sh
cd my-project
claude
```

(Or open the Claude Code app and choose the `my-project` folder.)

Two prompts on first open, both expected — say **yes**:

- **"Do you trust the files in this folder?"** → Yes.
- **A prompt about MCP servers / a warning that `GITHUB_TOKEN` isn't set** → that's fine.
  There are no credentials yet; the next step sets them up. `/setup` doesn't need them to run.

---

## 4 · Run /setup and follow along

In Claude Code, type:

```
/setup
```

An onboarding assistant takes over. It checks your machine, then asks a few questions and
**confirms before doing anything on your behalf** (like creating a repo or saving a file).
The three paths it offers:

- **greenfield** — creates two fresh repositories for your project's content (it walks you
  through GitHub sign-in and asks before creating anything).
- **link** — connect repositories you already have.
- **look** — skip content entirely; just pick a role and explore. **Good for a first run** —
  it needs no GitHub setup and creates nothing.

Follow its prompts. If it says a tool is missing, it tells you the exact command to fix it.

---

## 5 · You're done when…

`/setup` finishes with a green health check:

```
doctor: OK — all invariants hold
```

…and tells you your first move for the role you chose. That's it — you're set up.

---

## If something goes wrong

| What you see | Why | Fix |
|---|---|---|
| `zsh: no such file or directory: npx/Users/…` | Missing space after `npx` | Put a space: `npx -y …` |
| Path shows up **doubled** (`/Users/joel/Users/joel/…`) | You wrote `~` **and** `/Users/you/…` together — `~` already means your home | Use one or the other, not both |
| `Permission denied` naming the `.tgz` | The `file:` prefix was dropped (variant B) | Re-copy the command with `file:` included |
| `npm: command not found` | Node isn't installed | `brew install node`, then retry |
| A macOS permission window pops up | The OS, not an error | Approve it and re-run the command |
| **`/setup` isn't offered** in Claude Code | You opened the wrong folder, the workspace folder was moved/renamed after creating it, **or** onboarding already finished (`/setup` is composed out once it has nothing left to do, so it stops costing context every session) | Open Claude Code on the `my-project` folder itself. If you moved it, run `scripts/harness use discovery` inside it once, then reopen. Run `scripts/harness status` to see which case you're in — to get `/setup` back on a finished workspace: `HARNESS_WITH_SETUP=1 scripts/harness use <role>` |
| Anything else | — | Run `scripts/doctor` inside the workspace folder — its messages name the exact fix |

> **Golden rule:** if anything looks off, run `scripts/doctor` from inside your workspace
> folder. It's safe, read-only, and tells you what to do.

---

**Tip — a project name with no spaces saves you every path headache.** `client-acme`,
`lumo`, `my-workspace` — all good.
