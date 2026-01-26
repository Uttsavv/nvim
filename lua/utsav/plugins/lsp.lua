return {
  {
    -- Lua development helper (adds Neovim API definitions to Lua LSP)
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },

  {
    -- Main LSP configuration
    'neovim/nvim-lspconfig',
    dependencies = {
      -- Tool manager
      { 'mason-org/mason.nvim', opts = {} },
      'mason-org/mason-lspconfig.nvim',
      'WhoIsSethDaniel/mason-tool-installer.nvim',

      -- Progress notifications
      { 'j-hui/fidget.nvim', opts = {} },

      -- Autocompletion
      'saghen/blink.cmp',
    },

    config = function()
      ------------------------------------------------------------
      --  LSP Keymaps (run when a language server attaches)
      ------------------------------------------------------------
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('utsav-lsp-attach', { clear = true }),
        callback = function(event)
          local map = function(keys, func, desc, mode)
            mode = mode or 'n'
            vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
          end

          map('grn', vim.lsp.buf.rename, '[R]e[n]ame')
          map('gra', vim.lsp.buf.code_action, '[C]ode [A]ction', { 'n', 'x' })
          map('grr', require('telescope.builtin').lsp_references, '[R]eferences')
          map('gri', require('telescope.builtin').lsp_implementations, '[I]mplementation')
          map('grd', require('telescope.builtin').lsp_definitions, '[D]efinition')
          map('grD', vim.lsp.buf.declaration, '[D]eclaration')
          map('grt', require('telescope.builtin').lsp_type_definitions, '[T]ype Definition')
          map('gO', require('telescope.builtin').lsp_document_symbols, 'Document Symbols')
          map('gW', require('telescope.builtin').lsp_dynamic_workspace_symbols, 'Workspace Symbols')

          -- Toggle Inlay Hints (if supported)
          local client = vim.lsp.get_client_by_id(event.data.client_id)
          if client and client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
            map('<leader>th', function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
            end, 'Toggle Inlay Hints')
          end
        end,
      })

      ------------------------------------------------------------
      --  Capabilities (LSP + completion integration)
      ------------------------------------------------------------
      local capabilities = require('blink.cmp').get_lsp_capabilities()

      ------------------------------------------------------------
      --  Define language servers
      ------------------------------------------------------------
      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              completion = { callSnippet = 'Replace' },
              -- diagnostics = { disable = { 'missing-fields' } }, -- Optional
            },
          },
        },
        -- python = {},
        -- tsserver = {},
        -- rust_analyzer = {},
      }

      ------------------------------------------------------------
      --  Mason setup
      ------------------------------------------------------------
      require('mason').setup()

      -- Ensure required LSP servers are installed (no formatters here)
      local ensure_installed = vim.tbl_keys(servers or {})
      require('mason-tool-installer').setup({ ensure_installed = ensure_installed })

      ------------------------------------------------------------
      --  Mason-LSP-Config setup
      ------------------------------------------------------------
      require('mason-lspconfig').setup({
        handlers = {
          function(server_name)
            local server = servers[server_name] or {}
            server.capabilities =
              vim.tbl_deep_extend('force', {}, capabilities, server.capabilities or {})
            require('lspconfig')[server_name].setup(server)
          end,
        },
      })

      ------------------------------------------------------------
      --  Diagnostics visuals
      ------------------------------------------------------------
      vim.diagnostic.config({
        severity_sort = true,
        float = { border = 'rounded', source = 'if_many' },
        underline = { severity = vim.diagnostic.severity.ERROR },
        virtual_text = {
          source = 'if_many',
          spacing = 2,
          format = function(diagnostic)
            return diagnostic.message
          end,
        },
        signs = vim.g.have_nerd_font and {
          text = {
            [vim.diagnostic.severity.ERROR] = ' ',
            [vim.diagnostic.severity.WARN] = ' ',
            [vim.diagnostic.severity.INFO] = ' ',
            [vim.diagnostic.severity.HINT] = ' ',
          },
        } or {},
      })
    end,
  },
}
