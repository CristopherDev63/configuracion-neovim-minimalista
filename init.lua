vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.clipboard = "unnamedplus"

if vim.loader then
    vim.loader.enable()
end

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end

vim.opt.rtp:prepend(lazypath)

-- Cargar opciones básicas primero
require("core.options")
require("core.performance") -- Optimización de archivos grandes
require("core.keymaps")
require("core.graphing") -- Cargar la funcionalidad de grafos ASCII
require("core.help") -- Cargar ventana de ayuda personalizada
require("core.tools") -- Menú de herramientas por nombre (:Tools)
require("core.opencode-diff") -- Vigila ediciones externas y :OpenCodeDiff

require("lazy").setup({
	{ import = "plugins.theme" }, -- Tema (lazy = false, priority = 1000)
	{ import = "plugins.markdown-preview" },
	{ import = "plugins.ui" },
	{ import = "plugins.snacks" }, -- Terminal flotante y selectores (snacks.nvim)
	{ import = "plugins.oil" }, -- Gestión de archivos pro (reemplaza NERDTree)
	{ import = "plugins.spectre" }, -- Buscar y reemplazar masivo
	{ import = "plugins.treesitter" },
	{ import = "plugins.telescope" },
	{ import = "plugins.blink" }, -- Autocompletado LSP/buffer/rutas/snippets
	{ import = "plugins.lsp" },
	{ import = "plugins.conform" }, -- Formateo con <C-J>
	{ import = "plugins.which-key" },
	{ import = "plugins.fugitive" },
	{ import = "plugins.gitsigns" },
	{ import = "plugins.codediff" }, -- Diff estilo VS Code para revisar lo de opencode

	-- Funcionalidades avanzadas
	{ import = "plugins.visual-modes" }, -- Zen mode
	{ import = "plugins.multicursor" }, -- Multi-cursor (desactivado en su spec)
	{ import = "plugins.advanced-writing" }, -- Code actions, autopairs, surround, comment, emmet
	{ import = "plugins.advanced-editing" }, -- Colorizer, illuminate, textobj
	{ import = "plugins.ufo" }, -- Plegado de código con nvim-ufo (manual)
	{ import = "plugins.mason-minimal" }, -- Mason para instalar jdtls
	{ import = "plugins.error-lens" }, -- Diagnósticos estilo VS Code Error Lens
	{ import = "plugins.bufferline" }, -- Pestañas minimalistas (buffers)
	{ import = "plugins.icons" }, -- Iconos de archivo (nvim-web-devicons)
	{ import = "plugins.dap" }, -- Debugging tipo VSCode
	{ import = "plugins.trouble" }, -- Panel de problemas
}, {
	-- Todo lazy por defecto: cada plugin se carga por event/cmd/ft/keys o al
	-- hacer require() de alguno de sus módulos (lazy.nvim lo resuelve solo).
	defaults = { lazy = true },
	ui = { border = "rounded" },
	performance = {
		rtp = {
			disabled_plugins = {
				"gzip",
				"matchit",
				"matchparen",
				"netrwPlugin",
				"tarPlugin",
				"tohtml",
				"tutor",
				"zipPlugin",
			},
		},
	},
})

-- Cargar autocomandos después de los plugins
require("core.autocommands")

-- Configuración para markdown-preview.nvim
vim.g.mkdp_preview_options = {
	mmark = {},
	restapi = {},
	tcp_port = {},
	mermaid = {}, -- Esto habilita Mermaid
	katex = {},
	uml = {},
	gh_carets = {},
	sequence_diagrams = {},
	flowchart_diagrams = {},
	content_editable = false,
	disable_filename = 0,
}

-- Opcional: Para que se abra automáticamente al entrar a un .md
-- vim.g.mkdp_auto_start = 1

-- Diagnosticador de input lag en tiempo real
-- Usa :LagMonitor para abrir la ventana flotante
require("core.lag-monitor")
