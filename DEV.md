# 🛠️ Developer documentation

This is a documentation file for developers.

## Dev environment setup

This project requires the following tools:

- [bump-my-version]
- [Commitlint]
- [fd]
- [Gum]
- [Jujutsu]
- [Just]
- [Lefthook]
- [LuaRocks]
- [Lychee]
- [markdownlint-cli]
- [Prettier]
- [Stylua]

Run the initialization script:

```shell
just init
```

It sets up a colocated Jujutsu repository with the `jj check` and `jj ship`
aliases.

## Ops

### Checks

Jujutsu doesn’t run Git hooks, so checks run on demand:

- `just check` runs all checks on the working copy.
- `jj check` runs all checks on the working copy and commitlint on the current
  change (`@`, or `@-` if `@` is empty and has no description).
- `jj ship` runs `jj check` and then pushes.
- `just format` formats Lua and YAML files.

### Testing

To generate and open a test coverage report:

```shell
rm luacov.stats.out && just test && just generate-test-coverage-report && open luacov.report.html
```

### Version release & distribution

1. Cut off a version in `CHANGELOG.md` by moving the content of “Unreleased” to
   “TBR — \<date\>”. Commit with `chore: cut off changelog`.
1. Bump the version with a commit & tag:
   `just bump`.
   It only works on an empty working copy (`jj new`), so it never mixes in
   other work.
1. Release the version commit & tag:
   `just push-current-version`.

## Test setup

This section explains how the testing harness works.
The whole setup uses Busted as the test runner and DSL for tests.

`busted` is configured by `.busted`.
It effectively launches `tests/nvim-shim BUSTED_RUNNER`.

`nvim-shim` sets up and exports configuration variables that isolate Neovim’s
configuration to one in `.tests/xdg`.
It also uses `tests/init.lua` for the setup.

Within that Neovim/Lua environment `BUSTED_RUNNER` runs `*_spec.lua` scripts.

Some spec files go a bit further and launch a remote-controlled Neovim to run
test code in isolation.
That remote-controlled Neovim inherits the config variables.
Assertions are still done in the `nvim-shim` environment though.

```mermaid
graph TD
    User["User / CI"] -- "Executes" --> Busted["Busted (.busted)"]
    Busted -- "Invokes" --> NvimShim["tests/nvim-shim"]

    subgraph Isolation["Neovim Test Environment"]
        NvimShim -- "Sets" --> XDG["XDG_* Env Vars"]
        NvimShim -- "Loads" --> InitLua["$XDG_CONFIG_HOME/nvim/init.lua"]
        NvimShim -- "Launches" --> BustedProcess["Busted Runner"]
        BustedProcess -- "Runs" --> E2eSpecFiles["*_e2e_spec.lua"]
        E2eSpecFiles -- "Spawns" --> RemoteNvim["Remote Neovim"]

        BustedProcess -- "Runs" --> SpecFiles["*_spec.lua"]
        XDG -- "Redirects to" --> TestXDG[".tests/xdg"]
        RemoteNvim -- "Inherits" --> XDG

        subgraph Remote["Remote Neovim Test Environment"]
            RemoteNvim -- "Executes" --> IsolatedCode["Isolated Test Code"]
        end

        RemoteNvim -- "Loads" --> InitLua["$XDG_CONFIG_HOME/nvim/init.lua"]

        SpecFiles -- "Validates" --> Assertions["Assertions & Results"]
        E2eSpecFiles -- "Validates" --> Assertions["Assertions & Results"]
    end
```

### Coverage

We initialize Luacov in Neovim’s init.lua.
Initializing Luacov in the most outer layer, Busted, didn’t work — Luacov wasn’t
accurately capturing tested code.

## Architecture

```mermaid
---
title: nvim-surround-wk module structure
---
graph TD
  main[nvim-surround-wk.lua]

  subgraph "nvim-surround-wk/"
    wk-plugin[wk-plugin.lua]
    wk-plugin-state[wk-plugin-state.lua]
  end

  subgraph "External Dependencies"
    nvim-surround["nvim-surround (config)"]
    which-key["which-key"]
  end

  main --> wk-plugin
  main --> wk-plugin-state
  main --> nvim-surround
  main --> which-key

  wk-plugin --> wk-plugin-state
  wk-plugin --> which-key
```

### Module Breakdown

- **Entry point**:
  `nvim-surround-wk.lua` initializes and tears down the plugin, and acts as the
  monkey-patch layer over `nvim-surround`'s character input.
- **wk-plugin.lua**:
  Implements the custom Which Key plugin logic to present the available surround
  actions.
- **wk-plugin-state.lua**:
  Holds global state for the Which Key plugin popup integration, such as key
  definitions and hints.

## ADRs

### Using LuaRocks

I set up this plugin as a Lua package using LuaRocks.
Neovim plugins are effectively Lua packages that just use Neovim as the
intepreter.
Using LuaRocks lets me easily install and use Busted or LuaCov for tests.

### As a separate plugin

This functionality is not in Nvim-surround itself, because
[the author themself wished so](https://github.com/kylechui/nvim-surround/pull/447#issuecomment-4639252305).

[bump-my-version]: https://github.com/callowayproject/bump-my-version
[Commitlint]: https://github.com/conventional-changelog/commitlint
[fd]: https://github.com/sharkdp/fd
[Gum]: https://github.com/charmbracelet/gum
[Jujutsu]: https://github.com/jj-vcs/jj
[Just]: https://just.systems/
[Lefthook]: https://github.com/evilmartians/lefthook
[LuaRocks]: https://luarocks.org/
[Lychee]: https://github.com/lycheeverse/lychee
[markdownlint-cli]: https://github.com/igorshubovych/markdownlint-cli
[Prettier]: https://prettier.io/
[Stylua]: https://github.com/JohnnyMorganz/StyLua
