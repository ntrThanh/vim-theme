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

-- Tự làm mới cây thư mục khi lưu file hoặc quay lại Neovim (thay cho inotify watcher)
autocmd({ "BufWritePost", "FocusGained" }, {
  callback = function()
    local ok, api = pcall(require, "nvim-tree.api")
    if ok and api.tree.is_visible() then
      pcall(api.tree.reload)
    end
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
