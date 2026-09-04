local M = {}

M.nvimtree = {
  n = {
    ["<leader>e"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree on left" },
    ["<C-n>"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree on left" },
    ["<F2>"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree on left" },
  },
}

M.nvterm = {
  plugin = true,
  n = {
    ["<leader>tt"] = {
      function()
        require("nvterm.terminal").toggle "float"
      end,
      "Toggle floating terminal",
    },
    ["<F4>"] = {
      function()
        require("nvterm.terminal").toggle "float"
      end,
      "Toggle floating terminal",
    },
  },
  t = {
    ["<leader>tt"] = {
      function()
        require("nvterm.terminal").toggle "float"
      end,
      "Toggle floating terminal",
    },
    ["<F4>"] = {
      function()
        require("nvterm.terminal").toggle "float"
      end,
      "Toggle floating terminal",
    },
  },
}

return M
