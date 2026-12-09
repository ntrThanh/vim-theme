local M = {}

local uv = vim.uv or vim.loop

--- File extensions that cannot be edited in terminal -> open with system default app
M.external_extensions = {
  -- Images
  png = true, jpg = true, jpeg = true, gif = true, bmp = true,
  webp = true, ico = true, svg = true, tif = true, tiff = true,
  heic = true, heif = true, avif = true, psd = true,
  -- Documents / Office / PDF
  pdf = true, doc = true, docx = true, xls = true, xlsx = true,
  ppt = true, pptx = true, odt = true, ods = true, odp = true,
  epub = true, djvu = true,
  -- Video
  mp4 = true, mkv = true, avi = true, mov = true, webm = true,
  wmv = true, flv = true, m4v = true, mpg = true, mpeg = true, ["3gp"] = true,
  -- Audio
  mp3 = true, wav = true, flac = true, ogg = true, m4a = true,
  aac = true, wma = true, opus = true,
  -- Binaries / archives / fonts / ML models
  zip = true, rar = true, ["7z"] = true, tar = true, gz = true,
  bz2 = true, xz = true, deb = true, rpm = true, iso = true,
  exe = true, dll = true, so = true, dylib = true, bin = true,
  pyc = true, class = true, jar = true,
  onnx = true, pt = true, pth = true, ckpt = true, safetensors = true,
  h5 = true, hdf5 = true, pkl = true, pickle = true, npy = true, npz = true,
  db = true, sqlite = true, sqlite3 = true,
  ttf = true, otf = true, woff = true, woff2 = true,
}

--- Check whether a file should be opened externally (by extension or binary NUL byte)
function M.is_external_file(path, check_binary)
  if not path or path == "" then
    return false
  end

  local ext = vim.fn.fnamemodify(path, ":e"):lower()
  if ext ~= "" and M.external_extensions[ext] then
    return true
  end

  if check_binary ~= false then
    local st = uv.fs_stat(path)
    if st and st.type == "file" and st.size > 0 then
      local fd = uv.fs_open(path, "r", 438)
      if fd then
        local chunk = uv.fs_read(fd, math.min(st.size, 1024), 0)
        uv.fs_close(fd)
        if chunk and chunk:find("\0", 1, true) then
          return true
        end
      end
    end
  end

  return false
end

--- Open file with the system default application (xdg-open on Linux)
function M.open_external(path)
  if not path or path == "" then
    return
  end

  local _, err = vim.ui.open(path)
  if err then
    vim.notify("Failed to open with system app: " .. tostring(err), vim.log.levels.ERROR)
    return
  end

  vim.notify("Opened with system app: " .. vim.fn.fnamemodify(path, ":t"), vim.log.levels.INFO)
end

local function get_tree_target_dir(api)
  local node = api.tree.get_node_under_cursor()
  if not node or not node.absolute_path then
    local root = api.tree.get_nodes()
    return root and root.absolute_path or vim.fn.getcwd()
  end
  if node.type == "directory" then
    return node.absolute_path
  end
  return (node.parent and node.parent.absolute_path) or vim.fn.fnamemodify(node.absolute_path, ":h")
end

local function clear_tree_clipboard_silent()
  local ok_core, core = pcall(require, "nvim-tree.core")
  local explorer = ok_core and core.get_explorer and core.get_explorer() or nil
  if explorer and explorer.clipboard and explorer.clipboard.data then
    explorer.clipboard.data.copy = {}
    explorer.clipboard.data.cut = {}
  end
end

local function has_tree_clipboard()
  local ok_core, core = pcall(require, "nvim-tree.core")
  local explorer = ok_core and core.get_explorer and core.get_explorer() or nil
  if not (explorer and explorer.clipboard and explorer.clipboard.data) then
    return false
  end
  return (#explorer.clipboard.data.copy > 0) or (#explorer.clipboard.data.cut > 0)
end

local function url_decode(str)
  return (str:gsub("%%(%x%x)", function(hex)
    return string.char(tonumber(hex, 16))
  end))
end

local function copy_path_recursive(src, dst)
  local st, err = uv.fs_stat(src)
  if not st then
    return false, err
  end
  if st.type == "file" then
    return uv.fs_copyfile(src, dst)
  elseif st.type == "directory" then
    local ok, mk_err = uv.fs_mkdir(dst, st.mode or 493)
    if not ok then
      return false, mk_err
    end
    local handle, scan_err = uv.fs_scandir(src)
    if not handle then
      return false, scan_err
    end
    while true do
      local name = uv.fs_scandir_next(handle)
      if not name then
        break
      end
      local ok_child, child_err = copy_path_recursive(src .. "/" .. name, dst .. "/" .. name)
      if not ok_child then
        return false, child_err
      end
    end
    return true
  end
  return false, "unsupported file type"
end

local function unique_dest_path(dir, name)
  local dest = dir .. "/" .. name
  if not uv.fs_stat(dest) then
    return dest
  end
  local stem = vim.fn.fnamemodify(name, ":r")
  local ext = vim.fn.fnamemodify(name, ":e")
  local i = 1
  while true do
    local candidate_name = ext ~= "" and string.format("%s_copy%d.%s", stem, i, ext)
      or string.format("%s_copy%d", name, i)
    local candidate = dir .. "/" .. candidate_name
    if not uv.fs_stat(candidate) then
      return candidate
    end
    i = i + 1
  end
end

local function paste_from_system_clipboard(target_dir, api)
  local raw = vim.fn.getreg "+"
  if not raw or vim.trim(raw) == "" then
    return false
  end

  local sources = {}
  for line in raw:gmatch "[^\r\n]+" do
    local p = vim.trim(line)
    if p:match "^file://" then
      p = url_decode(p:gsub("^file://", ""))
    end
    if p ~= "" and uv.fs_stat(p) then
      table.insert(sources, p)
    end
  end

  if #sources == 0 then
    return false
  end

  local pasted_last = nil
  for _, src in ipairs(sources) do
    local base = vim.fn.fnamemodify(src:gsub("/+$", ""), ":t")
    local dest = unique_dest_path(target_dir, base)
    local ok, err = copy_path_recursive(src, dest)
    if ok then
      pasted_last = dest
    else
      vim.notify("Failed to paste (" .. base .. "): " .. tostring(err), vim.log.levels.ERROR)
    end
  end

  if pasted_last then
    pcall(api.tree.reload)
    pcall(api.tree.find_file, { buf = pasted_last, open = false })
    vim.notify("Pasted into: " .. target_dir, vim.log.levels.INFO)
    return true
  end

  return false
end

--- Attach VS Code-style keymaps to NvimTree
function M.nvim_tree_on_attach(bufnr)
  local api = require "nvim-tree.api"
  api.config.mappings.default_on_attach(bufnr)

  local function opts(desc)
    return {
      desc = "nvim-tree: " .. desc,
      buffer = bufnr,
      noremap = true,
      silent = true,
      nowait = true,
    }
  end

  -- Smart open: media/PDF/Office/binary -> system default app, text -> Neovim editor
  local function smart_open()
    local node = api.tree.get_node_under_cursor()
    if not node then
      return
    end
    if node.type == "directory" then
      api.node.open.edit()
      return
    end
    local path = node.link_to or node.absolute_path
    if path and M.is_external_file(path, true) then
      M.open_external(path)
      return
    end
    api.node.open.edit()
  end

  vim.keymap.set("n", "<CR>", smart_open, opts "Open (auto system app for media/binary)")
  vim.keymap.set("n", "o", smart_open, opts "Open (auto system app for media/binary)")
  vim.keymap.set("n", "<2-LeftMouse>", smart_open, opts "Open (auto system app for media/binary)")

  -- VS Code-style Copy / Cut / Paste on selected file or folder
  vim.keymap.set("n", "<C-c>", function()
    local node = api.tree.get_node_under_cursor()
    if not node or node.name == ".." then
      return
    end
    clear_tree_clipboard_silent()
    api.fs.copy.node()
  end, opts "Copy file/folder (VS Code style)")

  vim.keymap.set("x", "<C-c>", api.fs.copy.node, opts "Copy selected files/folders")

  vim.keymap.set("n", "<C-x>", function()
    local node = api.tree.get_node_under_cursor()
    if not node or node.name == ".." then
      return
    end
    clear_tree_clipboard_silent()
    api.fs.cut()
  end, opts "Cut file/folder (VS Code style)")

  vim.keymap.set("x", "<C-x>", api.fs.cut, opts "Cut selected files/folders")

  vim.keymap.set("n", "<C-v>", function()
    if has_tree_clipboard() then
      api.fs.paste()
      vim.schedule(function()
        pcall(api.tree.reload)
      end)
      return
    end

    local target_dir = get_tree_target_dir(api)
    if not paste_from_system_clipboard(target_dir, api) then
      vim.notify("Nothing to paste (press Ctrl+c or Ctrl+x on a file/folder first)", vim.log.levels.INFO)
    end
  end, opts "Paste into selected folder (VS Code style)")

  -- Create a new file inside the selected folder (n) and open it in the editor
  vim.keymap.set("n", "n", function()
    local target_dir = get_tree_target_dir(api)
    local dir_label = vim.fn.fnamemodify(target_dir, ":t")
    vim.ui.input({ prompt = "New file in " .. dir_label .. "/: " }, function(input)
      if not input or vim.trim(input) == "" then
        return
      end
      local rel = vim.trim(input):gsub("^/+", "")
      if rel == "" then
        return
      end
      local target = target_dir .. "/" .. rel
      if target:sub(-1) == "/" then
        vim.fn.mkdir(target:gsub("/+$", ""), "p")
        pcall(api.tree.reload)
        vim.notify("Created folder: " .. rel, vim.log.levels.INFO)
        return
      end
      if uv.fs_stat(target) then
        vim.notify("File already exists: " .. rel, vim.log.levels.WARN)
        return
      end
      local parent = vim.fn.fnamemodify(target, ":h")
      if parent ~= "" and vim.fn.isdirectory(parent) == 0 then
        vim.fn.mkdir(parent, "p")
      end
      local fd, err = uv.fs_open(target, "w", 420)
      if not fd then
        vim.notify("Failed to create file: " .. tostring(err), vim.log.levels.ERROR)
        return
      end
      uv.fs_close(fd)
      pcall(api.tree.reload)
      pcall(api.tree.find_file, { buf = target, open = false })
      -- Open newly created file directly in the editor
      if M.is_external_file(target, false) then
        M.open_external(target)
      else
        M.focus_editor()
        vim.cmd.edit(vim.fn.fnameescape(target))
      end
    end)
  end, opts "New File in current folder")

  -- Create a new folder inside the selected folder (N)
  vim.keymap.set("n", "N", function()
    local target_dir = get_tree_target_dir(api)
    local dir_label = vim.fn.fnamemodify(target_dir, ":t")
    vim.ui.input({ prompt = "New folder in " .. dir_label .. "/: " }, function(input)
      if not input or vim.trim(input) == "" then
        return
      end
      local rel = vim.trim(input):gsub("^/+", ""):gsub("/+$", "")
      if rel == "" then
        return
      end
      local target = target_dir .. "/" .. rel
      if uv.fs_stat(target) then
        vim.notify("Folder already exists: " .. rel, vim.log.levels.WARN)
        return
      end
      vim.fn.mkdir(target, "p")
      pcall(api.tree.reload)
      pcall(api.tree.find_file, { buf = target, open = false })
      vim.notify("Created folder: " .. rel, vim.log.levels.INFO)
    end)
  end, opts "New Folder in current folder")
end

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

--- Save file to any path (defaults to current project folder, supports Tab completion and auto-creates parent dirs)
function M.save_as()
  if vim.bo.buftype ~= "" then
    vim.notify("Cannot save this buffer (press Alt+2 to focus the editor)", vim.log.levels.WARN)
    return
  end

  local current = vim.api.nvim_buf_get_name(0)
  local default_path = current ~= "" and current or (vim.fn.getcwd() .. "/")

  vim.ui.input({
    prompt = "Save file as (Tab to complete, Esc to cancel): ",
    default = default_path,
    completion = "file",
  }, function(input)
    if not input or vim.trim(input) == "" then
      return
    end

    local target = vim.fn.expand(vim.trim(input))
    if vim.fn.isdirectory(target) == 1 then
      vim.notify("Path is a directory; include a filename (e.g. " .. target .. "/Hello.java)", vim.log.levels.WARN)
      return
    end

    local parent = vim.fn.fnamemodify(target, ":h")
    if parent ~= "" and vim.fn.isdirectory(parent) == 0 then
      vim.fn.mkdir(parent, "p")
    end

    local ok, err = pcall(vim.cmd.saveas, { args = { target }, bang = true })
    if not ok then
      vim.notify("Failed to save file: " .. tostring(err), vim.log.levels.ERROR)
      return
    end

    vim.cmd "filetype detect"
    local ok_tree, api = pcall(require, "nvim-tree.api")
    if ok_tree and api.tree.is_visible() then
      pcall(api.tree.reload)
    end
    vim.notify("Saved: " .. target, vim.log.levels.INFO)
  end)
end

--- Smart save like VS Code: saves immediately if named, prompts for path if unnamed (No Name)
function M.smart_save()
  if vim.bo.buftype ~= "" then
    vim.notify("Cannot save this buffer (press Alt+2 to focus the editor)", vim.log.levels.WARN)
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
    vim.notify("Failed to save file: " .. tostring(err), vim.log.levels.ERROR)
  end
end

local help_win = nil

--- Toggle floating quick-reference guide (F1 or Space + ?)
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
    "  Tree: Enter / Double-Click       Open file (images/PDF/Office -> system app)",
    "  Tree: n (new file) | N (new folder) | a (create file or folder/)",
    "  Tree: Ctrl+c (copy) | Ctrl+x (cut) | Ctrl+v (paste into selected folder)",
    "  Tree: r (rename) | d or Del (delete) | s (force system app) | R (refresh)",
    "  Tree: H (toggle dotfiles) | f (live filter) | F (clear filter)",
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
