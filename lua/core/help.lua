local M = {}

-- ============================================================================
-- CONTENIDO DE LA AYUDA
-- Se escribe en markdown: el buffer se abre con ft=markdown y treesitter
-- para que los títulos y las teclas se lean bien.
-- ============================================================================
local function build_lines()
    return {
        "# 🛠️  GUÍA RÁPIDA · Neovim",
        "",
        "## 🆕 Plugins nuevos (cómo se usan)",
        "",
        "### 🔎 CodeDiff — revisar lo que escribe opencode",
        "- `<leader>gd` : Diff del working tree (se refresca solo)",
        "- `<leader>gD` : Solo lo que está en el índice (staged)",
        "- `<leader>gh` : Historial de commits con sus diffs",
        "- Dentro del diff:",
        "    `]c` / `[c` : hunk siguiente / anterior",
        "    `]f` / `[f` : archivo siguiente / anterior",
        "    `do` / `dp` : traer el cambio / mandarlo al otro lado",
        "    `<leader>gs` / `<leader>gu` : stage / unstage del hunk",
        "    `<leader>gr` : descartar el hunk",
        "    `t` : alternar side-by-side ⇄ inline",
        "    `q` : cerrar el diff",
        "- Flujo típico con opencode:",
        "    1. pides el cambio y ves el aviso «OpenCode editó archivo»",
        "    2. `<leader>gd` → `]c` para recorrer los hunks",
        "    3. `<leader>gs` si lo quieres en el índice, `q` al terminar",
        "- Necesita un repositorio git; el explorador se actualiza solo",
        "  mientras opencode sigue escribiendo (no recargues nada).",
        "",
        "### 🎨 conform — formatear",
        "- `<C-J>` : Formatear el buffer (conform y, si no hay, el LSP)",
        "- `<leader>f` : Formateo del LSP en el archivo actual",
        "- `:ConformInfo` : Ver qué formateador se usa y si está instalado",
        "- Configurado para: lua, python, js/ts(+react), css, html, json,",
        "  yaml, markdown y sh. Si el formateador no está instalado,",
        "  `<C-J>` cae al LSP; si tampoco hay, avisa y no toca nada.",
        "",
        "### 💻 snacks.terminal — terminal flotante",
        "- `<C-\\>` : Abrir/cerrar la terminal (en modo normal o terminal)",
        "- `<leader>r` : Ejecutar el archivo actual (py/js/sh) en la terminal",
        "- `<F9>` : Ejecutar con `:!` (bloquea la UI, para scripts cortos)",
        "- Para salir: `exit` o `<C-\\>`.",
        "",
        "## 🤖 OpenCode (solo diff desde tmux)",
        "- OpenCode se usa como CLI fuera de Neovim; aquí solo queda el diff:",
        "- `<leader>od` o `:OpenCodeDiff` : Diff de la última edición de opencode",
        "    `]c` / `[c` hunks · `dp` aceptar · `do` rechazar",
        "    `da` aceptar todo · `dr` descartar todo · `q` cerrar",
        "- El vigilante avisa cuando opencode edita un archivo abierto",
        "",
        "## 📂 Archivos y navegación",
        "- `-` : Abrir la carpeta actual (oil.nvim)",
        "- `<leader>n` : Explorador flotante de archivos",
        "- `<C-p>` : Buscar archivos (Telescope)",
        "- `<Tab>` / `<S-Tab>` / `<M-Tab>` : Siguiente / anterior buffer",
        "- `<F2>` `<F3>` `<F4>` : Guardar / cerrar / guardar y cerrar",
        "",
        "## 🧠 LSP (IntelliSense)",
        "- `gd` : Ir a definición · `K` : Documentación (hover)",
        "- `<leader>ca` : Code actions (arreglos rápidos)",
        "- `]d` / `[d` : Diagnóstico siguiente / anterior",
        "- `<leader>ld` : Qué LSP está activo en este buffer",
        "",
        "## 🔍 Problemas y diagnósticos",
        "- `<leader>xx` : Panel de problemas (Trouble)",
        "- `<leader>xw` : Problemas del buffer actual",
        "- `]e` / `[e` : Error siguiente / anterior",
        "",
        "## 🔧 Git",
        "- `<leader>gd` / `<leader>gD` / `<leader>gh` : CodeDiff",
        "- `<leader>gs` / `<leader>gr` : Stage / descartar hunk",
        "- `<leader>gS` / `<leader>gR` : Stage / descartar el archivo",
        "- `<leader>gp` : Preview del cambio · `<leader>gv` : Diff vs HEAD",
        "- `<leader>tb` : Blame de la línea actual",
        "",
        "## 🔎 Buscar y reemplazar",
        "- `<C-p>` : Archivos · `<leader>ss` : Spectre (global)",
        "- `<leader>sw` : Palabra bajo el cursor · `<leader>sp` : En el archivo",
        "- `<leader>ct` : Activar/desactivar colorizer · `<leader>cr` : recargarlo",
        "",
        "## 🐛 Debug (estilo VSCode)",
        "- `<F5>` : Continuar/iniciar · `<F10>` `<F11>` `<F12>` : step over/into/out",
        "- `<leader>db` : Breakpoint · `<leader>dc` : Continuar",
        "- `<leader>du` : Panel DAP · `<leader>dr` : REPL · `<leader>di` : Inspeccionar",
        "",
        "## ✍️ Edición avanzada",
        "- `<leader>z` : Zen mode (enfocar el archivo)",
        "- `gcc` : Comentar línea · `ysiw\"` : Rodear palabra",
        "- `ds\"` : Borrar comillas · `cs\"'` : Cambiar comillas",
        "",
        "## 📑 Plegado de código (ufo)",
        "- `za` : Plegar / desplegar el bloque bajo el cursor",
        "- `zm` : Plegar hasta el nivel indicado (`2zm` = nivel 2)",
        "- `zM` / `zR` : Cerrar / abrir todos los pliegues",
        "- `zp` : Previsualizar el bloque plegado bajo el cursor",
        "- Los pliegues cerrados se recuerdan al reabrir el archivo",
        "",
        "## 📖 Markdown",
        "- `<F8>` o `<leader>mp` : Abrir preview en el navegador",
        "- `<leader>ms` : Cerrar preview · `<leader>mt` : Alternar",
        "",
        "## ⚡ Rendimiento (MacBook Pro 2015)",
        "- `:CleanBuffers` : Cerrar buffers inactivos (libera RAM)",
        "- `:LspKillAll` : Detener los LSP activos",
        "- `:LagMonitor` : Diagnóstico de lag (`profile`, `top`, `kill`)",
        "- `:Lazy` : Estado de plugins · solo el tema arranca de inicio",
        "",
        "## 🆘 Más ayuda",
        "- `<leader>?` : Buscar cualquier atajo (Telescope; se genera en vivo)",
        "- `<leader><CR>` o `:Tools` : Menú de herramientas por nombre",
        "- `:help` : Documentación oficial · `<leader>h` : esta ventana",
        "- `:Ayuda plugins|git|opencode|lsp|debug|edit|plegado|perf` : salta a una sección",
        "",
        "---",
        "ℹ️  `q`, `Esc` o `Enter` para cerrar · rueda del ratón para desplazar",
    }
end

-- Secciones a las que se puede saltar con `:Ayuda <sección>`
local anchors = {
    plugins = "## 🆕 Plugins nuevos (cómo se usan)",
    opencode = "## 🤖 OpenCode (solo diff desde tmux)",
    archivos = "## 📂 Archivos y navegación",
    lsp = "## 🧠 LSP (IntelliSense)",
    problemas = "## 🔍 Problemas y diagnósticos",
    git = "## 🔧 Git",
    buscar = "## 🔎 Buscar y reemplazar",
    debug = "## 🐛 Debug (estilo VSCode)",
    edit = "## ✍️ Edición avanzada",
    plegado = "## 📑 Plegado de código (ufo)",
    markdown = "## 📖 Markdown",
    perf = "## ⚡ Rendimiento (MacBook Pro 2015)",
}

function M.show_help(args)
    local lines = build_lines()

    -- Ancho justo: el de la línea más larga, sin pasarse del 94% de la pantalla
    local ui = vim.api.nvim_list_uis()[1] or { height = vim.o.lines, width = vim.o.columns }
    local longest = 0
    for _, line in ipairs(lines) do
        longest = math.max(longest, vim.fn.strdisplaywidth(line))
    end

    local max_width = math.floor(ui.width * 0.94)
    local width = math.max(40, math.min(longest + 4, max_width))
    local height = math.max(5, math.min(#lines, math.floor(ui.height * 0.88)))

    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)

    local win = vim.api.nvim_open_win(buf, true, {
        style = "minimal",
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((ui.height - height) / 2),
        col = math.floor((ui.width - width) / 2),
        border = "rounded",
        title = " Ayuda · q para cerrar ",
        title_pos = "center",
    })

    vim.bo[buf].modifiable = false
    vim.bo[buf].filetype = "markdown" -- colores de markdown y treesitter
    vim.bo[buf].bufhidden = "wipe"
    vim.wo[win].wrap = longest + 4 > width -- solo envuelve si no cabe
    vim.wo[win].number = false
    vim.wo[win].signcolumn = "no"
    vim.wo[win].cursorline = false
    pcall(vim.treesitter.start, buf, "markdown")

    -- Salto directo a una sección: `:Ayuda git`, `:Ayuda plugins`, ...
    local target = anchors[(args or ""):lower()]
    if target then
        for i, line in ipairs(lines) do
            if line == target then
                vim.api.nvim_win_set_cursor(win, { i, 0 })
                vim.api.nvim_win_call(win, function() vim.cmd("normal! zt") end)
                break
            end
        end
    end

    -- Cerrar con las teclas de siempre
    vim.keymap.set("n", "q", function()
        if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
    end, { buffer = buf, nowait = true, silent = true })
    for _, key in ipairs({ "<Esc>", "<CR>" }) do
        vim.keymap.set("n", key, function()
            if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
        end, { buffer = buf, nowait = true, silent = true })
    end
end

-- :Ayuda [sección]
vim.api.nvim_create_user_command("Ayuda", function(opts)
    M.show_help(opts.args)
end, {
    nargs = "?",
    desc = "Guía rápida de atajos y plugins",
    complete = function()
        return vim.tbl_keys(anchors)
    end,
})

-- Atajo para abrir la ayuda desde cualquier buffer
vim.keymap.set("n", "<leader>h", "<cmd>Ayuda<CR>", { desc = "Ayuda rápida de atajos" })

return M
