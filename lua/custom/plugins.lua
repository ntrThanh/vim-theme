local plugins = {
  -- Cây thư mục bên trái giống Explorer của VS Code
  {
    "nvim-tree/nvim-tree.lua",
    lazy = false,
    opts = function()
      local conf = require "plugins.configs.nvimtree"

      conf.view.side = "left"
      conf.view.width = 32
      conf.view.preserve_window_proportions = true
      conf.on_attach = require("custom.utils").nvim_tree_on_attach

      -- Tắt fs_event watcher để tránh lỗi tràn giới hạn inotify (ENOSPC) trên Linux
      conf.filesystem_watchers = {
        enable = false,
      }

      conf.git = {
        enable = true,
        ignore = false,
      }

      conf.update_focused_file = {
        enable = true,
        update_root = false,
      }

      conf.actions = conf.actions or {}
      conf.actions.open_file = conf.actions.open_file or {}
      conf.actions.open_file.resize_window = false

      -- Hiển thị tên thư mục dự án ở đầu cây + ký hiệu Git (U, M, A, D) phía bên phải giống VS Code
      conf.renderer.root_folder_label = ":t"
      conf.renderer.highlight_git = true
      conf.renderer.indent_markers = {
        enable = true,
      }
      conf.renderer.icons.git_placement = "after"
      conf.renderer.icons.show.git = true
      conf.renderer.icons.glyphs.git = {
        unstaged = "M",
        staged = "A",
        unmerged = "!",
        renamed = "R",
        untracked = "U",
        deleted = "D",
        ignored = "◌",
      }

      return conf
    end,
  },

  -- Terminal tích hợp phía dưới như VS Code
  {
    "zbirenbaum/nvterm",
    opts = {
      terminals = {
        type_opts = {
          horizontal = {
            location = "rightbelow",
            split_ratio = 0.3, -- Chiếm 30% chiều cao bên dưới editor
          },
          vertical = {
            location = "rightbelow",
            split_ratio = 0.45,
          },
          float = {
            relative = "editor",
            row = 0.15,
            col = 0.15,
            width = 0.7,
            height = 0.7,
            border = "rounded",
          },
        },
      },
      behavior = {
        autoclose_on_quit = {
          enabled = true,
          confirm = false,
        },
        close_on_exit = true,
        auto_insert = true,
      },
    },
  },

  -- Which-key: clean English labels, no icons when pressing Space
  {
    "folke/which-key.nvim",
    opts = {
      show_help = false,
      show_keys = false,
      icons = {
        mappings = false,
        breadcrumb = ">",
        separator = "->",
        group = "+",
        keys = {
          Up = "Up ",
          Down = "Down ",
          Left = "Left ",
          Right = "Right ",
          C = "Ctrl-",
          M = "Alt-",
          D = "Cmd-",
          S = "Shift-",
          CR = "Enter",
          Esc = "Esc",
          Space = "Space",
          Tab = "Tab",
        },
      },
      spec = {
        { "<leader>a", group = "AI Agents" },
        { "<leader>w", group = "Window / Panel" },
      },
    },
  },
}

return plugins
