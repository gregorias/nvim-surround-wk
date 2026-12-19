#!/usr/bin/env bash
# Installs development dependencies (Which Key and nvim-surround) into deps/.
# Having them in deps lets LuaLS/typechecking provide accurate type information.

set -o errexit

mkdir -p deps

if [ ! -d deps/which-key.nvim ]; then
  git clone --depth 1 https://github.com/folke/which-key.nvim deps/which-key.nvim
fi

# Keep in sync with the version in .tests/xdg/config/nvim/init.lua.
NVIM_SURROUND_COMMIT=8b47db616ef658b8fc27e61db2896aa2f40134de

if [ ! -d deps/nvim-surround ]; then
  git init --quiet deps/nvim-surround
  git -C deps/nvim-surround remote add origin https://github.com/kylechui/nvim-surround
fi
if [ "$(git -C deps/nvim-surround rev-parse HEAD 2>/dev/null)" != "${NVIM_SURROUND_COMMIT}" ]; then
  git -C deps/nvim-surround fetch --quiet --depth 1 origin "${NVIM_SURROUND_COMMIT}"
  git -C deps/nvim-surround checkout --quiet --detach FETCH_HEAD
fi
