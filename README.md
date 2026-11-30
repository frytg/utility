# Utility packages

[![JSR @frytg](https://jsr.io/badges/@frytg)](https://jsr.io/@frytg)
[![ci](https://github.com/frytg/utility/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/frytg/utility/actions/workflows/test.yml)
[![Linted with oxlint](https://img.shields.io/badge/Linted_with-oxlint-1A2C7A?style=flat&logo=oxc)](https://oxc.rs)

A collection of utilities for TypeScript and JavaScript.

The primary repository lives on [tangled.org](https://tangled.org/frytg.digital/utility), which gets synced to [github.com](https://github.com/frytg/utility).

It is tested against Bun, Deno, and Node.js runtimes. Published on [jsr.io (`@frytg`)](https://jsr.io/@frytg).

**Visibility:** Public repository. Use synthetic placeholders (`acme`, `example.com`, `<host>`) in docs and examples.
Exclude internal hostnames, private URLs, IP addresses, account IDs, and credentials.

## Setup

Tools are pinned in [`mise.toml`](./mise.toml). Install them, the dependencies, and the git hooks:

```bash
just install
just hooks-install
```

Run `just` to list all recipes. `just pre-push` runs the same checks as CI.

## Tools

- [`@frytg/check-required-env`](./check-required-env/README.md) - Check a required environment variable
- [`@frytg/crypto`](./crypto/README.md) - Crypto utilities (hash, hmac, etc.)
- [`@frytg/dates`](./dates/README.md) - Date utilities around Luxon
- [`@frytg/logger`](./logger/README.md) - Pre-configuredWinston logging wrapper

## Lint

Uses oxlint + oxfmt to check and format the code, and `deno check` for types.

```bash
just lint
just format-check
just typecheck
```

See [_Writing documentation_](https://jsr.io/docs/writing-docs) for details about writing JSDoc.

## Testing

This uses [`@cross/test`](https://jsr.io/@cross/test) and [`sinon`](https://sinonjs.org) to run the tests.

```bash
just test
```

Run the same tests on Bun and Node.js:

```bash
just test-bun
just test-node
```

## Publish

Locally check if everything is ok:

```bash
just publish-dry-run
```

Then once everything is pushed or merged on `main`, run the GitHub actions workflow to publish the packages to JSR
(see [_publishing packages_](https://jsr.io/docs/publishing-packages) for more details).

## Author

Created by [@frytg](https://github.com/frytg) / [frytg.digital](https://www.frytg.digital)

## License

[MIT](./LICENSE)
