-- lua/plugins/conform.lua — Formateo de código con <C-J>
-- Si no hay formateador externo instalado, cae al formateo del LSP
-- (lsp_format = "fallback"), así <C-J> nunca se queda sin hacer nada.
return {
	{
		"stevearc/conform.nvim",
		cmd = { "ConformInfo" },
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				python = { "ruff_format", "black" },
				javascript = { "prettierd", "prettier" },
				javascriptreact = { "prettierd", "prettier" },
				typescript = { "prettierd", "prettier" },
				typescriptreact = { "prettierd", "prettier" },
				css = { "prettierd", "prettier" },
				html = { "prettierd", "prettier" },
				json = { "prettierd", "prettier" },
				yaml = { "prettierd", "prettier" },
				markdown = { "prettierd", "prettier" },
				sh = { "shfmt" },
			},
			default_format_opts = {
				lsp_format = "fallback",
				timeout_ms = 2000,
			},
		},
	},
}
