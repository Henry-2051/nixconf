local caps_lock_notified = false

-- Function to check if Caps Lock is enabled (Unix-like systems)
local function is_caps_lock_on()
    local result = vim.fn.system("xset q | grep 'Caps Lock' | awk '{print $4}'")
    return result == "on"
end

-- Reset notification state when entering insert mode
vim.api.nvim_create_autocmd({ "InsertCharPre" }, {
    callback = function()
        local mode = vim.api.nvim_get_mode().mode
        if mode == "i" then
            caps_lock_notified = false
        end
    end
})

-- Check key presses outside insert mode
vim.on_key(function(char)
    local mode = vim.api.nvim_get_mode().mode
    if mode ~= "n" and mode ~= "c" then
        return
    end

    -- Check if Caps Lock is on and not already notified
    if is_caps_lock_on() and not caps_lock_notified then
        caps_lock_notified = true
        require("notify")("Caps Lock might be on 🤖", "warn", {
            title = "Caps Lock Warning",
            timeout = 3000,
        })
    end
end, vim.api.nvim_create_namespace("CapsLockWarn"))

-- Function to open a journal entry for the first day of the current month
local function open_monthly_journal()
  -- Get the current date (using Lua's os.date function)
  local current_year = os.date "%Y"
  local current_month = os.date "%m"

  -- Create the date string for the first day of the current month
  local journal_date = current_year .. "-" .. current_month .. "-01"

  -- Use Neorg's custom journal command to open the entry for the calculated date
  vim.cmd("Neorg journal custom " .. journal_date)
end

-- NOTE : jump to : <startofmapping>

-- Function to open a journal entry for the Monday of the current week
local function open_weekly_journal()
  -- Get the current date and day of the week (1 = Sunday, 2 = Monday, etc.)
  local current_year = os.date "%Y"
  local current_month = os.date "%m"
  local current_day = os.date "%d"
  local current_weekday = os.date("*t").wday

  -- Calculate how many days we need to subtract to get to the last Monday
  local days_to_monday = (current_weekday - 2) % 7

  -- Subtract that number of days to get to Monday
  local time_in_seconds = os.time { year = current_year, month = current_month, day = current_day }
  local monday_time_in_seconds = time_in_seconds - (days_to_monday * 86400)

  -- Get the date for Monday in the correct format
  local monday_date = os.date("%Y-%m-%d", monday_time_in_seconds)

  -- Use Neorg's custom journal command to open the entry for the calculated Monday
  vim.cmd("Neorg journal custom " .. monday_date)
end

local uv = vim.loop -- Import Neovim's libuv wrapper for async


local function toggle_render_markdown()
    local ms = require("render-markdown.state")
    local m = require("render-markdown")
    if ms.enabled then
        m.disable()
    else
        m.enable()
    end
end

local function export_neorg_to_pdf()
  -- Get the current filename without the extension
  local filename = vim.fn.expand('%:t:r')
  local export_dir = "/home/henry/neorg_exports/"
  -- Define the filenames for markdown and PDF output
  local md_file = filename .. ".md"
  local pdf_file = filename .. ".pdf"

  -- Run the Neorg command to export to markdown
  vim.cmd("Neorg export to-file " .. export_dir .. md_file)

  -- Define a function to run pandoc after the markdown file is created
  local function run_pandoc_when_file_exists()
    -- Define the pandoc command to convert the markdown file to a PDF
    local pandoc_cmd = "pandoc " ..
    export_dir .. md_file .. " -o " .. export_dir .. pdf_file .. " -V geometry:margin=1in"

    -- Run the pandoc command in the shell
    os.execute(pandoc_cmd)

    -- Print a completion message
    print("Sucessfully exported markdown to pdf")
  end

  -- Start the polling function after an arbitary time has passed to allow the markdown file to be created 
  -- for larger files a larger timer would be needed when this happens it is probably a good idea to wait for the 
  -- previous command to finish using something like an event then running the pandoc function
  uv.new_timer():start(120, 0, vim.schedule_wrap(run_pandoc_when_file_exists))
end

-- Variable to keep track of whether auto-export is enabled
local auto_export_enabled = false

-- Function to toggle the auto-export on save
local function toggle_auto_export()
  if auto_export_enabled then
    -- If auto-export is enabled, remove the autocommand
    vim.api.nvim_del_augroup_by_name("AutoExportNeorg")
    print("Auto-export on save disabled.")
  else
    -- If auto-export is disabled, create the autocommand
    vim.api.nvim_create_augroup("AutoExportNeorg", { clear = true })
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = "AutoExportNeorg",
      pattern = "*.norg",
      callback = function()
        export_neorg_to_pdf()
      end,
      desc = "Automatically export Neorg file to PDF on save",
    })
    print("Auto-export on save enabled.")
  end

  -- Toggle the state
  auto_export_enabled = not auto_export_enabled
end


-- Function to generate the g++ command for C++ files, supporting multi-file projects
local function current_file_cpp_command()
    vim.cmd('w') -- Save the current file

    local current_file = vim.fn.expand('%:p') -- Absolute path of the current file
    local output = vim.fn.expand('%:r') -- Base name for the output executable

    -- Get the current file's directory
    local project_dir = vim.fn.expand('%:p:h')
    local project_file = project_dir .. '/project.txt' -- Path to the project file
    -- local command_prefix = 'g++ -std=c++23 -pedantic-errors -Wall -Weffc++ -Wextra -Wconversion -Wsign-conversion -ggdb -g3 '

    local command_prefix = 'g++ -std=c++23 -pedantic-errors -Wall -Weffc++ -Wextra -Wconversion -Wsign-conversion -O2 '
    local header_directory_prefix = '-I' .. project_dir .. "/includes "


    local cmd = ''

    -- Check if the project file exists and is readable
    if vim.fn.filereadable(project_file) == 1 then
        -- Read all lines from the project file
        local file_list = vim.fn.readfile(project_file)

        -- Process each file name: append .cpp if not already present
        local cpp_files = {}
        for _, fname in ipairs(file_list) do
            -- Trim whitespace from the file name
            local trimmed_fname = fname:gsub("^%s*(.-)%s*$", "%1")
            if trimmed_fname ~= "" then
                -- Append .cpp if the extension is not already present
                if not trimmed_fname:match("%.cpp$") then
                    trimmed_fname = trimmed_fname .. '.cpp'
                end

                -- Construct the full path of the C++ source file
                local full_path = project_dir .. '/' .. trimmed_fname

                -- Check if the source file exists
                if vim.fn.filereadable(full_path) == 1 then
                    table.insert(cpp_files, '"' .. full_path .. '"') -- Quote paths to handle spaces
                else
                    vim.notify("File not found: " .. full_path, vim.log.levels.ERROR)
                end
            end
        end

        if #cpp_files > 0 then
            -- Concatenate all cpp files into a single string separated by spaces
            local cpp_files_str = table.concat(cpp_files, ' ')

            -- Construct the g++ command with all listed source files
            cmd = command_prefix ..
                  header_directory_prefix ..
                  cpp_files_str ..
                  ' -o "' .. output .. '" && ' .. output
        else
            -- No cpp files listed or found
            vim.notify("No valid C++ files found in project.txt", vim.log.levels.ERROR)
            return ''
        end
    else
        -- If project.txt doesn't exist, compile only the current file
        cmd = command_prefix ..
              header_directory_prefix ..
              current_file ..
              ' -o ' .. output .. ' && ' .. output
    end
    return cmd
end


-- Alternative keybinding using vim.keymap.set (for Neovim 0.7+)
-- vim.keymap.set('n', '<F5>', compile_and_run_terminal, { noremap = true, silent = true })
local function current_file_lua_command()
    vim.cmd('w')

    local file = vim.fn.expand('%:p')

    local cmd = 'lua ' .. file
    return cmd
end


local function run_cmd_in_terminal(cmd)
    -- Define floating window dimensions
    local width = math.floor(vim.o.columns * 0.6)
    local height = math.floor(vim.o.lines * 0.9)
    local row = math.floor((vim.o.lines - height) / 2)
    local col = math.floor((vim.o.columns - width) * 0.90)

    -- Create a new buffer
    local buf = vim.api.nvim_create_buf(false, true)

    -- Define floating window options
    local opts = {
        style = 'minimal',
        relative = 'editor',
        width = width,
        height = height,
        row = row,
        col = col,
        border = 'single',
    }

    -- Open the floating window
    local win = vim.api.nvim_open_win(buf, true, opts)

    -- Start terminal in the buffer and execute the command
    -- local job_id = vim.fn.termopen('echo ' .. '"' .. cmd .. '"')

    local job_id = vim.fn.termopen(cmd)

    if job_id <= 0 then
        vim.notify("Failed to start terminal job", vim.log.levels.ERROR)
        return
    end

    -- Make the terminal window active and enter insert mode
    vim.api.nvim_set_current_win(win)
    vim.cmd('startinsert')
end

-- local function multi_file_cpp_cmd()
--
-- end

local function compile_and_run_terminal()
    local extension = vim.fn.expand('%:e')
    local cmd = ''

    if extension == 'lua' then
        cmd = current_file_lua_command()
    elseif extension == 'cpp' or extension == 'hpp' then
        cmd = current_file_cpp_command()
    else
        vim.notify("Unsuported file type: " .. extension, vim.log.levels.WARN)
    end

    if cmd ~= '' then
        run_cmd_in_terminal(cmd)
    else
        vim.notify("Empty command section", vim.log.levels.WARN)
    end
end
-- create a user command to compile and run

vim.api.nvim_create_user_command(
  "CompileAndRun",
  compile_and_run_terminal,
  { nargs = 0 }
)

-- Create a user command to toggle auto-export
vim.api.nvim_create_user_command(
  "ToggleAutoExport",
  toggle_auto_export,
  { nargs = 0 }
)
require "nvchad.mappings"

-- add yours here
-- startofmapping

local map = vim.keymap.set

-- map("n", "<leader>po", "<CMD> :lua require('harpoon.mark').add_file()<CR>")

-- debugger keybindings 

-- map("n", "<leader>db", "<CMD> DapToggleBreakpoint <CR>", {desc = "Add breakpoint at line"})
-- map("n", "<leader>dr", "<CMD> DapContinue <CR>", {desc = "Start or continue the debugger"})

-- custom keymaps for working with c++ files (compilation and running f6 to use a makefile, f5 without)
-- Search help tags
map("n", "<leader>ht", require('telescope.builtin').help_tags, { desc = "Help Tags" })

-- Search old files
map("n", "<leader>fo", require('telescope.builtin').oldfiles, { desc = "Old Files" })

-- List git branches
map("n", "<leader>gb", require('telescope.builtin').git_branches, { desc = "Git Branches" })

-- Show git status
map("n", "<leader>gs", require('telescope.builtin').git_status, { desc = "Git Status" })

-- Find commands
map("n", "<leader>fc", require('telescope.builtin').commands, { desc = "Commands" })

-- Harpoon keymaps 




-- Search diagnostics
-- map("n", "<leader>di", require('telescope.builtin').diagnostics, { desc = "Diagnostics" })

-- Search marks (like jump marks)
map("n", "<leader>m", require('telescope.builtin').marks, { desc = "Marks" })

-- Search buffers (if not already mapped)
map("n", "<leader>fb", require('telescope.builtin').buffers, { desc = "Buffers" })
map("n", "<leader>ca", "<CMD>lua vim.lsp.buf.code_action()<CR>")
map('n', '<F5>', '<CMD>CompileAndRun<CR>', { noremap = true, silent = true })

-- Custom keymaps for nvim-cmp
map("n", "-", "<CMD>Oil<CR>", { desc = "Open parent directory" })
local cmp = require "cmp"
local cmp_mappings = {
      -- Remap Up/Down arrows and keep C-n/C-p
      ["<C-j>"] = cmp.mapping.select_next_item { behavior = cmp.SelectBehavior.Insert },
      ["<C-k>"] = cmp.mapping.select_prev_item { behavior = cmp.SelectBehavior.Insert },
      ["<Down>"] = cmp.mapping.select_next_item { behavior = cmp.SelectBehavior.Select },
      ["<Up>"] = cmp.mapping.select_prev_item { behavior = cmp.SelectBehavior.Select },

      ['<C-b>'] = cmp.mapping.scroll_docs(-4),
      ['<C-f>'] = cmp.mapping.scroll_docs(4),
      ['<C-Space>'] = cmp.mapping.complete(),
      ['<C-e>'] = cmp.mapping.abort(),

      -- Intellij-like mapping
      ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              local entry = cmp.get_selected_entry()
              if not entry then
                cmp.select_next_item { behavior = cmp.SelectBehavior.Select }
              end
              cmp.confirm()
            elseif require("luasnip").expand_or_jumpable() then
              require("luasnip").expand_or_jump()
            else
              fallback()
            end
      end, { "i", "s" }),

      ["<CR>"] = cmp.mapping.confirm {
        behavior = cmp.ConfirmBehavior.Insert,
        select = true,
      },

      ["<C-l>"] = cmp.mapping.confirm {
        behavior = cmp.ConfirmBehavior.Insert,
        select = true,
      },
      -- ["<Right>"] = cmp.mapping.confirm {
      --   behavior = cmp.ConfirmBehavior.Insert,
      --   select = true,
      -- },
}
cmp.setup {
  mapping = cmp_mappings,
}

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

map({ "n", "t" }, "<A-i>", function()
  require("nvchad.term").toggle {
    pos = "float",
    id = "floatTerm",
    float_opts = {
      row = 0.05,
      col = 0.30,
      width = 0.7,
      height = 0.80,
    },
  }
end, { desc = "terminal toggle floating term" })

-- load the session for the current directory
map("n", "<leader>qs", function()
  require("persistence").load()
end)

-- select a session to load
map("n", "<leader>qS", function()
  require("persistence").select()
end)

-- load the last session
map("n", "<leader>ql", function()
  require("persistence").load { last = true }
end)

-- stop Persistence => session won't be saved on exit
map("n", "<leader>qd", function()
  require("persistence").stop()
end)

-- define the keybinding for nabla to work with math expressions
map('n', '<leader>l', function() require('nabla').popup({ border = "single" }) end, { noremap = true, silent = true })

-- vim.g.tmux_navigator_no_mappings = 1;

for _, mode in ipairs({'n', 'i', 't'}) do
  map(mode, '<C-h>', '<Cmd>TmuxNavigateLeft<CR>',  {silent=true})
  map(mode, '<C-j>', '<Cmd>TmuxNavigateDown<CR>',  {silent=true})
  map(mode, '<C-k>', '<Cmd>TmuxNavigateUp<CR>',    {silent=true})
  map(mode, '<C-l>', '<Cmd>TmuxNavigateRight<CR>', {silent=true})
end

vim.api.nvim_create_user_command(
  "ExportNeorgToPdf",
  function()
    export_neorg_to_pdf()
  end,
  { nargs = 0 } -- The command requires 0 arguments
)

-- Define the Neovim command for :Neorg journal month
vim.api.nvim_create_user_command(
  "NeorgJournalMonth",
  open_monthly_journal,
  { nargs = 0 } -- No arguments are needed
)

-- Define the Neovim command for :Neorg journal week
vim.api.nvim_create_user_command(
  "NeorgJournalWeek",
  open_weekly_journal,
  { nargs = 0 } -- No arguments are needed
)

vim.api.nvim_create_user_command(
  "MarkdownPrettify",
  toggle_render_markdown,
  { nargs = 0 }
)

map("n", "<leader>ep", "<CMD>ExportNeorgToPdf<CR>", { desc = "Export current Neorg file to PDF" })

map('n', '<leader>um', toggle_render_markdown, { desc = "Toggle Markdown Rendering" })
