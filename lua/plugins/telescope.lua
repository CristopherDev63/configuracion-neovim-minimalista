return {
	{
		"nvim-telescope/telescope.nvim",
		cmd = "Telescope", -- (Optimización Radical) Cargar solo al usar el comando
		keys = {
			{ "<C-p>", desc = "Buscar archivos" },
			{ "<leader>?", desc = "Buscar atajos" },
		},
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			require("telescope").setup({
				defaults = {
					vimgrep_arguments = {
						"rg",
						"--color=never",
						"--no-heading",
						"--with-filename",
						"--line-number",
						"--column",
						"--smart-case",
						"--max-columns=150", -- No procesar líneas muy largas
					},
				}
			})
			vim.keymap.set("n", "<C-p>", ":Telescope find_files<CR>", { desc = "Buscar archivos" })
			-- Índice de atajos generado en vivo: nunca queda desactualizado.
			vim.keymap.set("n", "<leader>?", ":Telescope keymaps<CR>", { desc = "Buscar atajos" })
		end,
	},
}
