local nvim_surround_wk = require("nvim-surround-wk")

describe("nvim-surround-wk", function()
	it("can be set up and torn down", function()
		require("nvim-surround").setup({})
		nvim_surround_wk.setup()
		nvim_surround_wk.teardown()
	end)

	it("falls back to default getchar in insert mode", function()
		require("nvim-surround").setup({})
		nvim_surround_wk.setup()
		local orig_fn_getcharstr = vim.fn.getcharstr
		local orig_get_mode = vim.api.nvim_get_mode
		vim.fn.getcharstr = function()
			return " "
		end
		vim.api.nvim_get_mode = function()
			return { mode = "i", blocking = false }
		end

		local char = require("nvim-surround.input").get_char()

		assert.are.same(" ", char)

		vim.api.nvim_get_mode = orig_get_mode
		vim.fn.getcharstr = orig_fn_getcharstr
		nvim_surround_wk.teardown()
	end)

	describe("get_hints", function()
		it("returns correct hints including formatted aliases", function()
			require("nvim-surround").setup({})
			local hints = nvim_surround_wk.get_hints(
				require("nvim-surround.config").get_opts().surrounds,
				require("nvim-surround.config").get_opts().aliases
			)
			assert.are.same({
				['"'] = '"..."',
				["'"] = "'...'",
				["("] = "( ... )",
				[")"] = "(...)",
				["<"] = "< ... >",
				[">"] = "<...>",
				["["] = "[ ... ]",
				["]"] = "[...]",
				["`"] = "`...`",
				["{"] = "{ ... }",
				["}"] = "{...}",
				B = "}",
				T = "<tag>...</tag>",
				a = ">",
				b = ")",
				f = "function(...)",
				i = "?...?",
				q = "\",',`",
				r = "]",
				s = "},],),>,\",',`",
				t = "<tag>...</tag>",
			}, hints)
		end)
	end)
end)
