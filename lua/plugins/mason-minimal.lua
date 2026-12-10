-- lua/plugins/mason-minimal.lua
-- Configuración MÍNIMA de Mason solo para instalar jdtls

return {
	{
		"williamboman/mason.nvim",
		cmd = { "Mason", "MasonInstall", "MasonLog", "MasonUpdate" },
		config = function()
			require("mason").setup()
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		event = "VeryLazy", -- revisa/instala los LSP una vez arrancado, sin bloquear
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = { "ts_ls", "jdtls" },
				automatic_enable = false,
			})
		end,
	},
}
