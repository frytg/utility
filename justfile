# list all recipes
_default:
	@just --list

# install pinned tools and dependencies
[group('DEV-SETUP')]
install:
	mise install
	bun install
	deno install

# bump tool pins, dependencies, and action SHAs, then format
[group('DEV-SETUP')]
update:
	deno outdated --update --latest --recursive
	mise upgrade --bump -y --local
	mise lock
	bun update --latest
	pinact run --update --min-age 3
	just format
	-bun outdated

# install the git hooks (pre-commit, commit-msg, pre-push)
[group('DEV-SETUP')]
hooks-install:
	hk install

# lint the code base
[group('LOCAL')]
lint:
	bun x --no-install oxlint

# lint specific files (called by the pre-commit hook)
[group('LOCAL')]
lint-files *files:
	bun x --no-install oxlint {{ files }}

# write lint and formatting fixes
[group('LOCAL')]
format:
	bun x --no-install oxlint --fix
	bun x --no-install oxfmt

# format specific files (called by the pre-commit hook)
[group('LOCAL')]
format-files *files:
	bun x --no-install oxfmt {{ files }}

# fail when a file needs formatting
[group('LOCAL')]
format-check:
	bun x --no-install oxfmt --check

# check formatting of specific files (called by the hook check)
[group('LOCAL')]
format-check-files *files:
	bun x --no-install oxfmt --check {{ files }}

# type-check all workspaces
[group('LOCAL')]
typecheck:
	deno check

# run the tests on Deno in random order
[group('LOCAL')]
test *args:
	deno test --allow-sys --allow-env --clean --coverage --shuffle {{ args }}

# run the tests on Bun in random order
[group('LOCAL')]
test-bun *args:
	bun test --randomize {{ args }}

# run the tests on Node in random order
[group('LOCAL')]
test-node *args:
	bun x --no-install tsx --test --test-randomize {{ args }} '**/*.test.ts'

# check that all packages can be published to JSR
[group('LOCAL')]
publish-dry-run:
	deno publish --dry-run

# run the checks CI runs for a pull request
[group('LOCAL')]
pre-push: lint format-check typecheck test test-bun test-node

# run the logger micro-benchmark
[group('BENCH')]
bench-logger *args:
	deno run -A logger/benchmark.ts {{ args }}
