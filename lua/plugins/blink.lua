return {
	{
		"saghen/blink.cmp",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"rafamadriz/friendly-snippets",
		},
		version = "*",
		event = { "InsertEnter", "CmdlineEnter" },

		config = function(_, opts)
			-- Configuración de TRANSPARENCIA para el menú de autocompletado
			local highlights = {
				BlinkCmpMenu = { bg = "NONE" },
				BlinkCmpMenuBorder = { bg = "NONE" },
				BlinkCmpDoc = { bg = "NONE" },
				BlinkCmpDocBorder = { bg = "NONE" },
				BlinkCmpSignatureHelp = { bg = "NONE" },
				BlinkCmpSignatureHelpBorder = { bg = "NONE" },
				-- Para compatibilidad con otros temas que usen Pmenu
				Pmenu = { bg = "NONE" },
				PmenuSbar = { bg = "NONE" },
				PmenuThumb = { bg = "NONE" },
				-- Texto en blanco para mejor visibilidad
				BlinkCmpLabel = { fg = "#FFFFFF" },
				BlinkCmpLabelDescription = { fg = "#FFFFFF" },
				BlinkCmpKind = { fg = "#FFFFFF" },
				BlinkCmpSource = { fg = "#FFFFFF" },
			}

			for group, hl in pairs(highlights) do
				vim.api.nvim_set_hl(0, group, hl)
			end

			-- Cargar snippets de friendly-snippets
			require("luasnip.loaders.from_vscode").lazy_load()

			-- Aplicamos la configuración de blink
			require("blink.cmp").setup(opts)
		end,

		opts = {
			-- DESACTIVAR autocompletado en prompts (buftype = prompt).
			enabled = function()
				return vim.bo.buftype ~= "prompt"
			end,

			-- USAR LUASNIP como motor de snippets
			snippets = {
				preset = "luasnip",
			},

			keymap = {
				preset = "default",
				
				["<CR>"] = {
					function(cmp)
						if vim.g.VM_visible == 1 or vim.b.visual_multi then
							return false 
						end
						return cmp.accept()
					end,
					"fallback",
				},

				["<Tab>"] = {
					function(cmp)
						if cmp.is_ghost_text_visible() and not cmp.is_menu_visible() then return cmp.accept() end
						return cmp.select_next()
					end,
					"snippet_forward",
					"fallback",
				},
				["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
				
				["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
				["<C-e>"] = { "hide" },
			},

			appearance = {
				use_nvim_cmp_as_default = true,
				nerd_font_variant = "mono",
			},

			sources = {
				default = { "lsp", "path", "buffer", "snippets" },
				providers = {
					-- FUENTE BUFFER: autocompletado con símbolos del script actual
					-- (funciones, variables y palabras ya escritas en el buffer),
					-- útil cuando el LSP no está activo o tarda (debounce).
					-- Con get_bufnrs se indexan SOLO archivos reales.
					buffer = {
						name = "buffer",
						score_offset = 90, -- Justo debajo de LSP (100), por encima de snippets (80)
						min_keyword_length = 2,
						opts = {
							get_bufnrs = function()
								local bufs = {}
								for _, buf in ipairs(vim.api.nvim_list_bufs()) do
									if
										vim.api.nvim_buf_is_valid(buf)
										and vim.api.nvim_buf_get_option(buf, "buftype") == ""
										and vim.api.nvim_buf_get_name(buf) ~= ""
									then
										table.insert(bufs, buf)
									end
								end
								return bufs
							end,
						},
					},
					lsp = { score_offset = 100 },
					-- RUTAS: Prioridad muy alta y priorizamos carpetas
					path = {
						score_offset = 150, -- Por encima de LSP (100)
						opts = {
							-- Aseguramos que se busquen rutas en todos los archivos
							trailing_slash = true,
							label_trailing_slash = true,
							get_cwd = function(context) return vim.fn.expand(('#%d:p:h'):format(context.bufnr)) end,
							show_hidden_files_by_default = true,
						},
						transform_items = function(_, items)
							local CompletionItemKind = vim.lsp.protocol.CompletionItemKind
							for _, item in ipairs(items) do
								-- Si es una carpeta, le damos un bonus extra de score
								if item.kind == CompletionItemKind.Folder then
									item.score_offset = item.score_offset or 0
									item.score_offset = item.score_offset + 10 -- Bonus para carpetas
								end
							end
							return items
						end,
					},
					snippets = {
						score_offset = 80,
					},
	
				},
			},

			completion = {
				trigger = {
					show_on_insert_on_trigger_character = true,
				},
				list = {
					selection = { preselect = true, auto_insert = false },
				},
				menu = {
					draw = {
						columns = { { "label", "label_description", gap = 1 }, { "kind_icon", "kind", gap = 1 } },
					},
				},
				documentation = {
					auto_show = true,
				},
				ghost_text = {
					enabled = false,
				},
			},

			-- AYUDA DE PARÁMETROS: aparece al llamar a una función (al escribir
			-- "(" o cualquier trigger character) y al aceptar un completador.
			-- Ventana pequeña a propósito: 4 líneas y 60 columnas para no tapar
			-- la pantalla, sin documentación embebida.
			signature = {
				enabled = true,
				window = {
					border = "rounded",
					max_width = 60,
					max_height = 4,
					show_documentation = false,
				},
			},
		},
		opts_extend = { "sources.default" },
	},
}
