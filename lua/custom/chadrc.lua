---@type ChadrcConfig
local M = {}

M.ui = {
  theme = "vscode_dark",

  -- Nền đen tuyền (#000000) cho toàn bộ giao diện (editor, cây thư mục, terminal, thanh tab, statusline)
  changed_themes = {
    all = {
      base_30 = {
        black = "#000000",
        darker_black = "#000000",
        black2 = "#0a0a0a",
        one_bg = "#111111",
        one_bg2 = "#191919",
        one_bg3 = "#222222",
        statusline_bg = "#000000",
        lightbg = "#141414",
        line = "#1f1f1f",
      },
      base_16 = {
        base00 = "#000000",
        base01 = "#0a0a0a",
      },
    },
  },

  hl_override = {
    Normal = { bg = "#000000" },
    NormalNC = { bg = "#000000" },
    NormalFloat = { bg = "#000000" },
    SignColumn = { bg = "#000000" },
    FoldColumn = { bg = "#000000" },
    CursorLine = { bg = "#0e0e0e" },
    NvimTreeNormal = { bg = "#000000" },
    NvimTreeNormalNC = { bg = "#000000" },
    NvimTreeEndOfBuffer = { fg = "#000000", bg = "#000000" },
    NvimTreeWinSeparator = { fg = "#1f1f1f", bg = "#000000" },
    NvimTreeRootFolder = { fg = "#d4d4d4", bold = true },
    NvimTreeGitNew = { fg = "#73c991" },
    NvimTreeGitDirty = { fg = "#e2c08d" },
    NvimTreeGitDeleted = { fg = "#c74e39" },
    NvimTreeGitRenamed = { fg = "#73c991" },
    WinSeparator = { fg = "#1f1f1f", bg = "#000000" },
    TblineFill = { bg = "#000000" },
    TbLineBufOff = { bg = "#000000" },
    TbLineBufOn = { bg = "#111111" },
    StatusLine = { bg = "#000000" },
    WinBar = { bg = "#000000" },
    WinBarNC = { bg = "#000000" },
  },

  -- Tắt màn hình chào để vào thẳng workspace (cây thư mục + editor) như VS Code
  nvdash = {
    load_on_startup = false,
  },

  -- Thanh trạng thái gọn kiểu VS Code ở dưới cùng
  statusline = {
    theme = "vscode_colored",
  },

  -- Thanh tab luôn hiển thị các file đang mở phía trên editor như VS Code
  tabufline = {
    enabled = true,
    lazyload = false,
  },
}

M.plugins = "custom.plugins"

M.mappings = require "custom.mappings"

return M
