local python = require("core.python")

-- Función para ejecutar código según el tipo de archivo (ahora con F9)
local function execute_code_based_on_filetype()
	local filetype = vim.bo.filetype
	local filename = vim.fn.expand("%")

	-- Guardar el archivo primero
	vim.cmd("write")

	if filetype == "python" or string.match(filename, "%.py$") then
		-- Usa el .venv del proyecto si existe (ver core/python.lua)
		vim.cmd("!" .. vim.fn.shellescape(python.python()) .. " " .. vim.fn.shellescape(filename))
	elseif filetype == "sh" or filetype == "bash" or string.match(filename, "%.sh$") then
		vim.cmd("!bash %")
	elseif filetype == "javascript" or string.match(filename, "%.js$") then
		vim.cmd("!node %")
	elseif filetype == "typescript" or string.match(filename, "%.ts$") then
		vim.cmd("!ts-node %")
	elseif filetype == "lua" or string.match(filename, "%.lua$") then
		vim.cmd("!lua %")
	elseif filetype == "php" or string.match(filename, "%.php$") then
		vim.cmd("!php %")
	else
		print("Tipo de archivo no soportado para ejecución: " .. filetype)
	end
end

-- Atajos de teclado
local keymap = vim.keymap

-- Variables globales (Ya definidas en options.lua, eliminando redundancia)
-- vim.g.mapleader = " "
-- vim.g.maplocalleader = " "

-- EJECUTAR CÓDIGO - Cambiado a F9 (Ctrl+C ahora es para debugging)
keymap.set("n", "<F9>", execute_code_based_on_filetype, { desc = "▶️ Ejecutar código según tipo de archivo" })

-- Atajos básicos
keymap.set("n", "<F2>", ":w<CR>", { desc = "💾 Guardar archivo" })
keymap.set("n", "<F3>", ":q<CR>", { desc = "❌ Cerrar ventana" })
keymap.set("n", "<F4>", ":wq<CR>", { desc = "💾❌ Guardar y salir" })

-- Navegación de buffers
keymap.set("n", "<Tab>", ":BufferLineCycleNext<CR>", { desc = "➡️ Siguiente buffer" })
keymap.set("n", "<M-Tab>", ":BufferLineCyclePrev<CR>", { desc = "⬅️ Buffer anterior" })
keymap.set("n", "<S-Tab>", ":BufferLineCyclePrev<CR>", { desc = "⬅️ Buffer anterior" })

-- Desactivar teclas problemáticas
keymap.set("n", "Q", "<nop>")
keymap.set("n", ".", "<nop>", { desc = "Desactivar repetir cambio (punto)" })
keymap.set("n", "<C-z>", "<nop>", { desc = "Evita suspender Neovim" })

-- Bloqueo de flechas de navegación
keymap.set("n", "<Up>", "<nop>", { desc = "Desactivar flecha arriba" })
keymap.set("n", "<Down>", "<nop>", { desc = "Desactivar flecha abajo" })
keymap.set("n", "<Left>", "<nop>", { desc = "Desactivar flecha izquierda" })
keymap.set("n", "<Right>", "<nop>", { desc = "Desactivar flecha derecha" })
keymap.set("i", "<Up>", "<nop>", { desc = "Desactivar flecha arriba" })
keymap.set("i", "<Down>", "<nop>", { desc = "Desactivar flecha abajo" })
keymap.set("i", "<Left>", "<nop>", { desc = "Desactivar flecha izquierda" })
keymap.set("i", "<Right>", "<nop>", { desc = "Desactivar flecha derecha" })

-- Atajo para formatear con Ctrl+J (conform.nvim, con fallback al LSP)
keymap.set("n", "<C-J>", function()
	local ok, conform = pcall(require, "conform")
	if not ok then
		vim.notify("conform.nvim no está disponible", vim.log.levels.WARN)
		return
	end
	conform.format({ async = true, lsp_format = "fallback" })
end, { desc = "🎨 Formatear código" })

-- Diagnosticar estado LSP
keymap.set("n", "<leader>ld", function()
	local clients = vim.lsp.get_clients()
	local bufnr = vim.api.nvim_get_current_buf()

	if #clients == 0 then
		print("⚠ No hay clientes LSP activos")
	else
		for _, client in ipairs(clients) do
			local attached = client.attached_buffers[bufnr] and "✓ Activo" or "⚠ Inactivo"
			print("LSP: " .. client.name .. " - " .. attached)
		end
	end
end, { desc = "🔍 Diagnosticar estado LSP" })

-- ========== SERVIDOR WEB PARA HTML (Chrome) ==========
-- Función para abrir archivo en Chrome
local function open_in_chrome()
	local file = vim.fn.expand("%:p")
	print("🌐 Abriendo archivo en Chrome...")

	if vim.fn.executable("google-chrome") == 1 then
		vim.fn.system("google-chrome '" .. file .. "' &")
	elseif vim.fn.executable("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome") == 1 then
		vim.fn.system("'/Applications/Google Chrome.app/Contents/MacOS/Google Chrome' '" .. file .. "' &")
	elseif vim.fn.executable("open") == 1 then -- macOS
		vim.fn.system("open -a 'Google Chrome' '" .. file .. "' 2>/dev/null || open '" .. file .. "'")
	else
		print("❌ Chrome no encontrado")
	end
end

-- MAPEOS DE SERVIDOR WEB
keymap.set("n", "<leader>wo", open_in_chrome, { desc = "🌐 Abrir en Chrome" })

-- Mapeos con F-keys
keymap.set("n", "<F7>", open_in_chrome, { desc = "🌐 Abrir en Chrome" })

-- Ejecutar archivo en terminal flotante (snacks.terminal: ya viene con opencode)
keymap.set("n", "<leader>r", function()
	local file = vim.fn.expand("%")
	local cmd = ""
	if file:match("%.py$") then
		-- Usa el .venv del proyecto si existe (ver core/python.lua)
		cmd = vim.fn.shellescape(python.python()) .. " " .. vim.fn.shellescape(file)
	elseif file:match("%.js$") then
		cmd = "node " .. file
	elseif file:match("%.sh$") then
		cmd = "bash " .. file
	else
		vim.notify("Tipo de archivo no soportado", vim.log.levels.WARN)
		return
	end
	require("snacks.terminal").open(cmd, { win = { position = "float" } })
end, { desc = "▶️ Ejecutar archivo en terminal" })

-- Terminal flotante (reemplaza a toggleterm)
keymap.set({ "n", "t" }, "<C-\\>", function()
	require("snacks.terminal").toggle(nil, { win = { position = "float" } })
end, { desc = "Terminal flotante" })