-- In custom/plugins.lua
return {
  "rcarriga/nvim-notify",
  config = function()
    require("notify").setup({
      -- you can configure it here as you like
    })
    vim.notify = require("notify") -- replacing default vim.notify
  end,
}
