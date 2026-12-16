-- Minimal Neovim config: Bubblegum colorscheme that follows the desktop
-- light/dark setting (sway/toggle-theme.sh).
vim.opt.rtp:prepend(vim.fn.stdpath("config") .. "/neovim-bubblegum")

vim.o.termguicolors = true
vim.o.background = "dark" -- until sync_with_system() reports the real value
vim.cmd.colorscheme("bubblegum")
require("bubblegum").sync_with_system()

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.clipboard = "unnamedplus"
vim.opt.cursorline = true
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 8
vim.opt.sidescrolloff = 8
vim.opt.splitright = true
vim.opt.splitbelow = true

vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true

vim.opt.mouse = "a"
vim.opt.undofile = true
vim.opt.confirm = true
vim.opt.wrap = false
vim.opt.linebreak = true
vim.opt.wildmode = "longest:full,full"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 400

vim.opt.tabstop = 4       -- width of a literal tab character
vim.opt.shiftwidth = 4    -- indent size for >>, <<, autoindent
vim.opt.softtabstop = 4   -- <Tab> in insert mode inserts 4 spaces
vim.opt.completeopt = "menu,menuone,noselect"
vim.opt.expandtab = true  -- use spaces instead of tabs   

-- Alt+hjkl moves between splits, including out of a terminal buffer.
for _, key in ipairs({ "h", "j", "k", "l" }) do
  vim.keymap.set("n", "<M-" .. key .. ">", "<C-w>" .. key, { desc = "Go to split " .. key })
  vim.keymap.set("t", "<M-" .. key .. ">", "<C-\\><C-n><C-w>" .. key, { desc = "Go to split " .. key })
end

-- Entering a terminal buffer (new or via a split move) drops into insert mode.
vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter", "WinEnter" }, {
  pattern = "term://*",
  callback = function() vim.cmd("startinsert") end,
})

require("config.lazy")

-- ── LSP overrides ──────────────────────────────────────────
vim.lsp.config("omnisharp", {
  cmd = {
    vim.fn.stdpath("data") .. "/mason/packages/omnisharp/OmniSharp",
    "-z",
    "--hostPID", tostring(vim.fn.getpid()),
    "DotNet:enablePackageRestore=false",
    "--encoding", "utf-8",
    "--languageserver",
  },
})

-- In init.lua, call completions after the LSP config block:
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    vim.lsp.completion.enable(true, ev.data.client_id, ev.buf, { autotrigger = true })
  end,
})   
