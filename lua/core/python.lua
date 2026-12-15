-- lua/core/python.lua
-- Resuelve el Python del proyecto (.venv) para ejecutar y formatear.
-- No hay conexión con uv más allá del nombre: uv crea `.venv` por defecto,
-- y eso es lo que buscamos (también sirve para cualquier venv estándar).

local M = {}

-- Punto de partida: la carpeta del archivo actual (o el cwd si no hay archivo)
local function start_dir()
	local name = vim.api.nvim_buf_get_name(0)
	if name ~= "" then
		return vim.fs.dirname(name)
	end
	return vim.uv.cwd()
end

-- Carpeta del venv más cercano: .venv hacia arriba, o VIRTUAL_ENV activo.
-- Si se pasa `dir`, busca desde esa carpeta en vez del buffer actual.
function M.venv_dir(dir)
	local found = vim.fs.find(".venv", { path = dir or start_dir(), upward = true, type = "directory" })[1]
	if found then
		return found
	end
	if vim.env.VIRTUAL_ENV and vim.uv.fs_stat(vim.env.VIRTUAL_ENV) then
		return vim.env.VIRTUAL_ENV
	end
end

-- Intérprete del venv, o nil si no hay ninguno.
-- Si se pasa `dir`, busca desde esa carpeta en vez del buffer actual.
function M.interpreter(dir)
	local venv = M.venv_dir(dir)
	if not venv then
		return nil
	end
	for _, rel in ipairs({ "bin/python", "bin/python3", "Scripts/python.exe" }) do
		local path = venv .. "/" .. rel
		if vim.uv.fs_stat(path) then
			return path
		end
	end
end

-- Comando de Python: el del venv si existe, si no el del PATH
function M.python()
	return M.interpreter() or "python3"
end

-- Ejecutable de una herramienta (ruff, black...): primero en el venv
function M.tool(name)
	local py = M.interpreter()
	if py then
		local bin = vim.fs.dirname(py) .. "/" .. name
		if vim.uv.fs_stat(bin) then
			return bin
		end
	end
	return name
end

return M
