# AGENTS.md

This is a StartOS service-package repository — it builds a `.s9pk` for StartOS.

Develop it inside a StartOS packaging workspace created by `start-cli s9pk init-workspace`,
which provides the packaging guide and agent context one level up. If you're reading this in a
bare clone with no workspace, the full guide is at <https://docs.start9.com/packaging>.

**Start every task at the recipe index** — `../start-technologies/projects/start-sdk/docs/src/recipes.md`
(or <https://docs.start9.com/packaging/recipes.html>). It maps an intent ("prompt the user to create
admin credentials", "expose a web UI") to the constructs, the reference pages, and a named production
package to copy. Find the recipe before you read this package's neighbours: a package you reach by
grepping may be non-conformant, and the recipe outranks it.

Freshly scaffolded? Work the
[New Package Checklist](../start-technologies/projects/start-sdk/docs/src/new-package-checklist.md)
(or <https://docs.start9.com/packaging/new-package-checklist.html>) from top to bottom. It is a
guide page, not a file in this repo — read it, don't copy it in.

Keep `README.md` (technical reference for an AI support or administering agent) and
`instructions.md` (end-user docs) in sync with your changes. This file restates neither:
whoever changes the package has both, so it carries only what they don't — repo mechanics,
a change that looks right and is not, where the next thing gets added, a naming trap, a
build or test invocation particular to this repo.

**Fix a defect you spot rather than reporting it** — you have the package open and the
context to be sure. File **a GitHub issue on this repo** only when the call isn't yours to
make: you can't pin the cause down, two defensible fixes exist, or it's too large to ride on
the work in hand. An open issue is a report, not a queue — implement one when you're asked
to or when it's labelled `Approved`, then close it with `Closes #<n>`.

Don't record work in the repo instead: no `TODO.md`, no `NOTES.md`, no `PLAN.md`. What you
verified, tried, and decided belongs in the commit message and the PR body.

## This repo

- **Upstream is a git submodule** — `git submodule update --init` before building. The Dockerfile builds from it plus Tor and Soroban from source, so a cold image build is slow.
- **The four daemons must keep sharing one `SubContainer` instance.** MariaDB, Soroban, the API under pm2, and nginx talk to each other over `127.0.0.1`; splitting them breaks every internal connection.
- **Pass settings to Dojo as `S9_*` variables, never under upstream's names.** `assets/config.env` sources upstream's `docker/my-dojo/.env` first and then maps `S9_*` onto `NODE_API_KEY`, `BITCOIND_IP` and the rest, so an upstream name set from `main.ts` is clobbered.
- **A setting for MariaDB, Soroban or nginx goes into that daemon's narrowed env too.** `main.ts` hands only the backend (and the health checks) the full `S9_*` set; `dbEnv`, `sorobanEnv` and `networkEnv` carry just what each other entrypoint reads, and `soroban-entrypoint.sh` re-launches Soroban with an allowlist (`SOROBAN_*` plus two names). A variable added only to `env` never reaches them, silently.
- **Keep both maintenance-tool builds.** Upstream bakes the admin app's API prefix in from `COMMON_BTC_NETWORK` at build time, so the `Dockerfile` builds it for testnet and mainnet and `backend-entrypoint.sh` links one to `dist/static/admin`. Building it once serves an admin app that calls the wrong API prefix on the other network.
- **Never give the three secrets a generated default in the file model.** A `.catch()` default is evaluated per process and never written back, so every restart would change the user's pairing code; `init/seedSecrets.ts` mints and persists them.
