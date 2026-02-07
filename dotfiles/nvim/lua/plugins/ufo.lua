-- return {
--   {
--     "kevinhwang91/nvim-ufo",
--     dependencies = { "kevinhwang91/promise-async" },
--     lazy = false,
--     config = function()
--       -- Set fold options.
--       vim.o.foldcolumn = "1" -- "0" is not bad too
--       vim.o.foldlevel = 99 -- large value needed for ufo
--       vim.o.foldlevelstart = 99
--       vim.o.foldenable = true
--
--       -- Remap folding commands.
--       vim.keymap.set("n", "zR", require("ufo").openAllFolds, { silent = true })
--       vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { silent = true })
--
--       -- Setup ufo.
--       -- Option 1: coc.nvim as LSP client
--       -- (Requires installing coc.nvim separately; see below.)
--       -- require("ufo").setup()
--
--       -- Option 2: nvim-lsp as LSP client.
--       -- Uncomment if you are using nvim-lsp and have configured lspconfig.
--       -- local capabilities = vim.lsp.protocol.make_client_capabilities()
--       -- capabilities.textDocument.foldingRange = { dynamicRegistration = false, lineFoldingOnly = true }
--       -- local lspconfig = require("lspconfig")
--       -- for _, ls in ipairs(vim.lsp.get_active_clients()) do
--       --   lspconfig[ls].setup { capabilities = capabilities }
--       -- end
--       -- require("ufo").setup()
--
--       -- Option 3: Use treesitter (recommended).
--       require("ufo").setup {
--         provider_selector = function(bufnr, filetype, buftype)
--           return { "treesitter", "indent" }
--         end,
--       }
--
--       -- Option 4: Disable providers (not recommended).
--       -- require("ufo").setup({
--       --   provider_selector = function(bufnr, filetype, buftype)
--       --     return ""
--       --   end,
--       -- })
--     end,
--   },
--   -- Optionally, add coc.nvim as a separate plugin if you choose Option 1.
--   {
--     "neoclide/coc.nvim",
--     branch = "master",
--     build = "yarn install --frozen-lockfile",
--     event = "BufReadPost",
--   },
-- }

return {
  "kevinhwang91/nvim-ufo",
  lazy = false,  -- load ufo immediately (set to true if you prefer lazy loading)
  dependencies = {
    "kevinhwang91/promise-async",
  },
  config = function()
    -- Set Vim folding options for better integration with ufo.nvim.
    vim.o.foldcolumn = "0"       -- You can set this to "0" if desired.
    vim.o.foldlevel = 99         -- A large value for ufo to work properly.
    vim.o.foldlevelstart = 99
    vim.o.foldenable = false;

    -- Remap folding keybindings similar to your original config.
    vim.keymap.set("n", "zR", require("ufo").openAllFolds, { desc = "Open all folds" })
    vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { desc = "Close all folds" })

    -- Setup ufo.nvim.
    -- Option 1: Use treesitter and indent as providers (recommended)
    require("ufo").setup({
      provider_selector = function(bufnr, filetype, buftype)
        return { "treesitter", "indent" }
      end,
    })

    -- Option 2: (Alternative) Simple default setup
    -- require("ufo").setup()
    
    -- Option 3: (Alternative) Disable all providers
    -- require("ufo").setup({
    --   provider_selector = function(bufnr, filetype, buftype)
    --     return ""
    --   end,
    -- })
  end,
}
