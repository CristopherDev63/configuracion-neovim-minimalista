-- plugins/opencode.lua — Integración con OpenCode (nickjvandyke/opencode.nvim)
-- <C-a> preguntar · <C-x> elegir acción · go/goo mandar rango/línea · <C-.> terminal

local opencode_cmd = "opencode"

-- Terminal del servidor: panel derecho y sin entrar al abrirlo
local terminal_opts = {
	win = {
		position = "right",
		enter = false,
	},
}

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
		end,
	},
}
