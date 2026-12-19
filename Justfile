# List available recipes
default:
  @just --list

# Run all checks
check:
  @lefthook run check

# Run all formatters
format:
  @lefthook run format

# Initialize the repository:
# 1. Set up Jujutsu colocated repository and aliases.
# 2. Set up Luarocks and Lua test dependencies.
# 3. Enable Direnv.
[doc("Initialize the repository")]
init:
  if [ ! -d .jj ]; then \
    jj git init; \
  fi
  jj config set --repo 'revset-aliases."trunk()"' '"main@origin"'
  jj config set --repo 'aliases.check' '["util", "exec", "--", "sh", "-c", "\"$JJ_WORKSPACE_ROOT/scripts/check.sh\" \"$@\"", "check"]'
  jj config set --repo 'aliases.ship' '["util", "exec", "--", "sh", "-c", "\"$JJ_WORKSPACE_ROOT/scripts/ship.sh\" \"$@\"", "ship"]'
  luarocks init --lua-version 5.1 --lua-versions 5.1
  # Revert unnecessary changes.
  git restore .gitignore
  rm -f ./luarocks
  # Initialize LuaRocks
  luarocks build --only-deps --lua-version 5.1
  # Install test dependencies.
  # I couldn't figure out how to properly install them through Luarocks.
  # Even `luarocks test --prepare` doesn't install transitive deps.
  luarocks install busted
  luarocks install luacov
  luarocks install luacheck
  # Fix https://github.com/lunarmodules/luacov/issues/122
  cp -r lua_modules/lib/luarocks/rocks-5.1/luacov/*/src lua_modules/share/lua/5.1/luacov/reporter
  ./scripts/install-neovim-plugin-deps.sh
  direnv allow

# Remove installed test plugins and their lockfile
clean-test:
  rm -fr .tests/xdg/local
  rm -f  .tests/xdg/config/nvim/nvim-pack-lock.json

# Generate an HTML test coverage report from the last test run
generate-test-coverage-report:
  @luacov

# Check Lua formatting
check-lua:
  stylua --check lua tests

# Format Lua files
format-lua:
  stylua lua tests

# Lint Lua files
lint-lua:
  @luacheck .

# Lists tracked files only, so untracked notes don't fail the check.
[doc("Lint Markdown files")]
lint-markdown:
  jj file list -- 'glob:**/*.md' | xargs markdownlint

# Check Markdown links
check-links:
  lychee --accept "100..=103,200..=299,403,429,504" --root-dir=. DEV.md README.md IDEAS.md

# Check YAML formatting
check-yaml:
  jj file list -- 'glob:**/*.yml' 'glob:**/*.yaml' | xargs prettier -c

# Format YAML files
format-yaml:
  jj file list -- 'glob:**/*.yml' 'glob:**/*.yaml' | xargs prettier -w

# Run static type checking
typecheck:
  @bash scripts/typecheck.sh

# Run tests
test:
  @rm -f luacov.stats.out
  @busted

# Lint commit message using Jujutsu revision description
lint-commit-msg:
  jj log --no-graph -r "${JJ_COMMIT_ID:-@}" -T description | commitlint

alias lint-commit := lint-commit-msg

# Bump the version, commit, and tag it
bump:
  ./scripts/bump

# Push the current version and its tag
push-current-version:
  ./scripts/push-current-version
