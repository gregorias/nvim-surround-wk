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

	it("is idempotent when set up twice", function()
		require("nvim-surround").setup({})
		local orig_ns_get_char = require("nvim-surround.input").get_char
		nvim_surround_wk.setup()
		nvim_surround_wk.setup()
		local orig_fn_getcharstr = vim.fn.getcharstr
		local orig_get_mode = vim.api.nvim_get_mode
		vim.fn.getcharstr = function()
			return "x"
		end
		vim.api.nvim_get_mode = function()
			return { mode = "i", blocking = false }
		end

		-- A second setup must not save the patched get_char as the original,
		-- which would make this call recurse forever.
		local char = require("nvim-surround.input").get_char()

		vim.api.nvim_get_mode = orig_get_mode
		vim.fn.getcharstr = orig_fn_getcharstr
		nvim_surround_wk.teardown()
		assert.are.same("x", char)
		assert.are.same(orig_ns_get_char, require("nvim-surround.input").get_char)
	end)

	it("leaves nvim-surround intact on teardown without setup", function()
		local orig_ns_get_char = require("nvim-surround.input").get_char
		nvim_surround_wk.teardown()
		assert.are.same(orig_ns_get_char, require("nvim-surround.input").get_char)
	end)

	describe("get_hints", function()
		it("keeps multibyte characters and drops invalid_key_behavior", function()
			local hints = nvim_surround_wk.get_hints({
				["ö"] = { label = "ö…ö" },
				invalid_key_behavior = {},
			}, {})
			assert.are.same({ ["ö"] = "ö…ö" }, hints)
		end)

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
