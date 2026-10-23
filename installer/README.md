# create-agentic-workspace (the installer)

One bin, two artifacts, and the mode follows the artifact — designed so the
[agentic-workspace](https://github.com/joelling/agentic-workspace) repo can stay **private**:

| Door | Artifact | Mode | Who it's for |
|---|---|---|---|
| `npx -y file:./create-agentic-workspace-<v>.tgz my-project` | **Snapshot .tgz** built by `scripts/package-installer` (framework bundled in `payload/`) | **bundled/degit** — extract the snapshot, fresh git repo of your own, no upstream, no network | Anyone you hand the file to — no GitHub or npm access needed |
| `npm create @joelling/agentic-workspace my-project` | **`@joelling/create-agentic-workspace`** on npm (public package, *no* framework inside) | **upstream** — `git clone` with the runner's own git credentials; framework kept as the `upstream` remote | Collaborators with read access to the (private) repo |

Both then compose the `discovery` role (so `.claude/` and the `/setup` command exist),
write `.framework-version` (the snapshot artifact stamps the exact `branch@sha` it was cut
from), and print "open your agent here and run `/setup`". Every decision that needs
judgment — content repos, credentials, starting role — lives in the in-agent `/setup`
onboarding, not here. The installer is deterministic and choice-free.

The npm package is public but harmless to publish: it contains only this bin, and cloning
still requires the user's own git access to the repo. The framework itself travels only in
the snapshot artifact or via an authenticated clone.

## Building the snapshot to pass around

```sh
scripts/package-installer            # snapshot HEAD → dist/create-agentic-workspace-<v>.tgz
scripts/package-installer v0.2.0     # …or snapshot a tag
```

(Or double-click `scripts/package-installer.command` on a Mac — it builds from HEAD and
opens `dist/`.) The payload is taken with `git archive`, so it contains **committed content
only** — `.env`, `product-context/`, `product-codebase/`, `.audit/` can never leak into an
artifact. A dirty working tree gets a loud note. The CI release workflow also attaches the
snapshot to every GitHub Release.

## Flags

Pass flags after `--` (npm eats bare flags): `npm create @joelling/agentic-workspace my-project -- --ref v0.2.0`

- `--upstream` / `--degit` — force the mode either way (otherwise the artifact decides)
- `--ref <tag-or-branch>` — framework version for clone/network mode
- `--repo <owner/name>` — source repo (default `joelling/agentic-workspace`; useful for forks)
- `--force` — scaffold into a non-empty directory

## Requirements

Node ≥ 18, `git`, a POSIX shell, `tar`. Native Windows is refused (use WSL) — the
framework is POSIX `sh` + symlink composition.

## Versioning & publishing

`.github/workflows/publish-installer.yml` runs on every `v*.*.*` tag: stamps the tag
version, builds the snapshot with `scripts/package-installer`, e2e-tests a scaffold from
it offline, publishes `@joelling/create-agentic-workspace` (needs the `NPM_TOKEN` repo
secret), and attaches the snapshot `.tgz` to the GitHub Release. Snapshot versions read
`<package-version>-snapshot.<sha>` and carry the exact framework ref in `awFramework`.

## Local testing (no npm, no network)

```sh
# the real thing — build a snapshot and scaffold from it
# (the file: prefix is required: a bare dist/… path parses as a GitHub owner/repo shorthand)
scripts/package-installer && npx --yes "file:./$(ls dist/create-agentic-workspace-*.tgz)" /tmp/aw-test

# raw-bin escape hatches
git archive --prefix x/ -o /tmp/aw.tar.gz HEAD
AW_TARBALL=/tmp/aw.tar.gz node installer/bin/create-agentic-workspace.js /tmp/aw-degit
AW_GIT_URL="$(pwd)" node installer/bin/create-agentic-workspace.js /tmp/aw-up -- --upstream
```

`AW_TARBALL` / `AW_GIT_URL` are test escape hatches; end users never need them.
