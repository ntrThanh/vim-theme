local M = {}

local state_dir = vim.fn.stdpath "state" .. "/agent_state"

-- Danh sách các AI Agent CLI (dễ thêm/bớt bất kỳ lúc nào)
M.agents = {
  {
    id = "claude",
    name = "Claude",
    bin = "claude",
    resume_cmd = "claude --continue || claude",
    fresh_cmd = "claude",
  },
  {
    id = "codex",
    name = "Codex",
    bin = "codex",
    resume_cmd = "codex resume --last || codex",
    fresh_cmd = "codex",
  },
  {
    id = "agy",
    name = "Agy",
    bin = "agy",
    resume_cmd = "agy --continue || agy",
    fresh_cmd = "agy",
  },
  {
    id = "opencode",
    name = "OpenCode",
    bin = "opencode",
    resume_cmd = "opencode --continue || opencode",
    fresh_cmd = "opencode",
  },
}

-- Trạng thái chạy trong phiên Neovim hiện tại:
-- buffers[id] = { buf = number, job_id = number, alive = boolean }
local buffers = {}
local sidebar_win = nil
local current_agent_id = nil

local function get_state_file()
  local cwd = vim.fs.normalize(vim.fn.getcwd())
  local encoded = cwd:gsub("[/\\: ]", "%%")
  return state_dir .. "/" .. encoded .. ".txt"
end

local function load_last_agent_id()
  local f = get_state_file()
  if vim.fn.filereadable(f) == 1 then
    local lines = vim.fn.readfile(f)
    if lines[1] and lines[1] ~= "" then
      for _, ag in ipairs(M.agents) do
        if ag.id == lines[1] then
          return ag.id
        end
      end
    end
  end
  -- Mặc định chọn agent đầu tiên có cài trên máy
  for _, ag in ipairs(M.agents) do
    if vim.fn.executable(ag.bin) == 1 then
      return ag.id
    end
  end
  return M.agents[1].id
end

local function save_last_agent_id(id)
  vim.fn.mkdir(state_dir, "p")
  pcall(vim.fn.writefile, { id }, get_state_file())
end

local function find_agent(id)
  for idx, ag in ipairs(M.agents) do
    if ag.id == id then
      return ag, idx
    end
  end
  return M.agents[1], 1
end

local function is_buf_alive(id)
  local entry = buffers[id]
  return entry ~= nil and entry.alive and entry.buf ~= nil and vim.api.nvim_buf_is_valid(entry.buf)
end

function M.is_open()
  return sidebar_win ~= nil and vim.api.nvim_win_is_valid(sidebar_win)
end

function M.get_win()
  return M.is_open() and sidebar_win or nil
end

--- Dựng thanh chọn Agent có thể click chuột ngay trên đầu sidebar bên phải
function M.build_winbar()
  local parts = { " " }
  for _, ag in ipairs(M.agents) do
    local is_active = (ag.id == current_agent_id)
    local dot = is_buf_alive(ag.id) and "*" or ""
    local label = string.format(" %s%s ", ag.name, dot)
    local hl = is_active and "%#TbLineBufOn#" or "%#TbLineBufOff#"
    local fn_name = "v:lua._agent_switch_" .. ag.id
    table.insert(parts, string.format("%%@%s@%s%s%%#Normal#%%X", fn_name, hl, label))
    table.insert(parts, " ")
  end

  table.insert(parts, "%=")
  table.insert(parts, "%@v:lua._agent_new_chat@%#Comment# [+New] %#Normal#%X")
  table.insert(parts, "%@v:lua._agent_hide@%#Comment# [x] %#Normal#%X ")
  return table.concat(parts)
end

local function refresh_winbar()
  if M.is_open() then
    vim.wo[sidebar_win].winbar = M.build_winbar()
  end
end

local function ensure_sidebar_win()
  if M.is_open() then
    vim.api.nvim_set_current_win(sidebar_win)
    return sidebar_win
  end

  local width = math.max(46, math.floor(vim.o.columns * 0.40))
  vim.cmd("botright " .. width .. "vsplit")
  sidebar_win = vim.api.nvim_get_current_win()

  vim.w[sidebar_win].is_agent_win = true
  vim.wo[sidebar_win].number = false
  vim.wo[sidebar_win].relativenumber = false
  vim.wo[sidebar_win].signcolumn = "no"
  vim.wo[sidebar_win].foldcolumn = "0"
  vim.wo[sidebar_win].winfixwidth = true
  vim.wo[sidebar_win].wrap = true

  return sidebar_win
end

local function spawn_agent_buf(agent, fresh)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].buflisted = false
  vim.bo[buf].bufhidden = "hide"
  vim.bo[buf].swapfile = false

  local win = ensure_sidebar_win()
  vim.api.nvim_win_set_buf(win, buf)

  if vim.fn.executable(agent.bin) ~= 1 then
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, {
      "",
      "  CLI '" .. agent.bin .. "' is not installed or not in PATH.",
      "  Install it first, then reopen this agent tab.",
    })
    vim.bo[buf].modifiable = false
    buffers[agent.id] = { buf = buf, job_id = nil, alive = false }
    return buf
  end

  local cmd = fresh and agent.fresh_cmd or agent.resume_cmd
  local shell = vim.o.shell ~= "" and vim.o.shell or "/bin/bash"
  local full_cmd = 'export PATH="$HOME/.local/bin:$HOME/.opencode/bin:$PATH"; ' .. cmd

  local job_id = vim.fn.termopen({ shell, "-c", full_cmd }, {
    cwd = vim.fn.getcwd(),
    on_exit = function()
      vim.schedule(function()
        local entry = buffers[agent.id]
        if entry and entry.buf == buf then
          entry.alive = false
          if M.is_open() and vim.api.nvim_win_get_buf(sidebar_win) == buf then
            pcall(vim.api.nvim_win_close, sidebar_win, true)
            sidebar_win = nil
          end
          if vim.api.nvim_buf_is_valid(buf) then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
          end
          buffers[agent.id] = nil
          refresh_winbar()
        end
      end)
    end,
  })

  vim.bo[buf].filetype = "agent_terminal"
  buffers[agent.id] = { buf = buf, job_id = job_id, alive = true }
  return buf
end

--- Mở (hoặc chuyển sang) một agent cụ thể trong sidebar bên phải.
--- Nếu agent đang chạy ở nền -> hiện lại nguyên màn hình cũ.
--- Nếu chưa chạy -> tự động resume session gần nhất của dự án.
function M.open(id, opts)
  opts = opts or {}
  vim.cmd "stopinsert"

  local target_id = id or current_agent_id or load_last_agent_id()
  local agent = find_agent(target_id)
  current_agent_id = agent.id
  save_last_agent_id(agent.id)

  -- Nếu yêu cầu phiên chat mới tinh (fresh) -> đóng phiên cũ của agent này trước
  if opts.fresh and is_buf_alive(agent.id) then
    local old = buffers[agent.id]
    if old.job_id then
      pcall(vim.fn.jobstop, old.job_id)
    end
    if vim.api.nvim_buf_is_valid(old.buf) then
      pcall(vim.api.nvim_buf_delete, old.buf, { force = true })
    end
    buffers[agent.id] = nil
  end

  local win = ensure_sidebar_win()
  if is_buf_alive(agent.id) then
    vim.api.nvim_win_set_buf(win, buffers[agent.id].buf)
  else
    spawn_agent_buf(agent, opts.fresh == true)
  end

  refresh_winbar()
  vim.cmd "startinsert"
end

--- Ẩn thanh Agent bên phải nhưng GIỮ NGUYÊN toàn bộ các agent đang chạy ở nền
function M.hide()
  if M.is_open() then
    vim.cmd "stopinsert"
    pcall(vim.api.nvim_win_close, sidebar_win, true)
    sidebar_win = nil
    return true
  end
  return false
end

--- Bật / Ẩn thanh Agent bên phải (Alt + a hoặc Space + a + a)
function M.toggle(id)
  if id and M.is_open() and current_agent_id ~= id then
    M.open(id)
    return
  end

  if M.is_open() then
    M.hide()
  else
    M.open(id)
  end
end

--- Đưa con trỏ vào thanh Agent bên phải (Alt + 4); nếu đang đóng thì mở lại agent gần nhất
function M.focus()
  if M.is_open() then
    vim.api.nvim_set_current_win(sidebar_win)
    vim.cmd "startinsert"
  else
    M.open()
  end
end

--- Chuyển sang agent kế tiếp / trước đó (Alt + ] / Alt + [)
function M.cycle(step)
  local active_id = current_agent_id or load_last_agent_id()
  local _, idx = find_agent(active_id)
  local next_idx = ((idx - 1 + step) % #M.agents) + 1
  M.open(M.agents[next_idx].id)
end

--- Bắt đầu cuộc trò chuyện mới tinh (không resume) cho agent đang mở
function M.new_chat()
  local target_id = current_agent_id or load_last_agent_id()
  M.open(target_id, { fresh = true })
end

--- Mở menu chọn agent nhanh
function M.pick()
  vim.cmd "stopinsert"
  local items = {}
  for _, ag in ipairs(M.agents) do
    local status = is_buf_alive(ag.id) and " (running)" or ""
    table.insert(items, { id = ag.id, label = ag.name .. status })
  end
  vim.ui.select(items, {
    prompt = "Select AI Agent:",
    format_item = function(item)
      return item.label
    end,
  }, function(choice)
    if choice then
      M.open(choice.id)
    end
  end)
end

-- Đăng ký callback click chuột cho winbar của sidebar bên phải
for _, ag in ipairs(M.agents) do
  _G["_agent_switch_" .. ag.id] = function()
    M.open(ag.id)
  end
end
_G._agent_new_chat = function()
  M.new_chat()
end
_G._agent_hide = function()
  M.hide()
end

return M
