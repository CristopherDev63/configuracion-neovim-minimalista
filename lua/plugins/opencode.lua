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

-- Refresco: opencode.nvim recarga en vivo lo que él mismo editó (events.reload) y
-- core/options.lua ya ejecuta checktime, así que los cambios que llegan de otra
-- instancia de OpenCode (otra ventana de tmux) también entran al buffer.
vim.o.autoread = true

-- Diff legible, para el :diffpatch nativo de opencode.nvim y para :OpenCodeDiff
vim.opt.diffopt = "internal,filler,closeoff,indent-heuristic,algorithm:patience"

-- Copia de cada buffer mientras OpenCode trabaja. El diffpatch nativo solo salta con
-- el evento permission.asked+edit, es decir únicamente si esta Neovim está conectada
-- al daemon; con estas copias la edición siempre se puede revisar a mano.
---@type table<integer, string[]>
local before = {}

local function text_of(bufnr)
	return vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
end

-- Guardar el estado previo de los buffers cargados (OpenCode está trabajando)
local function snapshot()
	for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == "" then
			before[bufnr] = text_of(bufnr)
		end
	end
end

-- Buffers que cambiaron respecto a su copia. Las copias se conservan para el diff.
local function changed_buffers()
	local changed = {}
	for bufnr, lines in pairs(before) do
		if not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
			before[bufnr] = nil
		elseif not vim.deep_equal(lines, text_of(bufnr)) then
			changed[bufnr] = lines
		end
	end
	return changed
end

return {
	{
		"nickjvandyke/opencode.nvim",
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

			-- Refresco + aviso de edición: copiar al empezar y comparar al terminar
			vim.api.nvim_create_autocmd("User", {
				pattern = "OpencodeEvent:session.status",
				callback = function(args)
					local status = args.data.event.properties.status.type
					if status == "busy" then
						snapshot()
					elseif status == "idle" then
						for bufnr in pairs(changed_buffers()) do
							vim.notify(
								"OpenCode editó "
									.. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":t")
									.. " · :OpenCodeDiff para revisar",
								vim.log.levels.INFO,
								{ title = "OpenCode" }
							)
						end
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

			-- Diff de la edición: a la izquierda el estado previo, a la derecha el archivo.
			-- Si no hay copia previa (opencode.nvim no estaba conectado), compara con HEAD.
			vim.api.nvim_create_user_command("OpenCodeDiff", function()
				local bufnr = vim.api.nvim_get_current_buf()
				local file = vim.api.nvim_buf_get_name(bufnr)
				if file == "" then
					vim.notify("OpenCodeDiff: el buffer actual no es un archivo", vim.log.levels.WARN, { title = "OpenCode" })
					return
				end

				local old_lines = before[bufnr]
				if not old_lines then
					local head = vim.system({ "git", "show", "HEAD:" .. vim.fn.fnamemodify(file, ":.") }, { text = true }):wait()
					if head.code ~= 0 then
						vim.notify(
							"OpenCodeDiff: sin copia previa de " .. vim.fn.fnamemodify(file, ":t"),
							vim.log.levels.WARN,
							{ title = "OpenCode" }
						)
						return
					end
					old_lines = vim.split(head.stdout, "\n")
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
				vim.cmd("diffthis") -- derecha: estado previo
				vim.cmd("wincmd l")
				vim.api.nvim_win_set_buf(0, bufnr)
				vim.cmd("diffthis") -- izquierda: archivo actual
				before[bufnr] = nil

				vim.notify(
					"Diff de OpenCode · ]c/[c hunks · dp/do aceptar o rechazar · q cierra",
					vim.log.levels.INFO,
					{ title = "OpenCode" }
				)
			end, { desc = "OpenCode: diff de la última edición" })

			vim.keymap.set("n", "<leader>od", "<cmd>OpenCodeDiff<cr>", { desc = "OpenCode: diff de la edición" })
		end,
	},
}
