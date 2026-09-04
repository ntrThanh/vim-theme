-- Tự động mở cây thư mục bên trái khi mở Vim bằng một thư mục (ví dụ: vim . hoặc vim /duong/dan)
local function open_nvim_tree(data)
  local is_dir = vim.fn.isdirectory(data.file) == 1

  if is_dir then
    vim.cmd.cd(data.file)
    require("nvim-tree.api").tree.open()
  end
end

vim.api.nvim_create_autocmd({ "VimEnter" }, { callback = open_nvim_tree })
