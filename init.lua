-- =========================================================
-- Basic Neovim Settings
-- =========================================================
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.opt.termguicolors = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = 'a'
vim.opt.showmode = false -- Noice handles this
vim.opt.clipboard = 'unnamedplus'
vim.opt.breakindent = true
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.signcolumn = 'yes'
vim.opt.updatetime = 250
vim.opt.timeoutlen = 1000
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.list = true
vim.opt.listchars = { tab = '  ', trail = '·', nbsp = '␣' }
vim.opt.inccommand = 'split'
vim.opt.cursorline = true
vim.opt.scrolloff = 10
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.autoindent = true

-- =========================================================
-- Keymaps
-- =========================================================
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev)
vim.keymap.set('n', ']d', vim.diagnostic.goto_next)
-- vim.diagnostic.open_float replaced by Noice hover or normal LSP hover
vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float, { desc = 'Show line diagnostics' })
vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist)
vim.keymap.set('n', '<leader>w', '<cmd>w<CR>')
vim.keymap.set('n', '<leader>x', '<cmd>x<CR>')
vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = 'Smart Rename' })
-- NeoTree
vim.keymap.set('n', '<leader>e', '<cmd>Neotree toggle<CR>', { desc = 'Toggle Explorer' })
-- Bufferline
vim.keymap.set('n', '<leader><Tab>', '<cmd>BufferLineCycleNext<CR>', { desc = 'Next Buffer' })
vim.keymap.set('n', '<S-Tab>', '<cmd>BufferLineCyclePrev<CR>', { desc = 'Prev Buffer' })

-- =========================================================
-- Lazy.nvim Bootstrap
-- =========================================================
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable',
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- =========================================================
-- Plugins
-- =========================================================
require('lazy').setup({

  -- -------------------------------------------------------
  -- Theme
  -- -------------------------------------------------------
  {
    'folke/tokyonight.nvim',
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        style = "night",
        transparent = false,
        terminal_colors = true,
        styles = {
          sidebars = "dark",
          floats = "dark",
        },
        on_highlights = function(hl, c)
          -- Force some colors for semantic tokens to ensure they aren't white
          hl["@lsp.type.variable"] = { fg = "#c0c0d1"} -- default is usually fg, let's try a color if user wants pop, but c.fg is white.
          -- Let's use specific colors for Go-like feel
          hl["@lsp.type.parameter"] = { fg = "#c0c0d1" }
          hl["@lsp.type.function"] = { fg = c.blue }
          hl["@lsp.mod.readonly"] = { fg = c.red1 }
          -- Go import package names (fmt, os, context, etc.)
          hl["@lsp.type.namespace"] = { fg = "#f7768e" }
          hl["@lsp.type.package"]   = { fg = "#f7768e" }
          -- Fallbacks (in case theme or parser uses these)
          hl["@lsp.type.module"]    = { fg = "#f7768e" }
          hl["@string"] = { fg = "#e0af68" }
          hl.String = { fg = "#e0af68" }
        end,
      })
      vim.cmd.colorscheme('tokyonight')
    end,
  },

  -- -------------------------------------------------------
  -- Premium UI Components
  -- -------------------------------------------------------
  {
    'folke/noice.nvim',
    event = 'VeryLazy',
    dependencies = {
      'MunifTanjim/nui.nvim',
      'rcarriga/nvim-notify',
    },
    opts = {
      lsp = {
        override = {
          ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
          ['vim.lsp.util.stylize_markdown'] = true,
          ['cmp.entry.get_documentation'] = true,
        },
      },
      presets = {
        bottom_search = true,
        command_palette = true,
        long_message_to_split = true,
        inc_rename = false,
        lsp_doc_border = false,
      },
    },
  },

  {
    'akinsho/bufferline.nvim',
    version = '*',
    dependencies = 'nvim-tree/nvim-web-devicons',
    opts = {
      options = {
        mode = "buffers",
        diagnostics = "nvim_lsp",
        separator_style = "slant",
        offsets = {
          {
            filetype = "neo-tree",
            text = "File Explorer",
            highlight = "Directory",
            separator = true
          }
        },
      },
    },
  },

  {
    'nvim-neo-tree/neo-tree.nvim',
    branch = 'v3.x',
    dependencies = {
      'nvim-lua/plenary.nvim',
      'nvim-tree/nvim-web-devicons',
      'MunifTanjim/nui.nvim',
    },
    opts = {
      window = {
        width = 30,
      },
    },
  },

  {
    'lukas-reineke/indent-blankline.nvim',
    main = 'ibl',
    opts = {},
  },

  -- -------------------------------------------------------
  -- Terminal
  -- -------------------------------------------------------
  {
    'akinsho/toggleterm.nvim',
    version = "*",
    opts = {
      open_mapping = [[<c-]>]],
      direction = 'float',
    },
  },

  -- -------------------------------------------------------
  -- Treesitter
  -- -------------------------------------------------------
  {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    lazy = false,
    opts = {
      ensure_installed = {
        'bash', 'c', 'diff', 'html', 'lua', 'luadoc',
        'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc',
        'go', 'gomod', 'gosum', 'gowork',
      },
      auto_install = true,
      highlight = { enable = true },
      indent = { enable = true },
    },
    config = function(_, opts)
      local status_ok, configs = pcall(require, "nvim-treesitter.configs")
      if not status_ok then
        vim.notify("nvim-treesitter not found. Please run :Lazy sync", vim.log.levels.WARN)
        return
      end
      configs.setup(opts)
    end,
  },

  -- -------------------------------------------------------
  -- LSP Support (Modernized)
  -- -------------------------------------------------------
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      'williamboman/mason.nvim',
      'williamboman/mason-lspconfig.nvim',
      'folke/neodev.nvim',
    },
    config = function()
      require('neodev').setup()
      require('mason').setup()
      local mason_lspconfig = require('mason-lspconfig')

      mason_lspconfig.setup({
        ensure_installed = {
          'lua_ls',
          'ts_ls',
          'pyright',
          'gopls',
        },
      })

      -- Get capabilities for completion (nvim-cmp)
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      capabilities = require('cmp_nvim_lsp').default_capabilities(capabilities)

      -- Configure servers manually since setup_handlers is deprecated/removed in v2.0+
      local servers = {
          lua_ls = {
              settings = {
                  Lua = {
                      diagnostics = { globals = { 'vim' } },
                  },
              },
          },
          gopls = {
            settings = {
              gopls = {
                gofumpt = true,
                codelenses = {
                  gc_details = false,
                  generate = true,
                  regenerate_cgo = true,
                  run_govulncheck = true,
                  test = true,
                  tidy = true,
                  upgrade_dependency = true,
                  vendor = true,
                },
                hints = {
                  assignVariableTypes = true,
                  compositeLiteralFields = true,
                  compositeLiteralTypes = true,
                  constantValues = true,
                  functionTypeParameters = true,
                  parameterNames = true,
                  rangeVariableTypes = true,
                },
                analyses = {
                  nilness = true,
                  unusedparams = true,
                  unusedwrite = true,
                  useany = true,
                },
                usePlaceholders = false,
                completeUnimported = true,
                staticcheck = true,
                directoryFilters = { "-.git", "-.vscode", "-.idea", "-.vscode-test", "-node_modules" },
                semanticTokens = true,
              },
            },
          },
          ts_ls = {},
          pyright = {},
      }

      for server_name, server_config in pairs(servers) do
          local config = vim.tbl_deep_extend("force", {
              capabilities = capabilities,
          }, server_config)

          -- Handle Neovim 0.11+ / nvim-lspconfig v3.0+ changes
          if vim.lsp.config then
              vim.lsp.config(server_name, config)
              vim.lsp.enable(server_name)
          else
             require('lspconfig')[server_name].setup(config)
          end
      end
    end,
  },

  -- -------------------------------------------------------
  -- Autocompletion
  -- -------------------------------------------------------
  {
    'hrsh7th/nvim-cmp',
    dependencies = {
      'hrsh7th/cmp-nvim-lsp',
      'hrsh7th/cmp-buffer',
      'hrsh7th/cmp-path',
      'L3MON4D3/LuaSnip',
    },
    config = function()
      local cmp = require('cmp')
      cmp.setup({
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
        }),
        sources = {
          { name = 'nvim_lsp' },
          { name = 'buffer' },
          { name = 'path' },
        },
      })
    end,
  },

  -- -------------------------------------------------------
  -- Autopairs
  -- -------------------------------------------------------
  {
    'windwp/nvim-autopairs',
    event = "InsertEnter",
    opts = {}
  },
  -- -------------------------------------------------------
  -- Telescope
  -- -------------------------------------------------------
  {
    'nvim-telescope/telescope.nvim',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
      require('telescope').setup({})
      local builtin = require('telescope.builtin')
      vim.keymap.set('n', '<leader>ff', builtin.find_files)
      vim.keymap.set('n', '<leader>fg', builtin.live_grep)
      vim.keymap.set('n', '<leader>fb', builtin.buffers)
      vim.keymap.set('n', '<leader>fh', builtin.help_tags)
    end,
  },

  -- -------------------------------------------------------
  -- Git Signs
  -- -------------------------------------------------------
  {
    'lewis6991/gitsigns.nvim',
    opts = {},
  },

  -- -------------------------------------------------------
  -- Statusline
  -- -------------------------------------------------------
  {
    'nvim-lualine/lualine.nvim',
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
      options = {
        theme = 'tokyonight',
        globalstatus = true,
        component_separators = '|',
        section_separators = '',
      },
    },
  },

}, {})

-- =========================================================
-- Diagnostics UI
-- =========================================================
vim.diagnostic.config({
  severity_sort = true,
  float = { border = 'rounded' },
  virtual_text = true,
})

