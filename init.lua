vim.g.mapleader = " "
vim.g.maplocalleader = " "

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- File tree
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    dependencies = {
      "nvim-tree/nvim-web-devicons",
    },
    config = function()
      require("nvim-tree").setup({
        sort_by = "case_sensitive",
        view = {
          width = 30,
        },
        renderer = {
          group_empty = true,
        },
        filters = {
          dotfiles = false, -- Set to false to show hidden files (starting with .)
          git_ignored = false, -- Set to false to show git ignored files
        },
      })
      vim.keymap.set("n", "<leader>e", ":NvimTreeToggle<CR>", { desc = "Toggle file explorer" })
    end,
  },

  -- Fuzzy finder
  {
    "nvim-telescope/telescope.nvim",
    -- master (0.2.x) is required for Neovim 0.10+; "0.1.x" is a branch, not a tag.
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local builtin = require("telescope.builtin")
      require("telescope").setup({
        defaults = {
          file_ignore_patterns = { "node_modules/", "vendor/", "%.class" },
          hidden = true,
        },
      })
      vim.keymap.set("n", "<leader>f", builtin.find_files, { desc = "Find files" })
      vim.keymap.set("n", "<leader>fg", builtin.live_grep, { desc = "Live grep" })
      vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Find buffers" })
      vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Help tags" })
    end,
  },

  -- Colorscheme
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    opts = {},
  },

  -- LSP Configuration
  { "neovim/nvim-lspconfig" },
  { "VonHeikemen/lsp-zero.nvim", branch = "v3.x" },
  -- LSP Installer
  {
    "williamboman/mason.nvim",
    config = true,
  },
  { "williamboman/mason-lspconfig.nvim" },

  -- Autocompletion
  { "hrsh7th/nvim-cmp" },
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  { "hrsh7th/cmp-cmdline" },
  { "L3MON4D3/LuaSnip" },
  { "saadparwaiz1/cmp_luasnip" },

  -- Indent Blankline
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    opts = {},
  },

  -- Treesitter ("main" branch: required for Neovim 0.12+)
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
  },

  -- Statusline
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    config = function()
      require("lualine").setup({
        options = {
          icons_enabled = true,
          theme = "tokyonight",
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
          disabled_filetypes = {
            statusline = {},
            winbar = {},
          },
          ignore_focus = {},
          always_last_session = true,
          globalstatus = true,
          refresh = {
            statusline = 1000,
            tabline = 1000,
            winbar = 1000,
          },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { "branch", "diff", "diagnostics" },
          lualine_c = { "filename" },
          lualine_x = { "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location",
            function()
              return os.date("%H:%M")
            end,
          },
        },
        inactive_sections = {
          lualine_a = {},
          lualine_b = {},
          lualine_c = { "filename" },
          lualine_x = { "location" },
          lualine_y = {},
          lualine_z = {},
        },
        tabline = {},
        winbar = {},
        extensions = {},
      })
    end,
  },

  -- REST Client
  {
    "rest-nvim/rest.nvim",
    ft = { "http", "rest" },
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("rest-nvim").setup({
        -- Configuration options go here
        -- For example, to set a keymap for running requests:
        -- vim.keymap.set("n", "<leader>rr", "<Plug>RestRun", { desc = "Run REST request" }),
      })
    end,
  },

  -- Git Diff Viewer
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
  },

  -- Git Decorator
  {
    "lewis6991/gitsigns.nvim",
    config = function()
      require("gitsigns").setup()
    end,
  },

  -- Markdown Preview
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    build = "cd app && npx --yes yarn install",
    init = function()
      vim.g.mkdp_browser = 'brave-browser'
      vim.g.mkdp_echo_preview_url = 1
    end,
  },
})

-- nvim-treesitter ("main" branch) for Neovim 0.12+.
-- Parsers and queries install into stdpath('data')/site, which is already on
-- 'runtimepath'. This call is a no-op once the parsers are installed.
require("nvim-treesitter").install({
  "markdown",
  "markdown_inline",
  "lua",
  "vim",
  "vimdoc",
  "systemverilog",
  "rust",
})

-- The SystemVerilog parser also handles Verilog (.v/.vh) syntax.
vim.treesitter.language.register("systemverilog", { "verilog" })

-- Enable treesitter highlighting (and experimental treesitter indent) per filetype.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TSFeatures", { clear = true }),
  callback = function()
    pcall(vim.treesitter.start)
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    local lang = ok and parser and vim.treesitter.language.get_lang(vim.bo.filetype)
    if lang and vim.treesitter.query.get(lang, "indents") then
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("config.lsp")
require("config.cmp")
vim.cmd('colorscheme tokyonight')

-- Ensure Verilog header files use a HDL filetype even on older Neovim versions.
vim.filetype.add({
  extension = {
    vh = "verilog",
    svh = "systemverilog",
  },
})

-- Basic Neovim settings
vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.termguicolors = true
vim.opt.scrolloff = 8
vim.opt.updatetime = 50
vim.opt.signcolumn = "yes"
vim.opt.isfname:append("@-@")
vim.opt.wrap = false

-- General keymaps
vim.keymap.set("n", "<leader>t", ":terminal<CR>", { desc = "Open terminal" })
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>q", ":q<CR>", { desc = "Quit" })
vim.keymap.set("n", "<leader>r", ":terminal ./run.sh<CR>", { desc = "Run script in terminal" })
vim.keymap.set("n", "<leader>cd", ":CodeDiff<CR>", { desc = "Show Code Diff" })
vim.keymap.set("n", "<leader>mp", ":MarkdownPreviewToggle<CR>", { desc = "Toggle Markdown Preview" })

-- Enable virtual text for diagnostics
vim.diagnostic.config({
  virtual_text = true,
  -- You can also configure other options here, for example:
  -- signs = true,
  -- update_in_insert = false,
  -- float = {
  --   focusable = false,
  --   style = "minimal",
  --   border = "rounded",
  --   source = "always",
  --   header = "",
  --   prefix = "",
  -- },
})

  -- Custom command to set tab amount
vim.api.nvim_create_user_command(
  'SetTabAmount',
  function(opts)
    local amount = tonumber(opts.fargs[1])
    if amount then
      vim.opt.tabstop = amount
      vim.opt.shiftwidth = amount
      vim.opt.expandtab = true
      print("Tab amount set to " .. amount)
    else
      print("Usage: :setTabsAmount <number>")
    end
  end,
  { nargs = 1, complete = "custom,v:lua.require'your_module'.complete_tab_amount" }
)

-- Set tab settings for specific file types
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "html", "typescriptreact", "javascriptreact" },
  callback = function()
    vim.opt.tabstop = 2
    vim.opt.shiftwidth = 2
    vim.opt.expandtab = true
  end,
  group = vim.api.nvim_create_augroup("CustomTabSettings", { clear = true }),
})

-- Rust settings and keymaps
vim.api.nvim_create_autocmd("FileType", {
  pattern = "rust",
  callback = function()
    vim.opt.tabstop = 4
    vim.opt.shiftwidth = 4
    vim.opt.expandtab = true
    vim.keymap.set("n", "<leader>rc", ":terminal cargo check<CR>", { buffer = true, desc = "Cargo check" })
    vim.keymap.set("n", "<leader>rb", ":terminal cargo build<CR>", { buffer = true, desc = "Cargo build" })
    vim.keymap.set("n", "<leader>rr", ":terminal cargo run<CR>", { buffer = true, desc = "Cargo run" })
    vim.keymap.set("n", "<leader>rt", ":terminal cargo test<CR>", { buffer = true, desc = "Cargo test" })
    vim.keymap.set("n", "<leader>rf", function()
      vim.lsp.buf.format({
        async = true,
        filter = function(format_client)
          return format_client.name == 'rust_analyzer'
        end,
      })
    end, { buffer = true, desc = "Format Rust (rustfmt)" })
  end,
  group = vim.api.nvim_create_augroup("RustSettings", { clear = true }),
})

vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })

vim.cmd('hi Normal guibg=NONE ctermbg=NONE')
vim.cmd('hi LineNr guibg=NONE ctermbg=NONE')
vim.cmd('hi SignColumn guibg=NONE ctermbg=NONE')
vim.cmd('hi EndOfBuffer guibg=NONE ctermbg=NONE')

local nvim_tree_groups = { "NvimTreeNormal", "NvimTreeNormalNC", "NvimTreeWinSeparator" }

for _, group in ipairs(nvim_tree_groups) do
    vim.api.nvim_set_hl(0, group, { bg = "none" })
end
