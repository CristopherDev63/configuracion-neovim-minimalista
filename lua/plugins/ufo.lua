-- lua/plugins/ufo.lua
-- Plegado de código con nvim-ufo: columna de pliegues con iconos, resaltado
-- del bloque abierto al pasar el cursor y preview bajo demanda con `zp`.
--
-- MANUAL: nunca pliega solo. Al abrir un archivo todo queda desplegado
-- (foldlevelstart = 99) y solo se pliega cuando tú lo ordenas.
-- PERSISTENCIA DE PLIEGUES POR ARCHIVO
-- Recuerda qué bloques dejaste plegados con `za` y los vuelve a plegar al
-- reabrir ese mismo archivo, sin pasos extra y sin coste al escribir.
--
-- Solo guarda las LÍNEAS DE INICIO de los pliegues cerrados
-- (`foldclosed(l) == l`). Guardar todas las líneas internas del pliegue no
-- sirve: al restaurar, un pliegue sobre una línea ya oculta lo reabre.
--
-- Escribir `loadview` o usar persistence.nvim NO es viable aquí: ufo recrea
-- los pliegues por su cuenta (FFI) y borra los manuales al restaurar.
local function state_path(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	if name == "" then return nil end
	local dir = vim.fn.stdpath("state") .. "/ufo-folds"
	vim.fn.mkdir(dir, "p")
	-- sha256 (no existe sha1 en Neovim): un archivo de estado por ruta.
	return dir .. "/" .. vim.fn.sha256(name)
end

local function setupFoldPersistence()
	-- Último estado escrito por bufnr, para no tocar disco si nada cambió.
	local last_saved = {}

	-- Inicios de los pliegues cerrados en la ventana actual, con el texto de
	-- esa línea. El texto sirve de validación al restaurar: si el archivo cambió
	-- y la línea ya no es la misma, se descarta ese pliegue en vez de plegar un
	-- bloque equivocado (y persistirlo).
	local function closed_starts()
		local winid = vim.api.nvim_get_current_win()
		local total = vim.api.nvim_buf_line_count(0)
		local list = {}
		vim.api.nvim_win_call(winid, function()
			for lnum = 1, total do
				if vim.fn.foldclosed(lnum) == lnum then
					list[#list + 1] = { lnum, vim.fn.getline(lnum) }
				end
			end
		end)
		return list
	end

	-- `allow_delete` es false al salir: en VimLeavePre los pliegues ya no son
	-- legibles de forma fiable, y sin este control se acababa borrando el
	-- estado que se acababa de guardar.
	local function save(allow_delete)
		local bufnr = vim.api.nvim_get_current_buf()
		local path = state_path(bufnr)
		if not path then return end

		local folds = closed_starts()
		-- Sin pliegues cerrados: si no había nada guardado, no se crea el archivo.
		if #folds == 0 and last_saved[bufnr] == nil then return end

		local payload = vim.json.encode({ folds = folds })
		if last_saved[bufnr] == payload then return end

		if #folds == 0 then
			if not allow_delete then return end
			vim.fn.delete(path)
			last_saved[bufnr] = nil
			return
		end

		vim.fn.writefile({ payload }, path)
		last_saved[bufnr] = payload
	end

	local function restore(bufnr, folds, attempt)
		-- `zc` (NO `za`): `za` es un toggle, así que un reintento volvería a
		-- abrir el pliegue que acabamos de cerrar. `zc` es idempotente.
		local winid = vim.api.nvim_get_current_win()
		if winid == nil or vim.api.nvim_win_get_buf(winid) ~= bufnr then return end

		vim.api.nvim_win_call(winid, function()
			for _, fold in ipairs(folds) do
				local lnum, text = fold[1], fold[2]
				-- El archivo pudo cambiar desde la última sesión: si el texto de
				-- la línea ya no coincide, ese pliegue se descarta en vez de
				-- plegar (y persistir) un bloque equivocado.
				if text == nil or vim.fn.getline(lnum) == text then
					-- pcall: si la línea ya no inicia un pliegue, `zc` no hace
					-- nada y no debe lanzar error.
					pcall(vim.cmd, ("normal! %dGzc"):format(lnum))
				end
			end
		end)

		local done = 0
		vim.api.nvim_win_call(winid, function()
			for _, fold in ipairs(folds) do
				local lnum, text = fold[1], fold[2]
				local valid = text == nil or vim.fn.getline(lnum) == text
				if valid and vim.fn.foldclosed(lnum) == lnum then done = done + 1 end
			end
		end)
		-- ufo crea los pliegues ~100 ms después de BufReadPost: reintentamos
		-- unas pocas veces mientras falten, y nos rendimos sin ruido.
		if done == #folds or attempt >= 6 then return end
		vim.defer_fn(function()
			if vim.api.nvim_buf_is_valid(bufnr) then restore(bufnr, folds, attempt + 1) end
		end, 50)
	end

	-- Guardar: solo al escribir y al salir, nunca en cada pulsación.
	local group = vim.api.nvim_create_augroup("UfoFoldPersistence", { clear = true })
	-- Al escribir: aquí sí se puede limpiar el estado si abriste todos los
	-- pliegues (zM / zR).
	vim.api.nvim_create_autocmd("BufWritePost", {
		group = group,
		pattern = "*",
		callback = function() save(true) end,
	})

	-- Al salir: solo escribir, nunca borrar.
	vim.api.nvim_create_autocmd("VimLeavePre", {
		group = group,
		pattern = "*",
		callback = function() save(false) end,
	})

	vim.api.nvim_create_autocmd("BufReadPost", {
		group = group,
		pattern = "*",
		callback = function(ev)
			local path = state_path(ev.buf)
			if not path or vim.fn.filereadable(path) == 0 then return end
			local ok, data = pcall(function()
				return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
			end)
			if not ok or type(data.folds) ~= "table" or #data.folds == 0 then return end
			-- Recordar el estado guardado: así no se reescribe al abrir.
			last_saved[ev.buf] = vim.json.encode(data)
			restore(ev.buf, data.folds, 1)
		end,
	})
end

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

		-- La persistencia se registra al arrancar (init), NO en config: el
		-- plugin es lazy con event = "BufReadPost", así que en config el primer
		-- BufReadPost de la sesión ya habría pasado y ese archivo no restauraría.
		init = function()
			setupFoldPersistence()
		end,
	},
}
