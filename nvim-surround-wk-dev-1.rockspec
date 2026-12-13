rockspec_format = "3.0"
package = "nvim-surround-wk"
version = "dev-1"

source = {
	url = "git+https://github.com/gregorias/nvim-surround-wk",
}

description = {
	summary = "Which Key support for nvim-surround.",
	homepage = "https://github.com/gregorias/nvim-surround-wk",
	license = "GPL-3.0",
}

dependencies = {
	"lua >= 5.1",
}

test_dependencies = {
	"busted",
	"luacov",
}

build = {
	-- No module list: LuaRocks picks up every module in lua/, and lazy.nvim treats
	-- a builtin build without modules as a plain Lua plugin that needs no build.
	type = "builtin",
}
