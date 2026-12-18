return {
  {
    "folke/tokyonight.nvim",
    lazy = true,
    opts = {
      style = "moon",
      transparent = false,
      terminal_colors = true,
      styles = {
        comments = { italic = false },
        keywords = { italic = false },
        sidebars = "dark",
        floats = "dark",
      },
    },
  },
  {
    "snacks.nvim",
    opts = {
      scroll = { enabled = false },
    },
  },
  {
    "github/copilot.vim",
    init = function()
      vim.g.copilot_enabled = false
    end,
  },
  {
   "nvim-telescope/telescope.nvim",
     dependencies = {
       {
         "nvim-telescope/telescope-live-grep-args.nvim",
           event = "VeryLazy",
           config = function(_, _)
             require("lazyvim.util").on_load("telescope.nvim", function()
             require("telescope").load_extension("live_grep_args")
             end)
           end,
          keys = {
            { "<leader>sA", ":Telescope live_grep_args<CR>", desc = "Live Grep" },
          },
        },
      },
    },
  {
    "neovim/nvim-lspconfig",
    opts = {
      inlay_hints = { enabled = false },
      servers = {
        cython_lsp = {
          mason = false,
          cmd = { vim.fn.expand("~/repos/cython-lsp/.venv/bin/cython-lsp") },
          filetypes = { "pyrex" },
          root_markers = { "pyproject.toml", "setup.py", "setup.cfg", ".git" },
          init_options = { lint = false },
        },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    init = function()
      -- Cython isn't in nvim-treesitter's parser list; register it by hand.
      vim.api.nvim_create_autocmd("User", {
        pattern = "TSUpdate",
        callback = function()
          require("nvim-treesitter.parsers").cython = {
            install_info = {
              url = "https://github.com/b0o/tree-sitter-cython",
              branch = "master", -- nvim-treesitter assumes "main" otherwise
              queries = "queries",
            },
          }
        end,
      })
      -- .pyx/.pxd/.pxi have filetype "pyrex"; use the cython parser for them.
      vim.treesitter.language.register("cython", "pyrex")
      -- Highlight names defined by class/struct/cppclass/enum/fused/ctypedef as types.
      local files = vim.treesitter.query.get_files("cython", "highlights")
      if #files > 0 then
        local src = {}
        for _, f in ipairs(files) do
          table.insert(src, table.concat(vim.fn.readfile(f), "\n"))
        end
        table.insert(src, [[
          (class_definition name: (identifier) @type.definition)
          (struct (c_identifier name: (identifier) @type.definition))
          (cppclass (c_identifier name: (identifier) @type.definition))
          (enum . (identifier) @type.definition)
          (fused . (identifier) @type.definition)
          (ctypedef_statement (cvar_decl (identifier) @type.definition))
        ]])
        pcall(vim.treesitter.query.set, "cython", "highlights", table.concat(src, "\n"))
      end
    end,
    opts = {
      indent = { enable = true },
      ensure_installed = {
        "bash",
        "c",
        "cpp",
        "cython",
        "python",
        "lua",
        "rust",
        "json",
        "yaml",
        "toml",
        "markdown",
        "markdown_inline",
        "vim",
        "vimdoc",
      },
    },
  },
}
