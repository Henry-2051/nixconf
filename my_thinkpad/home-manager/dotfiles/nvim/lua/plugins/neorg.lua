return {
  "nvim-neorg/neorg",
  lazy = false, -- Disable lazy loading as some `lazy.nvim` distributions set `lazy = true` by default
  version = "*", -- Pin Neorg to the latest stable release
  dependencies = {
    { "pysan3/neorg-templates", dependencies = { "L3MON4D3/LuaSnip" } }, -- ADD THIS LINE
  },
  config = function()
    require("neorg").setup {
      load = {
        ["core.defaults"] = {},
        ["external.templates"] = {
          -- templates_dir = vim.fn.stdpath("config") .. "/templates/norg",
          -- default_subcommand = "add", -- or "fload", "load"
          -- keywords = { -- Add your own keywords.
          --   EXAMPLE_KEYWORD = function ()
          --     return require("luasnip").insert_node(1, "default text blah blah")
          --   end,
          -- },
          -- snippets_overwrite = {},
        },
        ["core.concealer"] = {
          config = { -- We added a `config` table!
            icon_preset = "varied", -- And we set our option here.
          },
        },
        ["core.qol.todo_items"] = {
          -- config = {
          --   create_todo_items = true,                  -- Automatically convert a non-TODO item to TODO when toggled
          --   create_todo_parents = false,               -- If a child TODO is updated, don't update the parent
          --   order = { "undone", "done", "pending" },   -- Default order for cycling through TODO states
          --   order_with_children = { "undone", "done" } -- Default order for TODOs with children
          -- }
        },
        ["core.dirman"] = { -- Manages Neorg workspaces
          config = {
            workspaces = {
              notes = "~/neorg-workspaces/notes",
              journals = "~/neorg-workspaces/journal",
              condensed_matter_physics = "~/neorg-workspaces/condensed_matter_physics",
              personal = "~/neorg-workspaces/personal"
            },
          },
        },
        ["core.journal"] = {
          config = {
            strategy = "flat",
            workspace = "journals",
          },
        },

        ["core.export"] = {
          ["export-dir"] = "/home/henry/neorg_exports/",
        }, -- Ensure core.export is properly loaded
        ["core.export.markdown"] = {
          config = {
            extension = "md",
            extensions = "all",
          },
        },
      },
    }
  end,
}
