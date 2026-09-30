-- core/codeium.lua — Interruptor de Codeium (Windsurf) con estado persistente
-- El estado se guarda en stdpath("state") para recordar la preferencia
-- aunque cierres Neovim. Se carga al inicio para que el interruptor
-- esté disponible aunque el plugin siga sin cargarse.

local M = {}

local state_file = vim.fn.stdpath("state") .. "/codeium.state"

local function read_state()
	-- Sin archivo previo se asume activado
	if not (vim.uv or vim.loop).fs_stat(state_file) then return true end
	local line = vim.fn.readfile(state_file)[1]
	return line ~= "off"
end

local function write_state(enabled)
	vim.fn.mkdir(vim.fn.stdpath("state"), "p")
	vim.fn.writefile({ enabled and "on" or "off" }, state_file)
end

--- Estado guardado (no necesita que el plugin esté cargado)
---@return boolean
function M.is_enabled()
	return read_state()
end

--- Activa o desactiva Codeium y recuerda el estado para la próxima sesión
---@param enabled boolean
---@return boolean enabled
function M.set_enabled(enabled)
	enabled = not not enabled
	write_state(enabled)

	if package.loaded["codeium"] then
		local codeium = require("codeium")
		if enabled then
			codeium.enable()
		else
			codeium.disable()
		end
	else
		-- El plugin se sincroniza solo al cargarse (ver plugins/codeium.lua)
		vim.notify(
			string.format("Codeium %s", enabled and "activado" or "desactivado"),
			vim.log.levels.INFO,
			{ title = "Codeium" }
		)
	end

	return enabled
end

--- Alterna el estado de Codeium
---@return boolean enabled
function M.toggle()
	return M.set_enabled(not read_state())
end

-- :CodeiumToggle — activar/desactivar Codeium
vim.api.nvim_create_user_command("CodeiumToggle", function()
	M.toggle()
end, { desc = "Codeium: activar/desactivar" })

-- :CodeiumAuth — iniciar sesión (carga el plugin si hace falta)
vim.api.nvim_create_user_command("CodeiumAuth", function()
	require("lazy").load({ plugins = { "windsurf.nvim" } })
	require("codeium.api").authenticate()
end, { desc = "Codeium: iniciar sesión" })

-- <leader>iw — activar/desactivar Codeium
vim.keymap.set("n", "<leader>iw", function()
	M.toggle()
end, { desc = "Codeium: activar/desactivar" })

return M
