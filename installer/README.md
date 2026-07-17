# create-agentic-workspace (the installer)

The npm initializer for the [agentic-workspace](https://github.com/joelling/agentic-workspace)
framework. Published under two names from this one source:

| Command | Package | Mode |
|---|---|---|
| `npm create agentic-workspace my-project` | `create-agentic-workspace` | **degit** — copies the framework at a pinned tag, starts a fresh git repo of your own (no upstream remote) |
| `npm create @joelling/agentic-workspace my-project` | `@joelling/create-agentic-workspace` | **upstream** — clones the framework and keeps it as an `upstream` remote, so `git fetch upstream && git merge upstream/main` pulls framework updates |

Both then compose the `discovery` role (so `.claude/` and the `/setup` command exist),
write `.framework-version`, and print "open your agent here and run `/setup`". Every
decision that needs judgment — content repos, credentials, starting role — lives in the
in-agent `/setup` onboarding, not here. The initializer is deterministic and choice-free.

## Flags

Pass flags after `--` (npm eats bare flags): `npm create agentic-workspace my-project -- --ref main`

- `--upstream` / `--degit` — override the mode either way
- `--ref <tag-or-branch>` — framework version (default: `v<installer version>`, falling back to `main`)
- `--repo <owner/name>` — source repo (default `joelling/agentic-workspace`; useful for forks)
- `--force` — scaffold into a non-empty directory

## Requirements

Node ≥ 18, `git`, a POSIX shell, `tar`. Native Windows is refused (use WSL) — the
framework is POSIX `sh` + symlink composition.

## Versioning & publishing

The installer's semver **is** the framework tag it scaffolds: publishing `v0.1.0` of
these packages pins them to the framework tag `v0.1.0` (with a `main` fallback while a
tag doesn't exist yet). Publishing is automated by
`.github/workflows/publish-installer.yml` on every `v*` tag — it publishes
`create-agentic-workspace` first, then the `@joelling/create-agentic-workspace`
wrapper (which depends on it at the same version). Needs the `NPM_TOKEN` repo secret.

## Local testing (no npm, no network)

```sh
# build a tarball of the framework worktree and scaffold from it
git -C .. archive --prefix agentic-workspace-test/ -o /tmp/aw.tar.gz HEAD
AW_TARBALL=/tmp/aw.tar.gz node bin/create-agentic-workspace.js /tmp/aw-test

# upstream mode against the local repo
AW_GIT_URL="$(cd .. && pwd)" node bin/create-agentic-workspace.js /tmp/aw-test-up -- --upstream
```

`AW_TARBALL` / `AW_GIT_URL` are test escape hatches; end users never need them.
