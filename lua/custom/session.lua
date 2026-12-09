local M = {}

local session_dir = vim.fn.stdpath "state" .. "/sessions"

-- Bỏ qua tự động lưu/khôi phục ở các thư mục hệ thống chung
local function is_ignored_dir(dir)
  local home = vim.fn.expand "~"
  local ignored = {
    ["/"] = true,
    ["/tmp"] = true,
    [home] = true,
  }
  return ignored[dir] == true
end

function M.get_session_file(dir)
  local cwd = vim.fs.normalize(dir or vim.fn.getcwd())
  local encoded = cwd:gsub("[/\\: ]", "%%")
  return session_dir .. "/" .. encoded .. ".vim"
end

local function list_real_file_bufs()
  local real = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted and vim.bo[buf].buftype == "" then
      local name = vim.api.nvim_buf_get_name(buf)
      if name ~= "" and vim.fn.isdirectory(name) == 0 then
        table.insert(real, buf)
      end
    end
  end
  return real
end

local function sync_tabufline()
  local real = list_real_file_bufs()
  if #real > 0 then
    vim.t.bufs = real
    pcall(vim.cmd, "redrawtabline")
  end
end

--- Lưu tiến độ làm việc của dự án hiện tại (các tab đang mở, chia khung, vị trí con trỏ)
function M.save(opts)
  opts = opts or {}
  local cwd = vim.fs.normalize(vim.fn.getcwd())

  if not opts.force and is_ignored_dir(cwd) then
    return false
  end

  local real_bufs = list_real_file_bufs()
  if #real_bufs == 0 then
    return false
  end

  -- Đóng NvimTree, Terminal và Agent Sidebar trước khi lưu để tránh tạo cửa sổ rỗng khi mở lại
  local tree_was_open = false
  local ok_tree, tree_api = pcall(require, "nvim-tree.api")
  if ok_tree and tree_api.tree.is_visible() then
    tree_was_open = true
    pcall(tree_api.tree.close)
  end

  local agent_was_open = false
  local ok_agents, agents = pcall(require, "custom.agents")
  if ok_agents and agents.is_open() then
    agent_was_open = true
    pcall(agents.hide)
  end

  local hidden_terms = {}
  local ok_term, nvterm_term = pcall(require, "nvterm.terminal")
  if ok_term then
    local active_terms = nvterm_term.list_active_terms() or {}
    for _, term in ipairs(active_terms) do
      table.insert(hidden_terms, term)
      pcall(nvterm_term.hide_term, term)
    end
  end

  -- Chỉ giữ lại các cửa sổ file thật khi lưu session
  vim.fn.mkdir(session_dir, "p")
  local session_file = M.get_session_file(cwd)
  vim.opt.sessionoptions = { "buffers", "curdir", "tabpages", "winsize", "folds", "globals" }

  local ok_save = pcall(vim.cmd, "silent! mksession! " .. vim.fn.fnameescape(session_file))

  -- Nếu lưu thủ công giữa chừng (không phải lúc thoát), mở lại cây thư mục, agent & terminal
  if opts.reopen_tree then
    if tree_was_open and ok_tree then
      pcall(tree_api.tree.open)
      pcall(vim.cmd, "wincmd p")
    end
    if agent_was_open and ok_agents then
      pcall(agents.open)
      pcall(vim.cmd, "stopinsert")
      pcall(vim.cmd, "wincmd p")
    end
    for _, term in ipairs(hidden_terms) do
      pcall(nvterm_term.show_term, term)
    end
    if #hidden_terms > 0 then
      pcall(vim.cmd, "stopinsert")
      pcall(vim.cmd, "wincmd p")
    end
  end

  if ok_save and opts.notify then
    vim.notify("Project session saved (" .. #real_bufs .. " tabs)", vim.log.levels.INFO)
  end

  return ok_save
end

--- Khôi phục tiến độ làm việc đã lưu của dự án hiện tại
function M.load(opts)
  opts = opts or {}
  local cwd = vim.fs.normalize(vim.fn.getcwd())

  if not opts.force and is_ignored_dir(cwd) then
    return false
  end

  local session_file = M.get_session_file(cwd)
  if vim.fn.filereadable(session_file) ~= 1 then
    if opts.notify then
      vim.notify("No saved session found for this project.", vim.log.levels.WARN)
    end
    return false
  end

  -- Đóng NvimTree tạm thời trước khi khôi phục để giữ bố cục sạch
  local ok_tree, tree_api = pcall(require, "nvim-tree.api")
  if ok_tree and tree_api.tree.is_visible() then
    pcall(tree_api.tree.close)
  end

  vim.cmd("silent! source " .. vim.fn.fnameescape(session_file))
  sync_tabufline()
  vim.g.project_session_active = true

  -- Mở lại cây thư mục bên trái và đưa con trỏ về đúng file code đang làm dở
  if ok_tree then
    pcall(tree_api.tree.open, { find_file = true })
    pcall(vim.cmd, "wincmd p")
  end

  if opts.notify then
    vim.notify("Project session restored.", vim.log.levels.INFO)
  end

  return true
end

--- Xóa tiến độ đã lưu của dự án hiện tại (reset về trắng)
function M.delete()
  local session_file = M.get_session_file()
  if vim.fn.filereadable(session_file) == 1 then
    vim.fn.delete(session_file)
    vim.g.project_session_active = false
    vim.notify("Saved project session deleted.", vim.log.levels.INFO)
  else
    vim.notify("No saved session found for this project.", vim.log.levels.WARN)
  end
end

return M
