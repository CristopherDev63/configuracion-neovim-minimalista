-- plugins/opencode.lua — Integración con OpenCode (nickjvandyke/opencode.nvim)
-- <C-a> preguntar · <C-x> acciones · go/goo mandar rango/línea · <C-.> terminal
-- <leader>od diff de la edición de OpenCode

local opencode_cmd = "opencode"

-- Terminal del servidor: panel derecho y sin entrar al abrirlo
local terminal_opts = {
	win = {
		position = "right",
		enter = false,
	},
}

-- Refresco y diff sin depender de git ni de que opencode esté abierto en este Neovim:
-- se vigila el mtime de los archivos abiertos y, cuando cualquiera los reescribe
-- (opencode en otra terminal, un script, un formateador), se guarda la versión
-- anterior para poder diffearla y aplicar hunk por hunk.
-- core/options.lua ya ejecuta checktime, de modo que el buffer se actualiza solo.
vim.o.autoread = true
vim.opt.diffopt = "internal,filler,closeoff,indent-heuristic,algorithm:patience"

local WATCH_MS = 1500
local MAX_READ = 2 * 1024 * 1024 -- no leer archivos de más de 2 MB

---@type table<integer, { mtime: table?, lines: string[] }> Última versión vista en disco
local on_disk = {}
---@type table<integer, string[]> Contenido en disco anterior al cambio de opencode
local pending = {}

local function read_file(file)
	local ok, lines = pcall(vim.fn.readfile, file)
	return ok and lines or {}
end

local function mtime_of(stat)
	return stat and { sec = stat.mtime.sec, nsec = stat.mtime.nsec } or nil
end

local function same_mtime(a, b)
	return a == nil and b == nil or (a ~= nil and b ~= nil and a.sec == b.sec and a.nsec == b.nsec)
end

local function watch_disk()
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		local file = vim.api.nvim_buf_get_name(bufnr)
		if
			vim.api.nvim_buf_is_loaded(bufnr)
			and vim.bo[bufnr].buflisted
			and vim.bo[bufnr].buftype == ""
			and file ~= ""
		then
			local stat = vim.uv.fs_stat(file)
			local seen = on_disk[bufnr]
			if not seen then
				on_disk[bufnr] = {
					mtime = mtime_of(stat),
					lines = (stat and stat.size <= MAX_READ) and read_file(file) or {},
				}
			elseif stat and not same_mtime(mtime_of(stat), seen.mtime) then
				-- Archivo demasiado grande: solo se refresca la marca de tiempo
				if stat.size > MAX_READ then
					on_disk[bufnr] = { mtime = mtime_of(stat), lines = seen.lines }
				else
					local lines = read_file(file)
					-- El mtime pudo cambiar sin que cambiara el contenido: si el archivo es
					-- igual no hay nada que revisar, solo se refresca la marca de tiempo
					if not vim.deep_equal(lines, seen.lines) then
						pending[bufnr] = seen.lines
						on_disk[bufnr] = { mtime = mtime_of(stat), lines = lines }

						-- Si el disco ya coincide con el buffer fue el propio guardado, no opencode
						if not vim.deep_equal(lines, vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)) then
							-- Buffer sin cambios locales: se actualiza en el acto, sin depender de
							-- checktime ni de tener el foco. Con cambios locales se avisa y no se toca.
							if not vim.bo[bufnr].modified then
								local win = vim.fn.bufwinid(bufnr)
								local pos = win ~= -1 and vim.api.nvim_win_get_cursor(win) or { 1, 0 }
								vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
								vim.bo[bufnr].modified = false
								if win ~= -1 then
									vim.api.nvim_win_set_cursor(win, { math.max(1, math.min(pos[1], #lines)), pos[2] })
								end
							end
							vim.notify(
								"OpenCode editó "
									.. vim.fn.fnamemodify(file, ":t")
									.. " · :OpenCodeDiff para ver y aceptar",
								vim.log.levels.INFO,
								{ title = "OpenCode" }
							)
						end
					else
						on_disk[bufnr].mtime = mtime_of(stat)
					end
				end
			end
		else
			on_disk[bufnr] = nil
			pending[bufnr] = nil
		end
	end
end

local watcher = vim.uv.new_timer()
watcher:start(WATCH_MS, WATCH_MS, vim.schedule_wrap(watch_disk))
vim.api.nvim_create_autocmd("VimLeavePre", {
	callback = function()
		watcher:stop()
		watcher:close()
	end,
})

return {
	{
		"nickjvandyke/opencode.nvim",
		event = "VeryLazy", -- registra sus keymaps y comandos al arrancar la UI
		dependencies = {
			"plenary.nvim",
			{
				-- snacks.input potencia ask(), snacks.picker potencia select()
				"folke/snacks.nvim",
				opts = {
					input = { enabled = true },
					picker = { enabled = true },
				},
			},
		},
		config = function()
			vim.g.opencode_opts = {
				server = {
					start = function()
						require("snacks.terminal").open(opencode_cmd, terminal_opts)
					end,
				},
				events = {
					reload = true,
					permissions = {
						edits = { enabled = true },
					},
				},
			}

			-- <C-a>: preguntar sobre el rango/selección o la posición del cursor
			vim.keymap.set({ "n", "x" }, "<C-a>", function()
				require("opencode").ask("@this: ")
			end, { desc = "Ask OpenCode…" })

			-- <C-x>: prompts y comandos registrados de OpenCode
			vim.keymap.set({ "n", "x" }, "<C-x>", function()
				require("opencode").select()
			end, { desc = "OpenCode: seleccionar acción…" })

			-- go / goo: operador con dot-repeat (goo usa _ como válvula de escape)
			vim.keymap.set({ "n", "x" }, "go", function()
				return require("opencode").operator("@this")
			end, { expr = true, desc = "OpenCode: enviar rango" })

			vim.keymap.set({ "n" }, "goo", function()
				return require("opencode").operator("@this") .. "_"
			end, { expr = true, desc = "OpenCode: enviar línea" })

			-- <C-.>: toggle de la terminal del servidor
			vim.keymap.set({ "n", "t" }, "<C-.>", function()
				require("snacks.terminal").toggle(opencode_cmd, terminal_opts)
			end, { desc = "OpenCode: toggle terminal" })

			-- Mostrar la terminal cuando OpenCode empieza a ejecutar
			vim.api.nvim_create_autocmd("User", {
				pattern = "OpencodeEvent:session.execution.started",
				callback = function()
					local win = require("snacks.terminal").get(opencode_cmd, { create = false })
					if win then
						win:show()
					end
				end,
			})

			-- opencode.nvim no registra comandos, solo API Lua: se exponen aquí
			vim.api.nvim_create_user_command("OpenCode", function()
				require("opencode").select()
			end, { desc = "OpenCode: prompts y acciones" })

			vim.api.nvim_create_user_command("OpenCodeAsk", function()
				require("opencode").ask("@this: ")
			end, { desc = "OpenCode: preguntar" })

			-- Diff de la última edición de opencode: izquierda lo que había, derecha el archivo.
			-- dp/do aceptan o rechazan hunk por hunk, da acepta todo, dr deja el archivo como está.
			vim.api.nvim_create_user_command("OpenCodeDiff", function()
				local bufnr = vim.api.nvim_get_current_buf()
				local old_lines = pending[bufnr]
				if not old_lines then
					vim.notify(
						"OpenCodeDiff: no hay cambios de opencode que revisar en "
							.. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr) or "este buffer", ":t"),
						vim.log.levels.WARN,
						{ title = "OpenCode" }
					)
					return
				end

				local file = vim.api.nvim_buf_get_name(bufnr)
				if file == "" then
					vim.notify("OpenCodeDiff: el buffer actual no es un archivo", vim.log.levels.WARN, { title = "OpenCode" })
					return
				end

				local old = vim.api.nvim_create_buf(false, true)
				vim.api.nvim_buf_set_lines(old, 0, -1, false, old_lines)
				vim.api.nvim_buf_set_name(old, file .. "[opencode]")
				vim.bo[old].buftype = "nofile"
				vim.bo[old].bufhidden = "wipe"
				vim.bo[old].swapfile = false
				vim.bo[old].filetype = vim.bo[bufnr].filetype

				vim.cmd("tabnew")
				vim.api.nvim_win_set_buf(0, old)
				vim.cmd("vsplit")
				vim.cmd("diffthis") -- derecha: lo que había
				vim.cmd("wincmd l")
				vim.api.nvim_win_set_buf(0, bufnr)
				vim.cmd("diffthis") -- izquierda: el archivo
				pending[bufnr] = nil

				-- dp/do solo tocan el buffer: con autowrite escriben el archivo al instante
				local prev_autowrite = vim.o.autowrite
				vim.o.autowrite = true
				-- Si el buffer tenía cambios propios del usuario, no se escribe por él
				local clean = not vim.bo[bufnr].modified

				-- Quitar el diff y cerrar el tab, dejando los keymaps como estaban
				local function close()
					for _, lhs in ipairs({ "dp", "do", "da", "dr", "q" }) do
						pcall(vim.keymap.del, "n", lhs, { buffer = bufnr })
					end
					vim.o.autowrite = prev_autowrite
					vim.cmd("silent! tabclose")
				end

				-- dp/do: desde Neovim 0.10 diffput/diffget no escriben el archivo,
				-- así que se acepta o rechaza el hunk y se guarda enseguida
				local function hunk(cmd, desc)
					vim.keymap.set("n", cmd, function()
						vim.cmd(cmd == "dp" and "diffput" or "diffget")
						if clean and vim.bo[bufnr].modified then
							vim.cmd("silent write")
							-- El guardado propio no debe verse como otra edición de opencode
							local stat = vim.uv.fs_stat(file)
							on_disk[bufnr] = { mtime = mtime_of(stat), lines = read_file(file) }
						end
					end, { buffer = bufnr, desc = desc })
				end
				hunk("dp", "Aceptar el hunk de OpenCode")
				hunk("do", "Rechazar el hunk de OpenCode")

				-- da: aceptar todo lo que hizo opencode (manda el archivo en disco)
				vim.keymap.set("n", "da", function()
					vim.cmd("silent! edit!")
					close()
				end, { buffer = bufnr, desc = "Aceptar todo el cambio de OpenCode" })

				-- dr: no tocar el archivo, solo descartar la revisión
				vim.keymap.set("n", "dr", function()
					close()
				end, { buffer = bufnr, desc = "Rechazar el cambio de OpenCode" })

				vim.keymap.set("n", "q", close, { buffer = bufnr, desc = "Cerrar el diff de OpenCode" })

				vim.notify(
					"Diff de OpenCode · ]c/[c hunks · dp/do aceptar o rechazar uno · da acepta todo · q cierra",
					vim.log.levels.INFO,
					{ title = "OpenCode" }
				)
			end, { desc = "OpenCode: diff de la última edición" })

			vim.keymap.set("n", "<leader>od", "<cmd>OpenCodeDiff<cr>", { desc = "OpenCode: diff de la edición" })
		end,
	},
}
