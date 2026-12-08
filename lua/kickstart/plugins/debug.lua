-- debug.lua
--
-- Shows how to use the DAP plugin to debug your code.
--
-- Primarily focused on configuring the debugger for Go, but can
-- be extended to other languages as well. That's why it's called
-- kickstart.nvim and not kitchen-sink.nvim ;)

local function set_breakpoint(prompt, setter)
  vim.ui.input({ prompt = prompt }, function(input)
    if input == nil then
      vim.notify('No input provided', vim.log.levels.WARN)
    else
      input = string.gsub(input, '%s+', '')
      if input == '' then vim.notify('Setting standard breakpoint', vim.log.levels.INFO) end
      setter(input)
    end
  end)
end

vim.pack.add {
  'https://github.com/mfussenegger/nvim-dap',
  'https://github.com/nvim-telescope/telescope-dap.nvim',
  'https://codeberg.org/Jorenar/nvim-dap-disasm.git',
  'https://github.com/igorlfs/nvim-dap-view',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/jay-babu/mason-nvim-dap.nvim',
  'https://github.com/leoluz/nvim-dap-go',
  'https://github.com/mfussenegger/nvim-dap-python',
}

require('dap-view').setup {
  winbar = {
    sections = { 'scopes', 'threads', 'watches', 'breakpoints', 'exceptions', 'repl', 'disassembly' },
    default_section = 'scopes',
  },
  windows = {
    -- `prev` is the last used position, might be nil
    position = function(prev)
      local wins = vim.api.nvim_tabpage_list_wins(0)

      -- Restores previous position if terminal is visible
      if vim.iter(wins):find(function(win) return vim.w[win].dapview_win_term end) then return prev end

      local count = vim.tbl_count(vim
        .iter(wins)
        :filter(function(win)
          local buf = vim.api.nvim_win_get_buf(win)
          local valid_buftype = vim.tbl_contains({ '', 'help', 'prompt', 'quickfix', 'terminal' }, vim.bo[buf].buftype)
          local dapview_win = vim.w[win].dapview_win or vim.w[win].dapview_win_term
          return valid_buftype and not dapview_win
        end)
        :totable())

      return (count > 1 or vim.o.columns < require('custom.layout').telescope.fullscreen.min_width) and 'below' or 'left'
    end,
    size = function(pos) return pos == 'below' and 0.33 or 0.5 end,
    terminal = {
      -- `pos` is the position for the regular window
      position = function(pos) return pos == 'below' and 'right' or 'above' end,
      size = 0.25,
    },
  },
}
require('dap-disasm').setup {}

vim.api.nvim_create_autocmd({ 'FileType' }, {
  pattern = { 'dap-view', 'dap-repl', 'dap-disassembly' }, -- dap-repl is set by `nvim-dap`
  callback = function(args)
    vim.wo.relativenumber = true
    vim.keymap.set('n', '<Tab>', '<CR>', { silent = true, remap = true, buffer = args.buf })
    vim.keymap.set('n', '<Right>', function() require('dap-view').navigate { count = vim.v.count1, wrap = true } end, { buffer = args.buf })
    vim.keymap.set('n', '<Left>', function() require('dap-view').navigate { count = -vim.v.count1, wrap = true } end, { buffer = args.buf })
  end,
})

-- Basic debugging keymaps, feel free to change to your liking!
vim.keymap.set('n', '<F5>', function() require('dap').continue() end, { desc = 'Debug: Start/Continue' })
vim.keymap.set('n', '<F1>', function() require('dap').step_into() end, { desc = 'Debug: Step Into' })
vim.keymap.set('n', '<F2>', function() require('dap').step_over() end, { desc = 'Debug: Step Over' })
vim.keymap.set('n', '<F3>', function() require('dap').step_out() end, { desc = 'Debug: Step Out' })
vim.keymap.set('n', '<leader>bb', function() require('custom.dap.persistent_breakpoints').toggle_breakpoint() end, { desc = 'Debug: Toggle Breakpoint' })
vim.keymap.set(
  'n',
  '<leader>bB',
  function() set_breakpoint('Condition: ', require('custom.dap.persistent_breakpoints').set_breakpoint) end,
  { desc = 'Debug: Set Breakpoint' }
)
vim.keymap.set(
  'n',
  '<leader>bl',
  function() set_breakpoint('Log message: ', require('custom.dap.persistent_breakpoints').set_log_point) end,
  { desc = 'Debug: Set log point' }
)
vim.keymap.set('n', '<leader>bc', function()
  require('custom.dap.persistent_breakpoints').clear_breakpoints()
  require 'notify'('Breakpoints cleared', 'warn')
end, { desc = 'Debug: Clear Breakpoints' })
vim.keymap.set('n', '<F4>', function() require('dap').run_to_cursor() end, { desc = 'Debug: Continue to cursor position' })
vim.keymap.set('n', '<F6>', function() require('dap').terminate() end, { desc = 'Debug: Terminate session.' })
-- Toggle to see last session result. Without this, you can't see session output in case of unhandled exception.
vim.keymap.set('n', '<F7>', function() require('custom.dap.ui.tab').toggle(true) end, { desc = 'Debug: Toggle UI.' })
vim.keymap.set('n', '<F8>', function() require('custom.dap.run_last').run_last() end, { desc = 'Debug: Run last session' })

local dap = require 'dap'

require('mason-nvim-dap').setup {
  -- Makes a best effort to setup the various debuggers with
  -- reasonable debug configurations
  automatic_installation = true,

  -- You can provide additional configuration to the handlers,
  -- see mason-nvim-dap README for more information
  handlers = {},

  -- You'll need to check that you have the required things installed
  -- online, please don't ask me how to install them :)
  ensure_installed = {
    -- Update this to ensure that you have the debuggers for the langs you want
    -- 'delve',
  },
}

local telescope = require 'telescope'
telescope.load_extension 'dap'

vim.keymap.set('n', '<leader>sb', function()
  telescope.extensions.dap.list_breakpoints {
    preview = { hide_on_startup = false },
    show_line = false,
    path_display = function(_, path)
      local relpath = require('custom.util').string_remove_prefix(path, vim.fn.getcwd(0) .. '/')
      local tail = require('telescope.utils').path_tail(relpath)
      local highlights = {
        { { 0, #relpath - #tail }, 'Conceal' },
        { { #relpath - #tail, #relpath }, 'Boolean' },
      }

      return relpath, highlights
    end,
  }
end, { desc = 'Debug: [S]earch [B]reakpoints' })

vim.keymap.set(
  'n',
  '<leader>sF',
  function() telescope.extensions.dap.frames { preview = { hide_on_startup = false } } end,
  { desc = 'Debug: [S]earch [F]rames' }
)

-- Change breakpoint icons
vim.api.nvim_set_hl(0, 'DapBreak', { fg = '#e51400' })
vim.api.nvim_set_hl(0, 'DapStop', { fg = '#ffcc00' })
local breakpoint_icons = vim.g.have_nerd_font
    and { Breakpoint = '', BreakpointCondition = '', BreakpointRejected = '', LogPoint = '', Stopped = '' }
  or { Breakpoint = '●', BreakpointCondition = '⊜', BreakpointRejected = '⊘', LogPoint = '◆', Stopped = '⭔' }
for type, icon in pairs(breakpoint_icons) do
  local tp = 'Dap' .. type
  local hl = (type == 'Stopped') and 'DapStop' or 'DapBreak'
  vim.fn.sign_define(tp, { text = icon, texthl = hl, numhl = hl })
end

--- Set all termination events to make sure they work with any debug adapter
---@param id string
---@param action function
local function set_termination_events(id, action)
  dap.listeners.before.event_terminated[id] = action
  dap.listeners.before.event_exited[id] = action
  dap.listeners.before.disconnect[id] = action
end

dap.listeners.after.event_initialized['dapui_config'] = function(_, _) require('custom.dap.ui.tab').open() end
dap.listeners.after.event_initialized['store_config'] = function(session, _) require('custom.dap.run_last').save_config(session) end
dap.listeners.after.event_initialized['custom_dap_util'] = function(_, _) require('custom.dap.util').set_keymaps() end

set_termination_events('dapui_config', function() require('custom.dap.ui.tab').close(false, false) end)

-- Install golang specific config
require('dap-go').setup {
  delve = {
    -- On Windows delve must be run attached or it crashes.
    -- See https://github.com/leoluz/nvim-dap-go/blob/main/README.md#configuring
    detached = vim.fn.has 'win32' == 0,
  },
}

-- Install python specific config
require('dap-python').setup()
-- Setup additional adapter/configuration definitions
require 'custom.dap'
