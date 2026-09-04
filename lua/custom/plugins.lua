local plugins = {
  {
    "nvim-tree/nvim-tree.lua",
    opts = function()
      local conf = require "plugins.configs.nvimtree"
      conf.view.side = "left"
      conf.view.width = 32
      conf.git = {
        enable = true,
        ignore = false,
      }
      conf.renderer.highlight_git = true
      conf.renderer.indent_markers = {
        enable = true,
      }
      conf.renderer.icons.show.git = true
      return conf
    end,
  },
}

return plugins
