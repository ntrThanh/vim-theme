local M = {}

--- Tìm cửa sổ soạn thảo chính (không phải NvimTree, không phải cửa sổ nổi)
local function find_editor_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local cfg = vim.api.nvim_win_get_config(win)
    local buf = vim.api.nvim_win_get_buf(win)
    local ft = vim.bo[buf].filetype
    local bt = vim.bo[buf].buftype
    if cfg.relative == "" and ft ~= "NvimTree" and bt ~= "terminal" then
      return win
    end
  end
  return nil
end

--- Bật / Ẩn terminal phía dưới chuẩn bố cục VS Code:
--- Cây thư mục luôn chiếm hết chiều cao bên trái, terminal mở phía dưới khung editor bên phải.
function M.toggle_bottom_term()
  local nvterm_term = require "nvterm.terminal"

  -- Nếu đang đứng trong NvimTree hoặc thanh Agent bên phải: chuyển sang khung editor trước
  if vim.bo.filetype == "NvimTree" or vim.w.is_agent_win then
    local editor_win = find_editor_win()
    if editor_win then
      vim.api.nvim_set_current_win(editor_win)
    else
      vim.cmd "rightbelow vnew"
    end
  end

  nvterm_term.toggle "horizontal"
end

--- Bật / Ẩn terminal nổi ở giữa màn hình (dự phòng khi cần)
function M.toggle_float_term()
  require("nvterm.terminal").toggle "float"
end

--- Nhảy thẳng vào Cây thư mục bên trái (Alt + 1)
function M.focus_tree()
  vim.cmd "stopinsert"
  require("nvim-tree.api").tree.open()
end

--- Nhảy thẳng vào khung soạn thảo code (Alt + 2)
function M.focus_editor()
  vim.cmd "stopinsert"
  local editor_win = find_editor_win()
  if editor_win then
    vim.api.nvim_set_current_win(editor_win)
  else
    vim.cmd "rightbelow vnew"
  end
end

--- Nhảy thẳng vào Terminal bên dưới (Alt + 3) — bỏ qua khung Agent bên phải
function M.focus_terminal()
  vim.cmd "stopinsert"
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].buftype == "terminal" and not vim.w[win].is_agent_win then
      vim.api.nvim_set_current_win(win)
      vim.cmd "startinsert"
      return
    end
  end
  M.toggle_bottom_term()
end

--- Lưu file sang đường dẫn bất kỳ (mặc định mở sẵn tại thư mục dự án, hỗ trợ Tab gợi ý & tự tạo thư mục cha)
function M.save_as()
  if vim.bo.buftype ~= "" then
    vim.notify("Không thể lưu cửa sổ này (bấm Alt+2 để chuyển về khung soạn thảo)", vim.log.levels.WARN)
    return
  end

  local current = vim.api.nvim_buf_get_name(0)
  local default_path = current ~= "" and current or (vim.fn.getcwd() .. "/")

  vim.ui.input({
    prompt = "Save file as (Tab để gợi ý, Esc để hủy): ",
    default = default_path,
    completion = "file",
  }, function(input)
    if not input or vim.trim(input) == "" then
      return
    end

    local target = vim.fn.expand(vim.trim(input))
    if vim.fn.isdirectory(target) == 1 then
      vim.notify("Đường dẫn là thư mục, hãy nhập kèm tên file (ví dụ: " .. target .. "/Hello.java)", vim.log.levels.WARN)
      return
    end

    local parent = vim.fn.fnamemodify(target, ":h")
    if parent ~= "" and vim.fn.isdirectory(parent) == 0 then
      vim.fn.mkdir(parent, "p")
    end

    local ok, err = pcall(vim.cmd.saveas, { args = { target }, bang = true })
    if not ok then
      vim.notify("Lưu file thất bại: " .. tostring(err), vim.log.levels.ERROR)
      return
    end

    vim.cmd "filetype detect"
    local ok_tree, api = pcall(require, "nvim-tree.api")
    if ok_tree and api.tree.is_visible() then
      pcall(api.tree.reload)
    end
    vim.notify("Đã lưu: " .. target, vim.log.levels.INFO)
  end)
end

--- Lưu thông minh giống VS Code: đã có tên thì lưu ngay, file mới (No Name) thì hỏi đường dẫn lưu
function M.smart_save()
  if vim.bo.buftype ~= "" then
    vim.notify("Không thể lưu cửa sổ này (bấm Alt+2 để chuyển về khung soạn thảo)", vim.log.levels.WARN)
    return
  end

  local current = vim.api.nvim_buf_get_name(0)
  if current == "" then
    if vim.fn.mode():sub(1, 1) == "i" then
      vim.cmd "stopinsert"
    end
    vim.schedule(function()
      M.save_as()
    end)
    return
  end

  local ok, err = pcall(vim.cmd.write)
  if not ok then
    vim.notify("Lưu file thất bại: " .. tostring(err), vim.log.levels.ERROR)
  end
end

local help_win = nil

--- Bật / Tắt bảng tra cứu nhanh phím tắt tiếng Việt dạng cửa sổ nổi (F1 hoặc Space + ?)
function M.toggle_help_popup()
  if help_win and vim.api.nvim_win_is_valid(help_win) then
    vim.api.nvim_win_close(help_win, true)
    help_win = nil
    return
  end

  local lines = {
    "  1. MODES (HOW TO TYPE & EDIT)",
    "  ------------------------------------------------------------------------",
    "  i  /  a                          Start typing (Insert mode)",
    "  o                                New line below and start typing",
    "  Esc                              Back to command mode (Normal mode)",
    "  v  /  V                          Select text (Visual / Visual Line)",
    "",
    "  2. EVERYDAY WORKSPACE (PRESS SPACE FOR QUICK MENU)",
    "  ------------------------------------------------------------------------",
    "  Space + e  | Ctrl + b | F2       Toggle file tree (left)",
    "  Space + t  | Ctrl + \\ | F4       Toggle bottom terminal (all modes)",
    "  Space + a  | Alt + a             AI Agents sidebar on right (Claude/Codex/Agy/OpenCode)",
    "  Space + s  | Ctrl + s            Save file (asks path if No Name)",
    "  Space + S                        Save As (project folder or any path)",
    "  Space + f  | Ctrl + p            Find files in project",
    "  Space + g                        Find text in project (grep)",
    "  Space + v  / Space + h           Split vertical / Split horizontal",
    "  Space + x                        Close current tab",
    "  Space + q  / Space + Q           Quit window / Quit all",
    "",
    "  3. EDITING TEXT (Normal mode)",
    "  ------------------------------------------------------------------------",
    "  Space + u  | Ctrl + z | u        Undo",
    "  Space + r  | Ctrl + r            Redo",
    "  Space + /  | Ctrl + /            Comment / uncomment line or selection",
    "  Space + y  / Space + w + a       Copy whole file / Select all",
    "  dd  |  yy  |  p                  Cut line  |  Copy line  |  Paste",
    "  Alt + Up / Down                  Move line or selection up / down",
    "  /word + Enter  (n / N)           Search in file (next / previous)",
    "  :%s/old/new/gc + Enter           Find and replace in file (with confirm)",
    "",
    "  4. SWITCHING PANELS, TABS & AI AGENTS",
    "  ------------------------------------------------------------------------",
    "  Alt + 1 / 2 / 3 / 4              Focus: Tree | Editor | Terminal | Agent",
    "  Alt + a  |  Alt + [ / ]          Toggle Agent bar | Switch Agent tab",
    "  Ctrl + Arrows  (or Ctrl+h/j/k/l) Move between panels directionally",
    "  Tab  /  Shift + Tab              Next / previous open tab",
    "  Space + w -> 1 / 2 / 3 / 4 / = / o  Focus panel, equalize splits, recent",
    "",
    "  5. INSIDE FILE TREE, TERMINAL & AGENTS",
    "  ------------------------------------------------------------------------",
    "  Tree: Enter (open) | a (new file, add / for folder) | r (rename) | d (del)",
    "  Tree: R (refresh tree) | H (toggle dotfiles)",
    "  Term: Ctrl+\\ or F4 (hide) | Alt+2 (to editor) | Esc Esc (scroll/copy)",
    "  Agent: Click top bar or Space+a (c:Claude x:Codex g:Agy o:OpenCode n:New)",
    "  Auto-session: project tabs, cursor & agent chats auto-resume on reopen",
    "",
    "  6. COMMON COMMANDS (Press Esc -> type :command -> Enter)",
    "  ------------------------------------------------------------------------",
    "  :w                               Save current file",
    "  :w path/file.ext                 Save / Save As (e.g. :w Hello.java)",
    "  :wa                              Save all open files",
    "  :wq  |  :x                       Save and quit current window",
    "  :q   |  :q!                      Quit window | Force quit (no save)",
    "  :qa  |  :qa!                     Quit all    | Force quit all (no save)",
    "  :e path/file.ext                 Open existing or create new file",
    "  :enew                            New empty file (No Name)",
    "  :cd /path/to/folder              Change project root directory",
    "  :pwd                             Show current project directory",
    "  :%s/old/new/g   (or /gc)         Replace all in file (c = confirm)",
    "  :noh                             Clear search highlight",
    "  :<number>       (e.g. :42)       Jump to specific line number",
    "  :!cmd           (e.g. :!ls)      Run a quick shell command",
    "  :SessionSave / :SessionRestore   Save or restore project session",
    "  :SessionDelete                   Delete saved session for this project",
    "  :Lazy  |  :Mason  | :checkhealth Plugins | LSP tools | Health check",
  }

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = "markdown"

  local width = math.min(82, vim.o.columns - 4)
  local height = math.min(#lines, vim.o.lines - 4)
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  help_win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
    title = " NEOVIM USAGE GUIDE (j/k scroll | q / Esc / F1 close) ",
    title_pos = "center",
  })

  vim.wo[help_win].cursorline = true
  vim.wo[help_win].wrap = false

  local close = function()
    if help_win and vim.api.nvim_win_is_valid(help_win) then
      vim.api.nvim_win_close(help_win, true)
    end
    help_win = nil
  end

  for _, key in ipairs { "q", "<Esc>", "<F1>" } do
    vim.keymap.set("n", key, close, { buffer = buf, silent = true, nowait = true })
  end
end

return M
