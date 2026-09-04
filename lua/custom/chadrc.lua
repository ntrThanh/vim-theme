---@type ChadrcConfig
local M = {}

M.ui = {
  theme = "tokyonight",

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