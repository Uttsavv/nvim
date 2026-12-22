vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Plugins
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      vim.schedule(function() vim.cmd("TSUpdate") end)
    end
  end,
})

vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/folke/which-key.nvim",
  "https://github.com/nvim-mini/mini.pairs",
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
})

require("which-key").setup({ delay = 300 })
require("mini.pairs").setup()

require("nvim-treesitter").install({ "java", "xml", "json", "yaml", "bash", "lua", "markdown" })
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    if pcall(vim.treesitter.start, args.buf) then
      vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("gitsigns").setup({
  on_attach = function(buf)
    local gs = require("gitsigns")
    local function m(lhs, rhs, desc) vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc }) end
    m("]h", function() gs.nav_hunk("next") end, "Next git hunk")
    m("[h", function() gs.nav_hunk("prev") end, "Prev git hunk")
    m("<leader>hp", gs.preview_hunk, "Preview hunk")
    m("<leader>hr", gs.reset_hunk, "Reset hunk")
    m("<leader>hb", gs.blame_line, "Blame line")
  end,
})

pcall(function() require("vim._core.ui2").enable({}) end)
vim.cmd.packadd("nvim.undotree")
vim.cmd.packadd("nvim.difftool")

-- Options
local o = vim.opt
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.scrolloff = 8
o.wrap = false
o.splitright = true
o.splitbelow = true
o.winborder = "rounded"

o.expandtab = true
o.tabstop = 4
o.shiftwidth = 4
o.smartindent = true

o.ignorecase = true
o.smartcase = true
o.inccommand = "split"

o.clipboard = "unnamedplus"
o.undofile = true
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

o.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
o.wildmode = "noselect:lastused,full"
o.wildoptions = { "pum", "fuzzy" }
o.wildcharm = vim.keycode("<C-z>")

vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function() vim.fn.wildtrigger() end,
})
vim.keymap.set("c", "<Up>", function() return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>" end, { expr = true })
vim.keymap.set("c", "<Down>", function() return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>" end, { expr = true })

vim.cmd.colorscheme("tokyonight-night")

-- Find & grep
local file_cache
function _G.FdFind(arg, _)
  file_cache = file_cache
    or vim.fn.systemlist({ "fd", "--type", "f", "--hidden", "--exclude", ".git" })
  return arg == "" and file_cache or vim.fn.matchfuzzy(file_cache, arg)
end
o.findfunc = "v:lua.FdFind"
vim.api.nvim_create_autocmd("CmdlineEnter", {
  callback = function() file_cache = nil end,
})

o.grepprg = "rg --vimgrep --smart-case --hidden -g !.git"
o.grepformat = "%f:%l:%c:%m"

vim.g.netrw_banner = 0

-- Keymaps
local map = vim.keymap.set

map("n", "-", vim.cmd.Explore, { desc = "File explorer (current dir)" })
map("n", "<leader>pv", vim.cmd.Explore, { desc = "File explorer" })
map("n", "<leader>ff", ":find ", { desc = "Find file (fuzzy)" })
map("n", "<leader>fb", ":buffer <C-z>", { desc = "Switch buffer" })
map("n", "<leader>fr", "<cmd>browse oldfiles<CR>", { desc = "Recent files" })
map("n", "<leader>fg", function()
  local q = vim.fn.input("Grep > ")
  if q ~= "" then
    vim.cmd("silent grep! " .. vim.fn.shellescape(q))
    vim.cmd("copen")
  end
end, { desc = "Grep project" })
map("n", "<leader>fw", function()
  vim.cmd("silent grep! " .. vim.fn.shellescape(vim.fn.expand("<cword>")))
  vim.cmd("copen")
end, { desc = "Grep word under cursor" })

map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<", "<gv")
map("v", ">", ">gv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("n", "<leader>x", function()
  if not pcall(vim.cmd.close) then vim.notify("Last window: use :q to quit") end
end, { desc = "Close split" })

map("n", "<leader>u", "<cmd>Undotree<CR>", { desc = "Undo tree" })

local term_buf
local function toggle_terminal()
  local win = term_buf and vim.fn.bufwinid(term_buf) or -1
  if win ~= -1 then return vim.api.nvim_win_hide(win) end
  vim.cmd("botright 12split")
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
    vim.cmd.startinsert()
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
    vim.api.nvim_create_autocmd("TermClose", {
      buffer = term_buf,
      callback = function(ev)
        term_buf = nil
        vim.schedule(function() pcall(vim.api.nvim_buf_delete, ev.buf, { force = true }) end)
      end,
    })
  end
end
map({ "n", "t" }, "<C-\\>", toggle_terminal, { desc = "Toggle terminal" })
map("n", "<leader>t", toggle_terminal, { desc = "Toggle terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

local runners = {
  java = "java %s",
  python = "python3 %s",
  lua = "nvim -l %s",
}
map("n", "<leader>r", function()
  local cmd = runners[vim.bo.filetype]
  if not cmd then return vim.notify("No runner for " .. vim.bo.filetype) end
  vim.cmd.write()
  vim.cmd("botright 12split | terminal " .. cmd:format(vim.fn.shellescape(vim.fn.expand("%:p"))))
end, { desc = "Run current file" })

map("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "<leader>q", vim.diagnostic.setqflist, { desc = "All diagnostics → quickfix" })
map("n", "<leader>dy", function()
  local lines = {}
  for _, d in ipairs(vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 })) do
    table.insert(lines, d.message)
  end
  vim.fn.setreg("+", table.concat(lines, "\n"))
  vim.notify(#lines > 0 and "Copied diagnostics" or "No diagnostics here")
end, { desc = "Copy line diagnostics" })

map("i", "<Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-n>" end
  if vim.snippet.active({ direction = 1 }) then return "<cmd>lua vim.snippet.jump(1)<CR>" end
  return "<Tab>"
end, { expr = true })
map("i", "<S-Tab>", function()
  if vim.fn.pumvisible() == 1 then return "<C-p>" end
  if vim.snippet.active({ direction = -1 }) then return "<cmd>lua vim.snippet.jump(-1)<CR>" end
  return "<S-Tab>"
end, { expr = true })
map("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return "<C-y>"
  end
  local col = vim.fn.col(".")
  local around = vim.fn.getline("."):sub(col - 1, col)
  if around == "{}" or around == "()" or around == "[]" then
    return "<CR><C-o>O"
  end
  return "<CR>"
end, { expr = true })

-- Diagnostics
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { source = true },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "E",
      [vim.diagnostic.severity.WARN] = "W",
      [vim.diagnostic.severity.INFO] = "I",
      [vim.diagnostic.severity.HINT] = "H",
    },
  },
})

-- LSP
vim.lsp.enable({ "jdtls" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    local buf = args.buf
    local function bmap(lhs, rhs, desc) map("n", lhs, rhs, { buffer = buf, desc = desc }) end

    bmap("gd", vim.lsp.buf.definition, "Go to definition")
    bmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    bmap("<leader>cf", function() vim.lsp.buf.format({ async = true }) end, "Code format")
    bmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    bmap("<leader>cr", vim.lsp.buf.rename, "Code rename")
    bmap("<leader>ci", function()
      vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" } }, apply = true })
    end, "Code imports (organize)")

    if client:supports_method("textDocument/completion") then
      -- trigger completion on every identifier character, not just "."
      local chars = {}
      for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_.@"):gmatch(".") do
        table.insert(chars, c)
      end
      client.server_capabilities.completionProvider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end
  end,
})

-- Autocmds
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.cmd.startinsert()
  end,
})

-- Statusline
function _G.Statusline()
  local c = vim.diagnostic.count(0)
  local e, w = c[vim.diagnostic.severity.ERROR], c[vim.diagnostic.severity.WARN]
  local diag = (e and (" E:" .. e) or "") .. (w and (" W:" .. w) or "")
  return " %f %m%r%=" .. diag .. "  %y  %l:%c  %p%% "
end
o.statusline = "%!v:lua.Statusline()"
