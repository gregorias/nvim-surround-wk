# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog][kac], and this project adheres to
[Semantic Versioning][semver].

## Unreleased

### Added

### Changed

### Deprecated

### Removed

### Fixed

### Security

### Chores

## 1.2.0 — 2026-12-19

### Added

- A `pkg.json` manifest for `vim.pack` (`:checkhealth vim.pack` checks the
  dependencies).

### Changed

### Deprecated

### Removed

### Fixed

- Calling `setup()` twice no longer makes insert-mode surrounds recurse forever.
- `teardown()` without a prior `setup()` no longer breaks nvim-surround.
- `teardown()` now actually hides the internal Which Key trigger.
- Surrounds bound to multibyte characters now show up in hints.

### Security

### Chores

- Migrated to a colocated Jujutsu repository.
- Decoupled checks from Git hooks: run them with `just check`, or with
  `jj check` to also lint the current commit message.
- Updated release scripts to Jujutsu.

## 1.1.1 — 2026-12-13

### Fixed

- Removed the unused dependency on Coop.

## 1.1.0 — 2026-10-17

### Fixed

- Fix spurious characters when wrapping the insert mode cursor.

## 1.0.0 — 2026-06-08

### Added

- Initial template structure for nvim-surround-wk.

[semver]: https://semver.org/spec/v2.0.0.html
[kac]: https://keepachangelog.com/en/1.1.0/
