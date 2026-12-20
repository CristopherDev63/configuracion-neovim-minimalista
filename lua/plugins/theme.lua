return {
  {
    "rebelot/kanagawa.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("kanagawa").setup({
        -- compile = true genera una caché Lua del tema: el arranque pasa a ser
        -- mucho más rápido (la primera vez compila, luego carga la caché).
        compile = true,
        undercurl = true,            -- habilita undercurls
        commentStyle = { italic = true },
        functionStyle = {},
        keywordStyle = { italic = true },
        statementStyle = { bold = true },
        typeStyle = {},
        transparent = true,          -- fondo transparente nativo (antes lo hacía transparent.nvim)
        dimInactive = false,         -- atenúa ventanas inactivas
        terminalColors = true,       -- define vim.g.terminal_color_*
        colors = {
          palette = {},
          theme = { wave = {}, lotus = {}, dragon = {}, all = {} },
        },
        overrides = function(colors) -- agregar/modificar highlights
          return {}
        end,
        theme = "wave",              -- Carga el tema "wave" cuando no se establece 'background'
        background = {               -- mapea el valor de la opción 'background' a un tema
          dark = "wave",             -- prueba "dragon" también para una alternativa más oscura
          light = "lotus"
        },
      })

      -- Cargar el esquema de colores
      vim.cmd("colorscheme kanagawa")

      -- Kanagawa con `transparent = true` solo quita el fondo de `Normal`.
      -- Limpiamos el resto de la interfaz para fundirla con Alacritty.
      local transparency = require("core.transparency")
      local transparent_groups = {
        -- Gutter y signs
        "LineNr",
        "LineNrAbove",
        "LineNrBelow",
        "CursorLineNr",
        "SignColumn",
        "FoldColumn",
        "CursorLineSign",
        "CursorLineFold",
        "GitSignsAdd",
        "GitSignsChange",
        "GitSignsDelete",
        "DiagnosticSignError",
        "DiagnosticSignWarn",
        "DiagnosticSignInfo",
        "DiagnosticSignHint",
        -- Barras y mensajes
        "StatusLine",
        "StatusLineNC",
        "StatusLineTerm",
        "StatusLineTermNC",
        "TabLine",
        "TabLineFill",
        "TabLineSel",
        "WinBar",
        "WinBarNC",
        "MsgArea",
        "MsgSeparator",
        -- Ventanas flotantes y menús
        "NormalFloat",
        "FloatBorder",
        "FloatTitle",
        "FloatFooter",
        "FloatShadow",
        "FloatShadowThrough",
        "Pmenu",
        "PmenuKind",
        "PmenuExtra",
        "PmenuSbar",
        "PmenuThumb",
        "TelescopeBorder",
      }
      local function apply_transparency()
        transparency.clear(transparent_groups)
      end
      apply_transparency()
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = function()
          vim.schedule(apply_transparency)
        end,
      })
    end,
  },
}
