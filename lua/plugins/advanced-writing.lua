-- Funciones de Escritura Avanzada: Multi-cursor, Quick Fix, Code Actions, etc.
return {
	-- CODE ACTIONS & QUICK FIX - Acciones de código inteligentes
	{
		"weilbith/nvim-code-action-menu",
		cmd = "CodeActionMenu",
		keys = {
			{ "<leader>ca", "<cmd>CodeActionMenu<cr>", desc = "Code Action Menu" },
		},
		config = function()
			vim.g.code_action_menu_window_border = "single"
			vim.g.code_action_menu_show_details = true
			vim.g.code_action_menu_show_diff = true
		end,
	},

	-- NOTA: trouble.nvim se configura en plugins/trouble.lua (API v3).
	-- Aquí había un spec duplicado con la API vieja (TroubleToggle), que ya
	-- no existe y rompía los atajos.

	-- AUTO-PAIRS - Cierre automático de paréntesis, llaves, etc.
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		opts = {
			check_ts = false,
			ts_config = {
				lua = { "string", "source" },
				javascript = { "string", "template_string" },
				java = false,
			},
			disable_filetype = { "TelescopePrompt", "spectre_panel" },
			fast_wrap = {
				map = "<M-e>",
				chars = { "{", "[", "(", '"', "'" },
				pattern = string.gsub([[ [%'%"%)%>%]%)%}%,] ]], "%s+", ""),
				offset = 0,
				end_key = "$",
				keys = "qwertyuiopzxcvbnmasdfghjkl",
				check_comma = true,
				highlight = "PmenuSel",
				highlight_grey = "LineNr",
			},
		},
		config = function(_, opts)
			require("nvim-autopairs").setup(opts)
		end,
	},

	-- SURROUND - Agregar/quitar comillas, paréntesis, etc.
	{
		"kylechui/nvim-surround",
		version = "*",
		event = "VeryLazy",
		config = function()
			require("nvim-surround").setup()
		end,
	},

	-- COMMENT - Comentarios inteligentes
	{
		"numToStr/Comment.nvim",
		keys = {
			{ "gcc", desc = "Comment toggle current line" },
			{ "gc", desc = "Comment toggle linewise", mode = { "n", "o" } },
			{ "gc", desc = "Comment toggle linewise", mode = "x" },
			{ "gbc", desc = "Comment toggle current block" },
			{ "gb", desc = "Comment toggle blockwise", mode = { "n", "o" } },
			{ "gb", desc = "Comment toggle blockwise", mode = "x" },
		},
		opts = {
			padding = true,
			sticky = true,
			ignore = nil,
			toggler = {
				line = "gcc",
				block = "gbc",
			},
			opleader = {
				line = "gc",
				block = "gb",
			},
			extra = {
				above = "gcO",
				below = "gco",
				eol = "gcA",
			},
			mappings = {
				basic = true,
				extra = true,
			},
			pre_hook = nil,
			post_hook = nil,
		},
	},

	-- EMMET - Expansión HTML/CSS rápida
	{
		"mattn/emmet-vim",
		ft = { "html", "css", "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte", "xml", "svg" },
		config = function()
			vim.g.user_emmet_leader_key = "<C-e>"
			vim.g.user_emmet_install_global = 0
			vim.g.user_emmet_settings = {
				javascript = {
					extends = "jsx",
				},
				typescript = {
					extends = "tsx",
				},
			}
		end,
	},
}