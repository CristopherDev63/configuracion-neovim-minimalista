-- Configuración LSP
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		local opts = { buffer = args.buf, silent = true }

		vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
		vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)

		if client.supports_method("textDocument/hover") then
			vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
		end

		if client.supports_method("textDocument/formatting") then
			vim.keymap.set("n", "<leader>f", vim.lsp.buf.format, opts)
		end
	end,
})

-- Configuración específica para archivos PHP
vim.api.nvim_create_autocmd("FileType", {
	pattern = "php",
	callback = function()
		-- Configuración de indentación para PHP
		vim.opt_local.tabstop = 4
		vim.opt_local.shiftwidth = 4
		vim.opt_local.expandtab = true

		-- Atajos específicos para PHP (bajo <leader>l = Lenguaje,
		-- para no pisar <leader>db/dd del grupo Debug)
		vim.keymap.set("n", "<leader>lc", ":!php -l %<CR>", { buffer = true, desc = "PHP: Verificar sintaxis" })
		vim.keymap.set("n", "<leader>lp", ":!php -f %<CR>", { buffer = true, desc = "PHP: Ejecutar archivo" })
	end,
})

-- Configuración específica para HTML/CSS/JS
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "html", "css", "javascript", "typescript", "javascriptreact", "typescriptreact" },
	callback = function()
		vim.opt_local.tabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.expandtab = true
		vim.opt_local.smartindent = false
		vim.opt_local.cindent = false
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "html",
	callback = function()
		vim.opt_local.indentkeys:remove("<>>")
		vim.bo.indentexpr = ""
	end,
})

-- Configuración específica para archivos SQL
vim.api.nvim_create_autocmd("FileType", {
	pattern = "sql",
	callback = function()
		-- Configuración para SQL
		vim.opt_local.tabstop = 2
		vim.opt_local.shiftwidth = 2
		vim.opt_local.expandtab = true

		-- Atajo específico para SQL (bajo <leader>l = Lenguaje,
		-- para no pisar <leader>ds del grupo Debug)
		vim.keymap.set(
			"n",
			"<leader>ls",
			":!mysql -u root -p < %<CR>",
			{ buffer = true, desc = "SQL: Ejecutar consulta" }
		)
		end,
	})

-- Restaurar la última posición del cursor al abrir archivos
vim.api.nvim_create_autocmd("BufReadPost", {
	callback = function()
		local mark = vim.api.nvim_buf_get_mark(0, '"')
		local lcount = vim.api.nvim_buf_line_count(0)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

