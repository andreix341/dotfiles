return {
  "petertriho/nvim-scrollbar",
  dependencies = {
    "kevinhwang91/nvim-hlslens",
  },
  event = "VeryLazy",
  config = function()
    require("scrollbar").setup({
      scrollbar = {
        show = true,
        visibility = "all",
        hide_if_all_visible = false, -- hide scrollbar when everything fits on screen
        thumb = {
          highlight = "#4f4f4f", -- scrollbar handle color
        },
      },
      marks = {
        Search = { highlight = { fg = "#ffcc00" } }, -- bright yellow like VS Code
        Error = { highlight = { fg = "#ff5555" } },
        Warn = { highlight = { fg = "#ffaa00" } },
        Info = { highlight = { fg = "#88ccff" } },
        Hint = { highlight = { fg = "#77dd77" } },
      },
      providers = {
        search = true, -- ← this is the key for in-file search/occurrences
        diagnostic = true,
        gitsigns = true, -- optional: shows git changes
      },
    })

    require("hlslens").setup({
      calm_down = true,
      nearest_only = false,
    })

    -- Optional: make * and # also show highlights nicely
    vim.keymap.set("n", "*", function()
      vim.fn.execute("normal! *")
      require("hlslens").start()
    end)

    vim.keymap.set("n", "#", function()
      vim.fn.execute("normal! #")
      require("hlslens").start()
    end)
  end,
}
