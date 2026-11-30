# @frytg/utility monorepo

A Deno workspace of `@frytg/*` utility packages published to [JSR](https://jsr.io/@frytg). The primary remote is [Tangled](https://tangled.org/frytg.digital/utility); GitHub is a mirror driven by a Spindle workflow. Code is tested on Bun, Deno, and Node 24 / 26 across Linux and macOS. License is MIT (Daniel Freytag).

## AI agents: never auto-commit

AI agents MUST NEVER automatically commit to git. Do not run `git commit`, `git push`, `git tag`, `gh pr create`, or any other command that mutates repo history or opens a PR without explicit confirmation in the current conversation. Stage nothing, push nothing, open nothing — the agent's job ends at the diff. Wait for the user to say so.

This rule applies even when the change looks safe, the tests pass, and the commit message is already drafted. It's about who triggers the action, not whether the action is correct.

## Layout

- Root `deno.jsonc` declares four workspaces: `./check-required-env`, `./crypto`, `./dates`, `./logger`.
- Each workspace ships its own `deno.jsonc` with `name`, `version`, `exports`, `imports`, and `publish.exclude`. Tests (`*.test.ts`) are always excluded from publish; `logger` also excludes `benchmark.ts`.
- Lockfiles (`deno.lock`, `bun.lock`, `mise.lock`) are committed and reviewed. Only `just update` rewrites pins and lockfiles.

## Tooling

- **Toolchain:** mise (`mise.toml`) pins exact versions of node, deno, bun, just, hk, pkl, gitleaks, and pinact, with a 3-day release cooldown. `mise install` installs them locally, `jdx/mise-action` on GitHub, and a checksum-verified mise tarball on Tangled. CI installs in locked mode, so a version missing from `mise.lock` fails the job.
- **Linter / formatter:** oxlint + oxfmt. Driven by `just lint` and `just format`; config in `.oxlintrc.json` + `.oxfmtrc.json`. Tabs, single quotes, 120 cols, es5 trailing commas, no semicolons. Lint errors fail the run.
- **Task runner:** `just` (`justfile`). Run `just` for the recipe list.
- **Node packages:** `bun install` reads `package.json` + `bun.lock` and writes `node_modules`. `bunfig.toml` sets the registry mirror, the 3-day cooldown, exact saves, and the `@jsr` scope.
- **Deno:** `deno install`, `deno check`, `deno test`, and `deno publish`.
- **Git hooks:** hk (`hk.pkl`), installed with `just hooks-install`. `pre-commit` formats and lints staged files and runs gitleaks, `commit-msg` checks Conventional Commits, `pre-push` runs `just pre-push`.
- **Test framework:** `@cross/test` + `@std/assert` + `sinon`. Tests are runtime-agnostic — no `bun:test`, `node:test`, or Jest globals. Stub `process` / `os` with `sinon` instead of importing `bun:test` mocks.

## Daily commands

- `just install` — install pinned tools and dependencies.
- `just lint` / `just format-check` / `just typecheck` — oxlint, oxfmt check, `deno check`.
- `just format` — `oxlint --fix`, then `oxfmt`.
- `just test` / `just test-bun` / `just test-node` — the tests on Deno, Bun, and Node, in random order.
- `just pre-push` — all of the above, the same checks CI runs.
- `just update` — bump deno and bun dependencies, mise pins, and GitHub Action SHAs (`pinact`), then format.
- `just publish-dry-run` — preview a JSR release locally before cutting.
- `just bench-logger` — run the logger micro-bench.

## Code style

- TypeScript strict: `strict`, `exactOptionalPropertyTypes`, `useUnknownInCatchVariables`, `noImplicitOverride`, `noUncheckedIndexedAccess` (root `deno.jsonc`).
- Arrow functions over `function` declarations (`export const foo = () => {}`); `function` only when hoisting is required.
- Use the `node:` import scheme (`import os from 'node:os'`, `import { createHash } from 'node:crypto'`).
- JSDoc with `@module`, `@example`, `@param`, `@returns` on every exported function. Tests and modules go through JSR's doc renderer — write docs that survive triple-backtick rendering.
- File naming: `kebab-case.ts`; tests sit next to source as `*.test.ts`.
- Keep modules portable across Bun / Deno / Node. Avoid runtime-specific globals in library code; `Bun` and `Deno` are listed as oxlint globals but only at the edges (env detection, optional integrations).
- No drive-by refactors, magic numbers, or commented-out code in a diff. Bug fixes ship with a regression test.

## Publishing

- Tangled is the source of truth. Push a branch there; the `.tangled/workflows/github-mirror.yml` Spindle mirrors `main` to `git@github.com:frytg/utility.git` using the `GITHUB_DEPLOY_KEY` secret on Tangled.
- GitHub Actions on the mirror: `test.yml` runs on every push (lint, Deno / Bun / Node matrices on Linux and macOS, publish dry-run); `publish.yml` runs on `release.published`, checks format, types, and tests, then pushes to JSR with OIDC.
- Release flow: bump the package version in the workspace's `deno.jsonc#version`, refresh its `CHANGELOG.md`, merge to `main`, then publish a GitHub release on the mirror repo. `publish.yml` handles the JSR push.
- Never run `deno publish` from a local machine — let CI do it. Use `just publish-dry-run` locally to verify.

## CI branches

- GitHub Actions (`test.yml`) trigger on `push` to `main`, `dev/*`, `chore/*`, `feature/*` and on `pull_request` to `main`.
- Tangled Spindles run on `push` to any branch and on `pull_request` to `main`: `.tangled/workflows/lint.yml` (`just lint`, `just format-check`) and `.tangled/workflows/test.yml` (`just typecheck`, `just test`) run in parallel on almalinux10 microvms, because Deno ships no musl build. On `main`, `.tangled/workflows/github-mirror.yml` mirrors to GitHub.
- Match the branch prefix to the kind of work. PRs target `main`.

## Conventions

- Conventional Commits: `feat:`, `fix:`, `chore:`, `refactor:`, `docs:`, `test:`, `build:`, `ci:`. One logical change per commit and per PR. PR description covers what changed, why, how to test, follow-ups.
- No amending or force-pushing shared history without coordination.
- No Dependabot: PRs merged on the GitHub mirror would be overwritten by the next mirror push. `just update` bumps dependencies, tool pins, and action SHAs.
- Never commit plaintext secrets. The repo has no integration secrets of its own — env files at the consumer end are encrypted with sops per the dotfiles global.

## Composition with global AGENTS.md

The dotfiles-level `AGENTS.md` is the baseline. This file overrides only where this repo genuinely differs: Tangled → GitHub → JSR publishing flow; cross-runtime test discipline; the Deno workspace layout. Everything else — secret handling, commit style, package-manager preference, JSDoc habits, language defaults — inherits unchanged.
