return {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    opts = {
      -- your treesitter config
    },
  },
  {
    "nvim-neorg/neorg",
    ft = "norg",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("neorg").setup {
        load = {
          ["core.defaults"] = {},
          ["core.integrations.treesitter"] = {},
          -- ...
        },
      }
    end,
  },
}
