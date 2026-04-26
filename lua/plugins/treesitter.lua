return {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup()

    -- Enable highlighting for every filetype
    vim.api.nvim_create_autocmd("FileType", {
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })

    -- Install parsers on startup
    local parsers = {
      "c", "cpp", "rust", "zig",
      "java", "kotlin",
      "python", "lua", "ruby",
      "html", "css", "javascript", "typescript",
      "tsx", "vue", "php",
      "bash",
      "json", "yaml", "toml", "xml",
      "markdown", "markdown_inline",
      "sql", "graphql",
      "dockerfile", "cmake",
      "gitcommit", "gitignore",
      "vim", "vimdoc", "query", "regex",
      "go",
    }

    vim.cmd("TSInstall " .. table.concat(parsers, " "))
  end,
}
