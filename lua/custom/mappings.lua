local M = {}

-- Disable unused default <leader> mappings so the Space menu stays clean
M.disabled = {
  n = {
    ["<leader>b"] = "",
    ["<leader>n"] = "",
    ["<leader>rn"] = "",
    ["<leader>ch"] = "",
    ["<leader>fm"] = "",
    ["<leader>cc"] = "",
    ["<leader>cm"] = "",
    ["<leader>gt"] = "",
    ["<leader>gb"] = "",
    ["<leader>pt"] = "",
    ["<leader>ph"] = "",
    ["<leader>rh"] = "",
    ["<leader>td"] = "",
    ["<leader>th"] = "",
    ["<leader>ma"] = "",
    ["<leader>wk"] = "",
    ["<leader>wK"] = "",
    ["<leader>wa"] = "",
    ["<leader>wr"] = "",
    ["<leader>wl"] = "",
    ["<leader>ff"] = "",
    ["<leader>fa"] = "",
    ["<leader>fw"] = "",
    ["<leader>fb"] = "",
    ["<leader>fh"] = "",
    ["<leader>fo"] = "",
    ["<leader>fz"] = "",
    ["<leader>q"] = "",
    ["<leader>D"] = "",
    ["<leader>ra"] = "",
    ["<leader>ca"] = "",
    ["<leader>lf"] = "",
    ["<leader>ls"] = "",
    ["<leader>h"] = "",
    ["<leader>v"] = "",
  },
}

M.general = {
  n = {
    -- Core everyday shortcuts shown directly when pressing Space
    ["<leader>s"] = {
      function()
        require("custom.utils").smart_save()
      end,
      "Save file",
    },
    ["<leader>S"] = {
      function()
        require("custom.utils").save_as()
      end,
      "Save file as (choose path)",
    },
    ["<leader>u"] = { "u", "Undo" },
    ["<leader>r"] = { "<C-r>", "Redo" },
    ["<leader>y"] = { "<cmd> %y+ <CR>", "Copy whole file" },
    ["<leader>f"] = { "<cmd> Telescope find_files <CR>", "Find files" },
    ["<leader>g"] = { "<cmd> Telescope live_grep <CR>", "Find text (grep)" },
    ["<leader>v"] = { "<cmd> vsplit <CR>", "Split vertical" },
    ["<leader>h"] = { "<cmd> split <CR>", "Split horizontal" },
    ["<leader>q"] = { "<cmd> q <CR>", "Quit window" },
    ["<leader>Q"] = { "<cmd> qa <CR>", "Quit all" },
    ["<leader>?"] = {
      function()
        require("custom.utils").toggle_help_popup()
      end,
      "Usage guide",
    },

    -- AI Agents sidebar on the right (Space + a)
    ["<leader>aa"] = {
      function()
        require("custom.agents").toggle()
      end,
      "Toggle agent sidebar",
    },
    ["<leader>ac"] = {
      function()
        require("custom.agents").open "claude"
      end,
      "Claude (resume)",
    },
    ["<leader>ax"] = {
      function()
        require("custom.agents").open "codex"
      end,
      "Codex (resume)",
    },
    ["<leader>ag"] = {
      function()
        require("custom.agents").open "agy"
      end,
      "Agy (resume)",
    },
    ["<leader>ao"] = {
      function()
        require("custom.agents").open "opencode"
      end,
      "OpenCode (resume)",
    },
    ["<leader>an"] = {
      function()
        require("custom.agents").new_chat()
      end,
      "New chat (fresh)",
    },
    ["<leader>ap"] = {
      function()
        require("custom.agents").pick()
      end,
      "Pick agent",
    },

    -- Grouped under Space + w (Panel / Recent)
    ["<leader>w1"] = {
      function()
        require("custom.utils").focus_tree()
      end,
      "Focus file tree",
    },
    ["<leader>w2"] = {
      function()
        require("custom.utils").focus_editor()
      end,
      "Focus editor",
    },
    ["<leader>w3"] = {
      function()
        require("custom.utils").focus_terminal()
      end,
      "Focus terminal",
    },
    ["<leader>w4"] = {
      function()
        require("custom.agents").focus()
      end,
      "Focus agent",
    },
    ["<leader>w="] = { "<C-w>=", "Equalize splits" },
    ["<leader>wa"] = { "ggVG", "Select all" },
    ["<leader>wo"] = { "<cmd> Telescope oldfiles <CR>", "Recent files" },

    -- Direct VS Code-style shortcuts (no Space needed)
    ["<F1>"] = {
      function()
        require("custom.utils").toggle_help_popup()
      end,
      "Usage guide",
    },
    ["<C-s>"] = {
      function()
        require("custom.utils").smart_save()
      end,
      "Save file",
    },
    ["<C-z>"] = { "u", "Undo" },
    ["<C-p>"] = { "<cmd> Telescope find_files <CR>", "Find files" },
    ["<C-_>"] = {
      function()
        require("Comment.api").toggle.linewise.current()
      end,
      "Toggle comment",
    },
    ["<C-/>"] = {
      function()
        require("Comment.api").toggle.linewise.current()
      end,
      "Toggle comment",
    },
    ["<A-1>"] = {
      function()
        require("custom.utils").focus_tree()
      end,
      "Focus file tree",
    },
    ["<A-2>"] = {
      function()
        require("custom.utils").focus_editor()
      end,
      "Focus editor",
    },
    ["<A-3>"] = {
      function()
        require("custom.utils").focus_terminal()
      end,
      "Focus terminal",
    },
    ["<A-4>"] = {
      function()
        require("custom.agents").focus()
      end,
      "Focus agent",
    },
    ["<A-a>"] = {
      function()
        require("custom.agents").toggle()
      end,
      "Toggle agent sidebar",
    },
    ["<A-[>"] = {
      function()
        require("custom.agents").cycle(-1)
      end,
      "Previous agent",
    },
    ["<A-]>"] = {
      function()
        require("custom.agents").cycle(1)
      end,
      "Next agent",
    },
    ["<C-Left>"] = { "<C-w>h", "Window left" },
    ["<C-Down>"] = { "<C-w>j", "Window down" },
    ["<C-Up>"] = { "<C-w>k", "Window up" },
    ["<C-Right>"] = { "<C-w>l", "Window right" },
    ["<A-Up>"] = { "<cmd> m .-2 <CR>==", "Move line up" },
    ["<A-Down>"] = { "<cmd> m .+1 <CR>==", "Move line down" },
  },

  i = {
    ["<F1>"] = {
      function()
        vim.cmd "stopinsert"
        require("custom.utils").toggle_help_popup()
      end,
      "Usage guide",
    },
    ["<C-s>"] = {
      function()
        require("custom.utils").smart_save()
      end,
      "Save file",
    },
    ["<C-z>"] = { "<C-o>u", "Undo" },
    ["<A-Up>"] = { "<Esc><cmd> m .-2 <CR>==gi", "Move line up" },
    ["<A-Down>"] = { "<Esc><cmd> m .+1 <CR>==gi", "Move line down" },
    ["<A-1>"] = {
      function()
        require("custom.utils").focus_tree()
      end,
      "Focus file tree",
    },
    ["<A-2>"] = {
      function()
        require("custom.utils").focus_editor()
      end,
      "Focus editor",
    },
    ["<A-3>"] = {
      function()
        require("custom.utils").focus_terminal()
      end,
      "Focus terminal",
    },
    ["<A-4>"] = {
      function()
        require("custom.agents").focus()
      end,
      "Focus agent",
    },
    ["<A-a>"] = {
      function()
        require("custom.agents").toggle()
      end,
      "Toggle agent sidebar",
    },
    ["<A-[>"] = {
      function()
        require("custom.agents").cycle(-1)
      end,
      "Previous agent",
    },
    ["<A-]>"] = {
      function()
        require("custom.agents").cycle(1)
      end,
      "Next agent",
    },
  },

  v = {
    ["<C-_>"] = {
      "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<CR>",
      "Toggle comment",
    },
    ["<C-/>"] = {
      "<ESC><cmd>lua require('Comment.api').toggle.linewise(vim.fn.visualmode())<CR>",
      "Toggle comment",
    },
    ["<A-Up>"] = { ":m '<-2<CR>gv=gv", "Move selection up" },
    ["<A-Down>"] = { ":m '>+1<CR>gv=gv", "Move selection down" },
  },

  t = {
    ["<Esc><Esc>"] = { "<C-\\><C-n>", "Exit terminal mode" },
    ["<C-k>"] = { "<C-\\><C-n><C-w>k", "Window up" },
    ["<C-h>"] = { "<C-\\><C-n><C-w>h", "Window left" },
    ["<C-Up>"] = { "<C-\\><C-n><C-w>k", "Window up" },
    ["<C-Left>"] = { "<C-\\><C-n><C-w>h", "Window left" },
    ["<C-Right>"] = { "<C-\\><C-n><C-w>l", "Window right" },
    ["<A-1>"] = {
      function()
        require("custom.utils").focus_tree()
      end,
      "Focus file tree",
    },
    ["<A-2>"] = {
      function()
        require("custom.utils").focus_editor()
      end,
      "Focus editor",
    },
    ["<A-3>"] = {
      function()
        require("custom.utils").focus_terminal()
      end,
      "Focus terminal",
    },
    ["<A-4>"] = {
      function()
        require("custom.agents").focus()
      end,
      "Focus agent",
    },
    ["<A-a>"] = {
      function()
        require("custom.agents").toggle()
      end,
      "Toggle agent sidebar",
    },
    ["<A-[>"] = {
      function()
        require("custom.agents").cycle(-1)
      end,
      "Previous agent",
    },
    ["<A-]>"] = {
      function()
        require("custom.agents").cycle(1)
      end,
      "Next agent",
    },
  },
}

-- File Explorer (Left Sidebar)
M.nvimtree = {
  n = {
    ["<leader>e"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree" },
    ["<C-b>"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree" },
    ["<C-n>"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree" },
    ["<F2>"] = { "<cmd> NvimTreeToggle <CR>", "Toggle file tree" },
  },
}

-- Integrated Bottom Terminal
M.nvterm = {
  plugin = true,

  n = {
    ["<leader>t"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<C-\\>"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<A-j>"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<F4>"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
  },

  i = {
    ["<C-\\>"] = {
      function()
        vim.cmd "stopinsert"
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<A-j>"] = {
      function()
        vim.cmd "stopinsert"
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<F4>"] = {
      function()
        vim.cmd "stopinsert"
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
  },

  t = {
    ["<C-\\>"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<A-j>"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
    ["<F4>"] = {
      function()
        require("custom.utils").toggle_bottom_term()
      end,
      "Toggle terminal",
    },
  },
}

return M
