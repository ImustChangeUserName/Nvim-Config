return {
  -- Mason: installs LSP servers
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    config = function()
      require("mason").setup({
        ui = {
          border = "rounded",
          icons = {
            package_installed   = "✓",
            package_pending     = "➜",
            package_uninstalled = "✗",
          },
        },
      })
    end,
  },

  -- Completion engine
  {
    "hrsh7th/nvim-cmp",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp     = require("cmp")
      local luasnip = require("luasnip")

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"]      = cmp.mapping.confirm({ select = true }),
          ["<Tab>"]     = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"]   = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
        }, {
          { name = "buffer" },
          { name = "path" },
        }),
      })
    end,
  },

  -- LSP configurations (Neovim 0.11+ native vim.lsp.config)
  {
    "hrsh7th/cmp-nvim-lsp",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      -- ─── Keymaps on LSP attach ────────────────────────────────────────────
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspKeymaps", { clear = true }),
        callback = function(event)
          local opts = { buffer = event.buf, silent = true }
          local map  = vim.keymap.set

          map("n", "gd",         vim.lsp.buf.definition,      vim.tbl_extend("force", opts, { desc = "Go to definition" }))
          map("n", "gD",         vim.lsp.buf.declaration,     vim.tbl_extend("force", opts, { desc = "Go to declaration" }))
          map("n", "gi",         vim.lsp.buf.implementation,  vim.tbl_extend("force", opts, { desc = "Go to implementation" }))
          map("n", "gr",         vim.lsp.buf.references,      vim.tbl_extend("force", opts, { desc = "Find references" }))
          map("n", "gt",         vim.lsp.buf.type_definition, vim.tbl_extend("force", opts, { desc = "Go to type definition" }))
          map("n", "K",          vim.lsp.buf.hover,           vim.tbl_extend("force", opts, { desc = "Hover docs" }))
          map("n", "<C-k>",      vim.lsp.buf.signature_help,  vim.tbl_extend("force", opts, { desc = "Signature help" }))
          map("n", "<leader>rn", vim.lsp.buf.rename,          vim.tbl_extend("force", opts, { desc = "Rename symbol" }))
          map("n", "<leader>ca", vim.lsp.buf.code_action,     vim.tbl_extend("force", opts, { desc = "Code actions" }))
          map("n", "<leader>f",  function() vim.lsp.buf.format({ async = true }) end,
                                                               vim.tbl_extend("force", opts, { desc = "Format buffer" }))
          map("n", "<leader>d",  vim.diagnostic.open_float,   vim.tbl_extend("force", opts, { desc = "Diagnostic float" }))
          map("n", "[d",         vim.diagnostic.goto_prev,    vim.tbl_extend("force", opts, { desc = "Prev diagnostic" }))
          map("n", "]d",         vim.diagnostic.goto_next,    vim.tbl_extend("force", opts, { desc = "Next diagnostic" }))
        end,
      })

      -- ─── Diagnostics display ──────────────────────────────────────────────
      vim.diagnostic.config({
        virtual_text     = { spacing = 4, prefix = "●" },
        signs            = true,
        underline        = true,
        update_in_insert = false,
        severity_sort    = true,
      })

      -- ─── Python (pyright) ─────────────────────────────────────────────────
      -- Mason: MasonInstall pyright
      vim.lsp.config("pyright", {
        capabilities = capabilities,
        cmd          = { "pyright-langserver", "--stdio" },
        filetypes    = { "python" },
        settings     = {
          python = {
            analysis = {
              typeCheckingMode       = "basic",
              autoSearchPaths        = true,
              useLibraryCodeForTypes = true,
            },
          },
        },
        root_markers = { "pyproject.toml", "setup.py", "setup.cfg", ".git" },
      })
      vim.lsp.enable("pyright")

      -- ─── Lua (lua_ls) ─────────────────────────────────────────────────────
      -- Mason: MasonInstall lua-language-server
      vim.lsp.config("lua_ls", {
        capabilities = capabilities,
        cmd          = { "lua-language-server" },
        filetypes    = { "lua" },
        settings     = {
          Lua = {
            runtime     = { version = "LuaJIT" },
            workspace   = {
              checkThirdParty = false,
              library         = vim.api.nvim_get_runtime_file("", true),
            },
            diagnostics = { globals = { "vim" } },
            telemetry   = { enable = false },
          },
        },
        root_markers = { ".luarc.json", ".git" },
      })
      vim.lsp.enable("lua_ls")

      -- ─── C / C++ (clangd) ─────────────────────────────────────────────────
      -- Mason: MasonInstall clangd
      vim.lsp.config("clangd", {
        capabilities = capabilities,
        cmd          = {
          "clangd",
          "--background-index",
          "--clang-tidy",
          "--header-insertion=iwyu",
          "--completion-style=detailed",
          "--function-arg-placeholders=1",  -- fixed: older clangd needs a value
        },
        filetypes    = { "c", "cpp", "objc", "objcpp", "cuda" },
        root_markers = { "compile_commands.json", "CMakeLists.txt", ".git" },
      })
      vim.lsp.enable("clangd")

      -- ─── Java (jdtls) ─────────────────────────────────────────────────────
      -- Mason: MasonInstall jdtls
      vim.api.nvim_create_autocmd("FileType", {
        pattern  = "java",
        group    = vim.api.nvim_create_augroup("JavaLsp", { clear = true }),
        callback = function()
          local mason_pkg  = vim.fn.stdpath("data") .. "/mason/packages/jdtls"
          local launcher   = vim.fn.glob(mason_pkg .. "/plugins/org.eclipse.equinox.launcher_*.jar")
          local config_dir = mason_pkg .. "/config_linux"  -- change to config_mac on macOS

          local project_name = vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t")
          local workspace    = vim.fn.stdpath("data") .. "/jdtls-workspaces/" .. project_name

          if launcher == "" then
            vim.notify("jdtls not found – run :MasonInstall jdtls", vim.log.levels.WARN)
            return
          end

          vim.lsp.start({
            name         = "jdtls",
            cmd          = {
              "java",
              "-Declipse.application=org.eclipse.jdt.ls.core.id1",
              "-Dosgi.bundles.defaultStartLevel=4",
              "-Declipse.product=org.eclipse.jdt.ls.core.product",
              "-Dlog.level=ALL",
              "-Xmx1g",
              "--add-modules=ALL-SYSTEM",
              "--add-opens", "java.base/java.util=ALL-UNNAMED",
              "--add-opens", "java.base/java.lang=ALL-UNNAMED",
              "-jar",     launcher,
              "-configuration", config_dir,
              "-data",    workspace,
            },
            root_dir     = vim.fs.root(0, { "pom.xml", "build.gradle", ".git" }),
            capabilities = capabilities,
            settings     = {
              java = {
                configuration = { runtimes = {} },
                eclipse       = { downloadSources = true },
                maven         = { downloadSources = true },
                references    = { includeDecompiledSources = true },
                format        = { enabled = true },
              },
            },
          })
        end,
      })
    end,
  },
}
