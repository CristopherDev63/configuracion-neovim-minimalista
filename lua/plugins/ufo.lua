-- lua/plugins/ufo.lua
-- Plegado de código con nvim-ufo: columna de pliegues con iconos, resaltado
-- del bloque abierto al pasar el cursor y preview bajo demanda con `zp`.
--
-- MANUAL: nunca pliega solo. Al abrir un archivo todo queda desplegado
-- (foldlevelstart = 99) y solo se pliega cuando tú lo ordenas.
return {
	{
		"kevinhwang91/nvim-ufo",
		dependencies = { "kevinhwang91/promise-async" },
		event = "BufReadPost",
		main = "ufo",
		opts = {
			-- ufo usa sus propios proveedores (no nvim-treesitter#foldexpr):
			-- 'treesitter' con las queries folds.scm ya instaladas, e 'indent'
			-- como respaldo para filetypes sin parser.
			provider_selector = function(_, _, buftype)
				if buftype ~= "" then return "" end
				return { "treesitter", "indent" }
			end,
			-- Resaltar el pliegue abierto al pasar por encima (150 ms)
			open_fold_hl_timeout = 150,
			preview = {
				win_config = { border = "rounded", maxheight = 12 },
			},
		},
		config = function(_, opts)
			require("ufo").setup(opts)

			-- El proveedor de ufo necesita un foldlevel alto: con un valor bajo
			-- los folds se cierran solos al recalcular los rangos.
			vim.o.foldcolumn = "1"
			vim.o.foldlevel = 99
			vim.o.foldlevelstart = 99
			vim.o.foldenable = true

			-- zR / zM nativos de Vim cambian foldlevel (y romperían los folds de
			-- ufo): se remapean a las APIs que lo conservan.
			vim.keymap.set("n", "zR", require("ufo").openAllFolds)
			vim.keymap.set("n", "zM", require("ufo").closeAllFolds)
			-- zm con conteo (2zm = plegar hasta el nivel 2), igual que en Vim
			-- pero sin tocar foldlevel.
			vim.keymap.set("n", "zm", function()
				require("ufo").closeFoldsWith(vim.v.count > 0 and vim.v.count or 1)
			end)
			-- zp: preview del bloque plegado bajo el cursor (entra con <Tab>,
			-- se sale con q, se recorre con j/k, <CR> traza el código)
			vim.keymap.set("n", "zp", function()
				require("ufo").peekFoldedLinesUnderCursor()
			end, { desc = "Preview del pliegue bajo el cursor" })
		end,
	},
}
