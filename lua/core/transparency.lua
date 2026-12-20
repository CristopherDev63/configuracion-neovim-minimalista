-- Utilidades para que la interfaz de Neovim se funda con el fondo
-- transparente de Alacritty (Kanagawa solo transparenta `Normal`).

local M = {}

--- Quita el fondo de un grupo de resaltado conservando texto y atributos.
---@param name string
function M.clear_bg(name)
	local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
	if vim.tbl_isempty(hl) then
		return
	end
	if hl.bg == nil and hl.ctermbg == nil then
		return
	end
	hl.bg = nil
	hl.ctermbg = nil
	-- `default = true` impide sobrescribir grupos ya definidos.
	hl.default = nil
	vim.api.nvim_set_hl(0, name, hl)
end

--- Quita el fondo de una lista explícita de grupos.
---@param names string[]
function M.clear(names)
	for _, name in ipairs(names) do
		M.clear_bg(name)
	end
end

--- Quita el fondo de todos los grupos cuyo nombre coincida con `pattern`.
---@param pattern string
---@param skip? string Patrón regex de grupos que se conservan
function M.clear_pattern(pattern, skip)
	local skip_re = skip and type(skip) == "string" and skip or nil
	for name in pairs(vim.api.nvim_get_hl(0, {})) do
		if name:match(pattern) and not (skip_re and name:match(skip_re)) then
			M.clear_bg(name)
		end
	end
end

--- Limpia ahora y después de cada ColorScheme (algunos plugins redefinen
--- sus grupos al cambiar de tema o al cargarse de forma perezosa).
---@param pattern string
---@param skip? string
function M.persist_pattern(pattern, skip)
	local function apply()
		M.clear_pattern(pattern, skip)
	end
	apply()
	vim.api.nvim_create_autocmd("ColorScheme", {
		callback = function()
			-- En diferido para ejecutarse después de los autocmds del plugin.
			vim.schedule(apply)
		end,
	})
end

return M
