# Ideas

- Implement custom mappings with Which Key.

## Neovim 0.12+ / `vim.pack` ergonomics

- Auto-setup from a `plugin/nvim-surround-wk.lua` file, as `:h lua-plugin`
  recommends, so `vim.pack.add()` alone is enough.
  `setup()` is now idempotent, so existing `config = true` users would not
  break.
  Defer the work (for example to `VimEnter` or the first surround) so that load
  order relative to nvim-surround and Which Key doesn't matter.
- Add `lua/nvim-surround-wk/health.lua` for `:checkhealth nvim-surround-wk`:
  check that nvim-surround and Which Key load, that nvim-surround is new enough
  to have built-in labels, and whether `setup()` has run.
- Add a `doc/nvim-surround-wk.txt` vimdoc so `:help nvim-surround-wk` works.

## Development

- Add CI (GitHub Actions) that runs `just test`, `just luacheck` and
  `just typecheck` on a Neovim version matrix (0.11, stable, nightly).
  The README claims 0.11+ support, but nothing tests it.
- Commit `.tests/xdg/config/nvim/nvim-pack-lock.json` so test dependencies are
  pinned and reproducible, and update it deliberately with `:packupdate`.
- `yo-dawg.nvim` is installed for tests but unused, since there are no e2e
  specs.
  Either add e2e specs that drive the real popup in a child Neovim (select a
  surround through Which Key and check the buffer) or drop the dependency.
- Replace the `wk-plugin-state` global module with state owned by the plugin
  module, so the shared mutable state is local.
