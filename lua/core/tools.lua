-- lua/core/tools.lua
-- Menú de herramientas por nombre (:Tools o <leader><CR>).
-- Sirve para encontrar cosas que ya tienes sin recordar el atajo.
-- Cada entrada reenvía la tecla real, así que el menú nunca se
-- desincroniza: si cambias un keymap, solo actualizas la etiqueta.

local M = {}

-- { nombre legible, atajo real }
local tools = {
	{ "Formatear el archivo", "<C-J>" },
	{ "Formatear con el LSP", "<leader>f" },
	{ "Buscar atajos", "<leader>?" },
	{ "Buscar archivos", "<C-p>" },
	{ "Buscar y reemplazar en el proyecto", "<leader>ss" },
	{ "Buscar la palabra bajo el cursor", "<leader>sw" },
	{ "Panel de problemas", "<leader>xx" },
	{ "Problemas del buffer actual", "<leader>xw" },
	{ "Diff de git (sin commitear)", "<leader>gd" },
	{ "Historial de git", "<leader>gh" },
	{ "Terminal flotante", "<C-\\>" },
	{ "Explorador de archivos", "<leader>n" },
	{ "Ejecutar el archivo", "<leader>r" },
	{ "Ir a la carpeta padre (oil)", "-" },
	{ "Plegar/desplegar bloque (ufo)", "za" },
	{ "Plegar por nivel (ufo)", "zm" },
	{ "Cerrar todos los pliegues (ufo)", "zM" },
	{ "Abrir todos los pliegues (ufo)", "zR" },
	{ "Preview del pliegue bajo el cursor", "zp" },
	{ "Ayuda conceptual", "<leader>h" },
	{ "Zen mode", "<leader>z" },
	{ "Lag monitor", "<leader>Lm" },
}

-- Ancho fijo para alinear la columna de atajos
local function format_item(tool)
	return string.format("%-42s %s", tool[1], tool[2])
end

-- Traduce "<leader>gd" a la secuencia de teclas real
local function keys_for(lhs)
	lhs = lhs:gsub("<[lL]eader>", vim.g.mapleader or "\\")
	return vim.api.nvim_replace_termcodes(lhs, true, false, true)
end

local function run(tool)
	vim.schedule(function()
		vim.api.nvim_feedkeys(keys_for(tool[2]), "m", false)
	end)
end

local function pick(items, on_choice)
	local ok, snacks = pcall(require, "snacks")
	if ok and snacks.picker and snacks.picker.select then
		return snacks.picker.select(items, { prompt = "Herramientas", format_item = format_item }, on_choice)
	end
	vim.ui.select(items, {
		prompt = "Herramientas",
		format_item = function(item)
			return format_item(item)
		end,
	}, on_choice)
end

function M.open()
	pick(tools, function(item)
		if item then
			run(item)
		end
	end)
end

vim.api.nvim_create_user_command("Tools", function()
	M.open()
end, { desc = "Menú de herramientas por nombre" })

vim.keymap.set("n", "<leader><CR>", "<cmd>Tools<CR>", { desc = "🛠️ Menú de herramientas" })

return M
