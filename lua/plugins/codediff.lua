-- lua/plugins/codediff.lua — Diff estilo VS Code para revisar lo que edita opencode
-- :CodeDiff            → working tree (sin commitear) con explorer que se refresca solo
-- :CodeDiff --staged   → solo lo que está en el índice
-- :CodeDiff history    → historial de commits
-- Diffs live: los cambios que opencode escribe en disco aparecen sin recargar nada.
return {
	{
		"esmuellert/codediff.nvim",
		cmd = "CodeDiff",
		keys = {
			{ "<leader>gd", "<cmd>CodeDiff<cr>", desc = "Revisar cambios sin commitear (codediff)" },
			{ "<leader>gD", "<cmd>CodeDiff --staged<cr>", desc = "Revisar lo staged (codediff)" },
			{ "<leader>gh", "<cmd>CodeDiff history<cr>", desc = "Historial de commits (codediff)" },
		},
		opts = {
			diff = {
				layout = "side-by-side", -- "inline" para una sola columna estilo VS Code inline
				filler_text = "╱",
				disable_inlay_hints = true,
				compact = true, -- pliega el código sin cambios
			},
			explorer = {
				position = "left",
				width = 34,
				auto_refresh = true, -- clave: sigue al agente mientras escribe
				view_mode = "list",
			},
			keymaps = {
				view = {
					quit = "q",
					next_hunk = "]c",
					prev_hunk = "[c",
					next_file = "]f",
					prev_file = "[f",
					diff_get = "do",
					diff_put = "dp",
					stage_hunk = "<leader>gs",
					unstage_hunk = "<leader>gu",
					discard_hunk = "<leader>gr",
					toggle_layout = "t",
				},
			},
		},
	},
}
