-- plugins/codeium.lua — Codeium (Windsurf) como fuente de autocompletado
-- Se integra en blink.cmp como fuente ADICIONAL: no reemplaza ni desactiva
-- las fuentes existentes (lsp, buffer, snippets, path...).
-- Interruptor y estado persistente: lua/core/codeium.lua

return {
	"Exafunction/windsurf.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	event = "InsertEnter",
	opts = {
		-- blink.cmp sustituye la fuente de nvim-cmp que registra el plugin
		enable_cmp_source = false,
	},
	config = function(_, opts)
		local codeium = require("codeium")
		codeium.setup(opts)

		-- Respeta el estado dejado en la sesión anterior
		if not require("core.codeium").is_enabled() then
			codeium.disable()
		end

		-- Re definimos :Codeium para que "Toggle" también guarde el estado,
		-- ya que el comando original del plugin solo lo mantiene en memoria.
		vim.api.nvim_create_user_command("Codeium", function(cmd)
			local accion = cmd.fargs[1]
			if accion == "Toggle" then
				require("core.codeium").toggle()
			elseif accion == "Auth" then
				require("codeium.api").authenticate()
			elseif accion == "Chat" then
				codeium.chat()
			else
				vim.notify("Codeium: comando desconocido: " .. tostring(accion), vim.log.levels.WARN, {
					title = "Codeium",
				})
			end
		end, {
			nargs = 1,
			force = true,
			desc = "Codeium: Auth | Toggle | Chat",
			complete = function()
				local acciones = { "Auth", "Toggle" }
				if require("codeium.config").options.enable_chat then
					table.insert(acciones, "Chat")
				end
				return acciones
			end,
		})
	end,
}
