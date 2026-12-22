-- =====================================================================
--  Minimal Neovim config for Neovim 0.12+ (built-in vim.pack, LSP, ui2).
--  No external plugin manager. Five small plugins via vim.pack.
--  Needs: brew install jdtls tree-sitter-cli ripgrep fd
-- =====================================================================

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- ---------------------------------------------------------------------
-- Plugins (built-in package manager)
--   Add: put a URL below, then :restart     Update: :packupdate
--   Remove: delete the line, then :packdel <name>
--   Exact versions are pinned in nvim-pack-lock.json (commit it!)
-- ---------------------------------------------------------------------
-- Rebuild treesitter parsers whenever nvim-treesitter itself updates
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" then
      vim.schedule(function() vim.cmd("TSUpdate") end)
    end
  end,
})

vim.pack.add({
  "https://github.com/folke/tokyonight.nvim",   -- colorscheme
  "https://github.com/lewis6991/gitsigns.nvim", -- git changes in the gutter
  "https://github.com/folke/which-key.nvim",    -- shows keymaps after <leader>
  "https://github.com/nvim-mini/mini.pairs",    -- auto-close () {} [] "" ''
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" }, -- real syntax highlighting
})

require("which-key").setup({ delay = 300 })
require("mini.pairs").setup()

-- Treesitter: install parsers once (needs `brew install tree-sitter-cli`),
-- then turn on highlighting + indentation for any filetype that has one.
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

-- Built-in extras shipped with Neovim (opt-in)
pcall(function() require("vim._core.ui2").enable({}) end) -- new message/cmdline UI
vim.cmd.packadd("nvim.undotree") -- :Undotree
vim.cmd.packadd("nvim.difftool") -- :DiffTool dirA dirB

-- ---------------------------------------------------------------------
-- Options
-- ---------------------------------------------------------------------
local o = vim.opt
o.number = true
o.relativenumber = true
o.cursorline = true
o.signcolumn = "yes"
o.scrolloff = 8
o.wrap = false
o.splitright = true
o.splitbelow = true
o.winborder = "rounded"          -- rounded borders on hover/diagnostic popups

o.expandtab = true               -- spaces, not tabs
o.tabstop = 4
o.shiftwidth = 4
o.smartindent = true

o.ignorecase = true              -- case-insensitive search...
o.smartcase = true               -- ...unless you type a capital
o.inccommand = "split"           -- live preview of :s/foo/bar

o.clipboard = "unnamedplus"      -- yank/paste uses the system clipboard
o.undofile = true                -- undo history survives closing the file
o.swapfile = false
o.updatetime = 250
o.timeoutlen = 400
o.list = true
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Completion menus (insert mode + command line)
o.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
o.wildmode = "noselect:lastused,full"
o.wildoptions = { "pum", "fuzzy" }
o.wildcharm = vim.keycode("<C-z>")

-- Command-line autocompletion: suggestions pop up as you type : / ?
vim.api.nvim_create_autocmd("CmdlineChanged", {
  pattern = { ":", "/", "?" },
  callback = function() vim.fn.wildtrigger() end,
})
vim.keymap.set("c", "<Up>", function() return vim.fn.wildmenumode() == 1 and "<C-e><Up>" or "<Up>" end, { expr = true })
vim.keymap.set("c", "<Down>", function() return vim.fn.wildmenumode() == 1 and "<C-e><Down>" or "<Down>" end, { expr = true })

vim.cmd.colorscheme("tokyonight-night") -- built-ins to try: habamax, retrobox, sorbet, unokai

-- ---------------------------------------------------------------------
-- Fuzzy file finding with :find (uses `fd`, respects .gitignore)
-- ---------------------------------------------------------------------
local file_cache
function _G.FdFind(arg, _)
  file_cache = file_cache
    or vim.fn.systemlist({ "fd", "--type", "f", "--hidden", "--exclude", ".git" })
  return arg == "" and file_cache or vim.fn.matchfuzzy(file_cache, arg)
end
o.findfunc = "v:lua.FdFind"
vim.api.nvim_create_autocmd("CmdlineEnter", {
  callback = function() file_cache = nil end, -- refresh the file list each time
})

-- Project-wide search with :grep (uses ripgrep, results go to quickfix)
o.grepprg = "rg --vimgrep --smart-case --hidden -g !.git"
o.grepformat = "%f:%l:%c:%m"

-- File explorer (netrw, built in)
vim.g.netrw_banner = 0

-- ---------------------------------------------------------------------
-- Keymaps
-- ---------------------------------------------------------------------
local map = vim.keymap.set

-- Files & search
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

-- Editing
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("v", "<", "<gv")
map("v", ">", ">gv")
map("n", "<C-d>", "<C-d>zz")
map("n", "<C-u>", "<C-u>zz")

-- Windows
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")

map("n", "<leader>u", "<cmd>Undotree<CR>", { desc = "Undo tree" })

-- Terminal
map("n", "<leader>t", "<cmd>botright 12split | terminal<CR>", { desc = "Open terminal" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Leave terminal mode" })

-- Run the current file in a terminal split
local runners = {
  java = "java %s",        -- Java 11+ runs a single .java file directly
  python = "python3 %s",
  lua = "nvim -l %s",
}
map("n", "<leader>r", function()
  local cmd = runners[vim.bo.filetype]
  if not cmd then return vim.notify("No runner for " .. vim.bo.filetype) end
  vim.cmd.write()
  vim.cmd("botright 12split | terminal " .. cmd:format(vim.fn.shellescape(vim.fn.expand("%:p"))))
end, { desc = "Run current file" })

-- Diagnostics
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

-- Completion menu: Tab/S-Tab to move, Enter to accept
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
  return "<CR>"
end, { expr = true })

-- ---------------------------------------------------------------------
-- Diagnostics look
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- LSP (servers live in ~/.config/nvim/lsp/<name>.lua)
-- ---------------------------------------------------------------------
vim.lsp.enable({ "jdtls" })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
    local buf = args.buf
    local function bmap(lhs, rhs, desc) map("n", lhs, rhs, { buffer = buf, desc = desc }) end

    -- Built-in defaults you already get: K hover, grn rename, gra code action,
    -- grr references, gri implementation, gO symbols, <C-s> signature help (insert)
    bmap("gd", vim.lsp.buf.definition, "Go to definition")
    bmap("gD", vim.lsp.buf.declaration, "Go to declaration")
    bmap("<leader>f", function() vim.lsp.buf.format({ async = true }) end, "Format file")
    bmap("<leader>ca", vim.lsp.buf.code_action, "Code action")
    bmap("<leader>rn", vim.lsp.buf.rename, "Rename")
    bmap("<leader>oi", function()
      vim.lsp.buf.code_action({ context = { only = { "source.organizeImports" } }, apply = true })
    end, "Organize imports")

    -- Auto-popup completion while typing (not just after ".")
    if client:supports_method("textDocument/completion") then
      local chars = {}
      for c in ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_.@"):gmatch(".") do
        table.insert(chars, c)
      end
      client.server_capabilities.completionProvider.triggerCharacters = chars
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end
  end,
})

-- ---------------------------------------------------------------------
-- Small quality-of-life autocmds
-- ---------------------------------------------------------------------
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank() end, -- flash yanked text
})

vim.api.nvim_create_autocmd("BufReadPost", { -- reopen files where you left off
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

-- Simple statusline: file, modified flag, diagnostics, filetype, position
function _G.Statusline()
  local c = vim.diagnostic.count(0)
  local e, w = c[vim.diagnostic.severity.ERROR], c[vim.diagnostic.severity.WARN]
  local diag = (e and (" E:" .. e) or "") .. (w and (" W:" .. w) or "")
  return " %f %m%r%=" .. diag .. "  %y  %l:%c  %p%% "
end
o.statusline = "%!v:lua.Statusline()"
