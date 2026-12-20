-- lua/plugins/snacks.lua
-- snacks.nvim: terminal flotante (<C-\>, <leader>r), selector de :Tools
-- y entrada de texto. Antes venía como dependencia de opencode.nvim.
return {
	{
		"folke/snacks.nvim",
		event = "VeryLazy",
		opts = {
			input = { enabled = true },
			picker = { enabled = true },
		},
	},
}
