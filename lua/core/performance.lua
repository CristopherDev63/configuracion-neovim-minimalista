-- 2. PROTECCIÓN CONTRA ARCHIVOS GRANDES (Optimización Radical)
-- Desactiva cosas pesadas si el archivo supera 100KB o 5000 líneas
local MAX_SIZE = 100 * 1024
local MAX_LINES = 5000

local group = vim.api.nvim_create_augroup("BigFileDisable", { clear = true })

vim.api.nvim_create_autocmd("BufReadPost", {
	group = group,
	callback = function(ev)
		local file = vim.api.nvim_buf_get_name(ev.buf)
		local stat = file ~= "" and (vim.uv or vim.loop).fs_stat(file) or nil
		local big = (stat and stat.size > MAX_SIZE) or vim.api.nvim_buf_line_count(ev.buf) > MAX_LINES
		if not big then
			return
		end

		-- Desactivar Treesitter y opciones costosas solo en este buffer
		pcall(vim.treesitter.stop, ev.buf)
		vim.bo[ev.buf].swapfile = false
		vim.bo[ev.buf].undofile = false
		vim.bo[ev.buf].spell = false
		vim.bo[ev.buf].foldmethod = "manual"
		vim.bo[ev.buf].syntax = "off"

		vim.notify("Archivo pesado: modo de alto rendimiento", vim.log.levels.INFO, { title = "Neovim" })
	end,
})

-- 3. LIMPIEZA DE BUFFERS INACTIVOS (Diagnóstico y RAM)
-- Comando: :CleanBuffers
vim.api.nvim_create_user_command("CleanBuffers", function()
    local buffers = vim.api.nvim_list_bufs()
    local current_buf = vim.api.nvim_get_current_buf()
    local cleaned = 0
    
    for _, bufnr in ipairs(buffers) do
        if bufnr ~= current_buf and vim.api.nvim_buf_is_loaded(bufnr) and vim.fn.getbufvar(bufnr, "&modified") == 0 then
            vim.api.nvim_buf_delete(bufnr, { force = false })
            cleaned = cleaned + 1
        end
    end
    print("🧹 Buffers inactivos limpiados: " .. cleaned)
end, {})

-- 4. BOTÓN DE PÁNICO (Optimización Extrema - Paso 4)
-- Comando: :LspKillAll (Para cuando el sistema se calienta demasiado)
vim.api.nvim_create_user_command("LspKillAll", function()
    for _, client in ipairs(vim.lsp.get_clients()) do
        client:stop()
    end
    print("🛑 Todos los servidores LSP han sido detenidos para enfriar el sistema.")
end, {})

-- NOTA: aquí había un autoguardado global en FocusLost/BufLeave ("silent! wa").
-- Se quitó: escribía el buffer sin pedirlo y estropeaba la revisión de cambios
-- de opencode (no se podía rechazar un hunk ya guardado).
