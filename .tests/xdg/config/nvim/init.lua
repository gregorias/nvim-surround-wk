vim.pack.add({
	{
		src = "https://gitlab.com/HiPhish/yo-dawg.nvim.git",
		version = "master",
	},
	{
		src = "https://github.com/kylechui/nvim-surround",
		-- Pinned for reproducibility: "feat: add labels to surrounds (#449)".
		-- No release after v4.0.5 has labels yet. Keep in sync with
		-- scripts/install-neovim-plugin-deps.sh.
		version = "8b47db616ef658b8fc27e61db2896aa2f40134de",
	},
	{
		src = "https://github.com/folke/which-key.nvim.git",
		version = "main",
	},
})
vim.opt.runtimepath:append(".")
-- Initialize Luacov.
require("luacov")
local luacov_runner = require("luacov.runner")

-- Save Luacov stats manually, because Luacov'v hooks don't run properly under `nvim -l`.
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		luacov_runner.save_stats()
	end,
})
