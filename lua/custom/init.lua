local autocmd = vim.api.nvim_create_autocmd
local opt = vim.opt

-- Tinh chỉnh hiển thị gần với VS Code, dễ nhìn
opt.relativenumber = false -- Số dòng thường (1, 2, 3...) thay vì số tương đối
opt.scrolloff = 5 -- Giữ khoảng đệm 5 dòng khi cuộn trang
opt.sidescrolloff = 8
opt.confirm = true -- Hỏi lưu trước khi thoát nếu file chưa lưu

-- Tự động mở cây thư mục bên trái + khôi phục tiến độ làm việc của dự án:
--   • `nvim` hoặc `nvim .` hoặc `nvim /duong/dan/du-an`:
--       - Tự khôi phục các tab & bố cục đã lưu của dự án đó (nếu có) + hiện cây thư mục bên trái
--       - Tự động lưu lại tiến độ khi thoát Neovim
--   • `nvim file.py`:
--       - Mở file tại dòng con trỏ cũ + hiện cây thư mục bên trái (không ghi đè session của dự án)
autocmd("VimEnter", {
  callback = function(data)
    if #vim.api.nvim_list_uis() == 0 then
      return
    end

    local ignored_ft = {
      gitcommit = true,
      gitrebase = true,
      help = true,
      man = true,
    }
    local ft = vim.bo[data.buf].filetype
    local bt = vim.bo[data.buf].buftype
    if ignored_ft[ft] or bt ~= "" then
      return
    end

    local is_dir = vim.fn.isdirectory(data.file) == 1
    local is_empty = data.file == "" and vim.fn.argc() == 0

    vim.schedule(function()
      local ok_tree, api = pcall(require, "nvim-tree.api")
      local session = require "custom.session"

      if is_dir or is_empty then
        if is_dir then
          vim.cmd.cd(data.file)
          if vim.bo.filetype ~= "NvimTree" then
            vim.cmd "enew"
          end
        end

        vim.g.project_session_active = true

        -- Nếu dự án đã từng lưu tiến độ -> tự khôi phục toàn bộ tab + cây thư mục bên trái
        if session.load() then
          return
        end

        -- Lần đầu mở dự án -> mở cây thư mục bên trái
        if ok_tree then
          api.tree.open()
        end
      else
        -- Mở sẵn 1 file cụ thể: hiện cây thư mục bên trái nhưng giữ con trỏ ở file code
        if ok_tree then
          api.tree.open { find_file = true }
          vim.cmd "wincmd p"
        end
      end
    end)
  end,
})

-- Tự động lưu tiến độ dự án (các tab đang mở, bố cục, vị trí con trỏ) trước khi thoát
autocmd("VimLeavePre", {
  callback = function()
    if #vim.api.nvim_list_uis() == 0 then
      return
    end
    if vim.g.project_session_active then
      require("custom.session").save()
    end
  end,
})

-- Tự động nhớ & nhảy lại đúng dòng con trỏ cũ khi mở bất kỳ file nào
autocmd("BufReadPost", {
  callback = function(args)
    local ignored_ft = {
      gitcommit = true,
      gitrebase = true,
      help = true,
      NvimTree = true,
    }
    if ignored_ft[vim.bo[args.buf].filetype] or vim.bo[args.buf].buftype ~= "" then
      return
    end

    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(args.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Cho phép bấm 1 phím `q` để đóng nhanh các cửa sổ phụ (help, man, quickfix, checkhealth...)
autocmd("FileType", {
  pattern = { "help", "man", "qf", "checkhealth", "lspinfo" },
  callback = function(args)
    vim.keymap.set("n", "q", "<cmd> close <CR>", { buffer = args.buf, silent = true })
  end,
})

-- Tự động đóng Neovim gọn gàng nếu chỉ còn lại mỗi cửa sổ cây thư mục NvimTree
autocmd("BufEnter", {
  nested = true,
  callback = function()
    local wins = vim.api.nvim_list_wins()
    if #wins == 1 and vim.bo.filetype == "NvimTree" then
      vim.cmd "quit"
    end
  end,
})

-- Auto-refresh file tree via lightweight fs_stat polling + autocmds
-- (avoids Linux inotify ENOSPC limits while still picking up changes from terminals)
do
  local uv = vim.uv or vim.loop
  local last_root = nil
  local last_git_dir = nil
  local last_mtimes = {}

  local function stat_stamp(path)
    local st = uv.fs_stat(path)
    if not st then
      return "missing"
    end
    local m = st.mtime or {}
    local c = st.ctime or {}
    return string.format("%d:%d:%d:%d", m.sec or 0, m.nsec or 0, c.sec or 0, c.nsec or 0)
  end

  local function collect_open_dirs(node, out)
    if type(node) ~= "table" or not node.absolute_path then
      return
    end
    out[node.absolute_path] = true
    if node.open and type(node.nodes) == "table" then
      for _, child in ipairs(node.nodes) do
        if child.open and type(child.nodes) == "table" then
          collect_open_dirs(child, out)
        end
      end
    end
  end

  local function sync_tree(force)
    if vim.v.exiting ~= vim.NIL then
      return
    end

    local mode = vim.fn.mode(1):sub(1, 1)
    if mode == "c" or mode == "r" then
      return
    end

    local ok, api = pcall(require, "nvim-tree.api")
    if not ok or not api.tree.is_visible() then
      return
    end

    local ok_nodes, root = pcall(api.tree.get_nodes)
    if not ok_nodes or type(root) ~= "table" or not root.absolute_path then
      return
    end

    if root.absolute_path ~= last_root then
      last_root = root.absolute_path
      last_mtimes = {}
      local found = vim.fs.find(".git", { path = last_root, upward = true })[1]
      last_git_dir = (found and vim.fn.isdirectory(found) == 1) and found or nil
    end

    local watched = {}
    collect_open_dirs(root, watched)
    if last_git_dir then
      watched[last_git_dir .. "/index"] = true
      watched[last_git_dir .. "/HEAD"] = true
    end

    local changed = false
    for path in pairs(watched) do
      local stamp = stat_stamp(path)
      if last_mtimes[path] ~= nil and last_mtimes[path] ~= stamp then
        changed = true
      end
      last_mtimes[path] = stamp
    end

    for path in pairs(last_mtimes) do
      if not watched[path] then
        last_mtimes[path] = nil
      end
    end

    if force or changed then
      pcall(api.tree.reload)
    end
  end

  autocmd({ "BufWritePost", "FocusGained", "TermLeave", "TermClose", "DirChanged" }, {
    callback = function()
      sync_tree(true)
    end,
  })

  autocmd("UIEnter", {
    once = true,
    callback = function()
      local tree_poll_timer = uv.new_timer()
      if not tree_poll_timer then
        return
      end

      tree_poll_timer:start(
        1000,
        1000,
        vim.schedule_wrap(function()
          sync_tree(false)
        end)
      )

      autocmd("VimLeavePre", {
        callback = function()
          if not tree_poll_timer:is_closing() then
            tree_poll_timer:stop()
            tree_poll_timer:close()
          end
        end,
      })
    end,
  })
end

-- Automatically open images/PDF/Office/video/audio with the system default app (e.g. from Telescope or :e)
autocmd("BufReadCmd", {
  pattern = {
    "*.png", "*.PNG", "*.jpg", "*.JPG", "*.jpeg", "*.JPEG", "*.gif", "*.GIF",
    "*.bmp", "*.BMP", "*.webp", "*.WEBP", "*.ico", "*.tif", "*.tiff", "*.heic", "*.HEIC", "*.avif",
    "*.pdf", "*.PDF", "*.doc", "*.docx", "*.DOCX", "*.xls", "*.xlsx", "*.XLSX", "*.ppt", "*.pptx", "*.PPTX",
    "*.odt", "*.ods", "*.odp", "*.epub",
    "*.mp4", "*.MP4", "*.mkv", "*.avi", "*.mov", "*.MOV", "*.webm", "*.wmv", "*.flv", "*.m4v",
    "*.mp3", "*.MP3", "*.wav", "*.WAV", "*.flac", "*.ogg", "*.m4a", "*.aac",
  },
  callback = function(args)
    local path = vim.api.nvim_buf_get_name(args.buf)
    if path == "" or vim.fn.filereadable(path) == 0 then
      return
    end
    require("custom.utils").open_external(path)
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(args.buf) then
        pcall(vim.api.nvim_buf_delete, args.buf, { force = true })
      end
    end)
  end,
})

-- Lệnh quản lý session thủ công (không làm rối menu Space)
vim.api.nvim_create_user_command("SessionSave", function()
  require("custom.session").save { force = true, reopen_tree = true, notify = true }
end, {})
vim.api.nvim_create_user_command("SessionRestore", function()
  require("custom.session").load { force = true, notify = true }
end, {})
vim.api.nvim_create_user_command("SessionDelete", function()
  require("custom.session").delete()
end, {})
