---@type ChadrcConfig
local M = {}

M.ui = {
  theme = "tokyonight",

  changed_themes = {
    all = {
      base_30 = {
        black = "#000000",
        darker_black = "#000000",
        black2 = "#080808",
        one_bg = "#0f0f0f",
        one_bg2 = "#181818",
        one_bg3 = "#222222",
        statusline_bg = "#000000",
        line = "#1a1a1a",
      },
      base_16 = {
        base00 = "#000000",
        base01 = "#000000",
      },
    },
  },

  hl_override = {
    Normal = { bg = "#000000" },
    NormalNC = { bg = "#000000" },
    SignColumn = { bg = "#000000" },
    NvimTreeNormal = { bg = "#000000" },
    NvimTreeNormalNC = { bg = "#000000" },
    NvimTreeWinSeparator = { fg = "#1a1a1a", bg = "#000000" },
    WinSeparator = { fg = "#1a1a1a", bg = "#000000" },
    FoldColumn = { bg = "#000000" },
  },

  nvdash = {
    load_on_startup = true,
  },

  statusline = {
    theme = "default",
    separator_style = "round",
  },

  tabufline = {
    enabled = true,
    lazyload = true,
  },
}

M.plugins = "custom.plugins"

M.mappings = require "custom.mappings"

return M