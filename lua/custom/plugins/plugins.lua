---@param repo string
---@return string
local function gh(repo) return 'https://github.com/' .. repo end

local plugins = {
  gh 'RRethy/vim-illuminate',
  gh 'tpope/vim-repeat',
  gh 'tpope/vim-unimpaired',
  gh 'tpope/vim-rsi',
  gh 'JoosepAlviste/nvim-ts-context-commentstring',
  gh 'rhysd/git-messenger.vim',
  gh 'lambdalisue/suda.vim',
  gh 'stevearc/dressing.nvim',
  gh 'pearofducks/ansible-vim',
}
vim.pack.add(plugins)

vim.pack.add { gh 'mks-h/treesitter-autoinstall.nvim' }
require('treesitter-autoinstall').setup()

vim.pack.add { gh 'sindrets/diffview.nvim' }
require('diffview').setup {
  hooks = {
    diff_buf_read = function(_) vim.opt_local.wrap = false end,
  },
}

vim.pack.add { gh 'famiu/bufdelete.nvim' }
vim.keymap.set('n', '<leader>bd', '<cmd>Bdelete<CR>', { desc = 'Unload buffer' })
vim.keymap.set('n', '<leader>bD', '<cmd>Bdelete!<CR>', { desc = 'Unload buffer (force)' })

vim.pack.add { gh 'nvim-treesitter/nvim-treesitter-context' }
require('treesitter-context').setup {
  max_lines = 2,
}

vim.pack.add { gh 'MeanderingProgrammer/render-markdown.nvim' }
require('render-markdown').setup {
  completions = { blink = { enabled = true } },
}

vim.pack.add { gh 'rmagatti/auto-session' }
vim.o.sessionoptions = 'blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions,globals'
require('auto-session').setup {
  log_level = 'error',
  git_use_branch_name = true,
  pre_save_cmds = {
    function()
      --- Close DAP UI tab before saving session so that the tab isn't
      --- persisted in the session file
      if package.loaded['dap'] and package.loaded['dap-view'] then require('custom.dap.ui.tab').close(true) end
      if package.loaded['dap'] then
        local cfg = require('custom.dap.run_last').get_config()
        if cfg ~= nil then vim.g.DapSessionConfig = vim.json.encode(cfg) end
      end
    end,
  },
  vim.keymap.set('n', '<leader>S', require('auto-session.pickers').open_session_picker, {
    noremap = true,
    desc = 'List saved sessions',
  }),
}

vim.pack.add { gh 'windwp/nvim-ts-autotag' }
require('nvim-ts-autotag').setup()

vim.pack.add { gh 'dstein64/vim-startuptime' }
vim.g.startuptime_tries = 10

vim.pack.add { gh 'MagicDuck/grug-far.nvim' }
require('grug-far').setup {
  startInInsertMode = false,
}
vim.keymap.set({ 'x' }, '<leader>/', function() require('grug-far').open { visualSelectionUsage = 'auto-detect' } end, { desc = 'grug-far: Open' })
vim.keymap.set({ 'n' }, '<leader>//', function() require('grug-far').open() end, { desc = 'grug-far: Open' })
vim.keymap.set(
  { 'n' },
  '<leader>/w',
  function() require('grug-far').open { prefills = { search = vim.fn.expand '<cword>', flags = '--fixed-strings' } } end,
  { desc = 'grug-far: Search word under cursor' }
)

vim.pack.add { gh 'rcarriga/nvim-notify' }
vim.notify = require 'notify'
vim.notify.setup {
  background_colour = '#000000',
  stages = 'static',
  merge_duplicates = true,
}

vim.pack.add { gh 'rmagatti/goto-preview' }
require('goto-preview').setup {
  width = require('custom.layout').goto_preview.width,
  height = require('custom.layout').goto_preview.height,
  default_mappings = true,
  debug = false,
  opacity = 10,
  post_open_hook = nil,
}

vim.pack.add { gh 'hedyhli/outline.nvim' }
require('outline').setup()
vim.keymap.set('n', '<leader>o', '<cmd>Outline<CR>', { desc = 'Toggle outline' })

vim.pack.add { gh 'ray-x/lsp_signature.nvim' }
require('lsp_signature').setup()

vim.pack.add { gh 'danymat/neogen' }
require('neogen').setup()
vim.keymap.set('n', '<leader>ng', function() require('neogen').generate { type = 'any' } end, { desc = '[N]eogen [G]enerate' })

vim.pack.add { gh 'j-hui/fidget.nvim' }
require('fidget').setup {
  progress = {
    suppress_on_insert = true,
  },
  notification = {
    window = {
      winblend = 0,
    },
  },
}

vim.pack.add { gh 'stevearc/oil.nvim' }
require('oil').setup {
  delete_to_trash = true,
  view_options = {
    show_hidden = true,
    natural_order = true,
    is_always_hidden = function(name, _) return name == '..' or name == '.git' end,
  },
  float = {
    padding = 4,
    max_width = require('custom.layout').oil.float_max_width,
    preview_split = 'below',
    win_options = {
      winblend = 10,
    },
  },
  win_options = {
    winblend = 10,
    wrap = true,
  },
}
vim.keymap.set('n', '<leader>e', function() require('oil').open_float() end, {
  desc = 'Oil: [E]xplore directory of active buffer',
})
vim.keymap.set('n', '<leader>E', function() require('oil').open_float(vim.fn.getcwd()) end, {
  desc = 'Oil: [E]xplore CWD',
})

vim.pack.add { gh 'lervag/vimtex' }
local function get_editor(sys)
  local editor
  if sys == 'Darwin' then
    editor = 'skim'
  elseif sys == 'Linux' then
    editor = 'zathura'
  else -- windows?
    editor = 'zathura'
  end
  return editor
end
vim.g.vimtex_view_method = get_editor(vim.loop.os_uname().sysname)
vim.g.vimtex_quickfix_mode = 0

vim.pack.add { gh 'shortcuts/no-neck-pain.nvim' }
require('no-neck-pain').setup {
  width = require('custom.layout').no_neck_pain.width,
  minSideBufferWidth = 1, -- always enable side buffers
  buffers = {
    wo = {
      fillchars = 'eob: ',
    },
  },
}
vim.keymap.set('n', '<leader>z', function() require('no-neck-pain').toggle() end, { desc = 'Toggle centered view' })

vim.pack.add { gh 'p00f/clangd_extensions.nvim' }
require('clangd_extensions').setup {
  memory_usage = {
    border = 'single',
  },
  symbol_info = {
    border = 'single',
  },
}
vim.keymap.set('n', '<leader>ls', vim.cmd.ClangdShowSymbolInfo, { desc = 'Clangd: Show symbol info' })
vim.keymap.set('n', '<leader>lh', vim.cmd.ClangdSwitchSourceHeader, { desc = 'Clangd: Switch between source and header' })
vim.keymap.set('n', '<leader>lt', vim.cmd.ClangdTypeHierarchy, { desc = 'Clangd: Show type hierarchy' })

vim.pack.add { gh 'retran/meow.yarn.nvim', gh 'MunifTanjim/nui.nvim' }
require('meow.yarn').setup {
  window = {
    preview_height_ratio = 0.50,
  },
  preview_context_lines = vim.o.lines,
}
vim.keymap.set('n', 'ghT', function() require('meow.yarn').open_tree('type_hierarchy', 'supertypes') end, { desc = 'LSP: Type Hierarchy (Super)' })
vim.keymap.set('n', 'ght', function() require('meow.yarn').open_tree('type_hierarchy', 'subtypes') end, { desc = 'LSP: Type Hierarchy (Super)' })
vim.keymap.set('n', 'ghi', function() require('meow.yarn').open_tree('call_hierarchy', 'callers') end, { desc = 'LSP: Caller Hierarchy' })
vim.keymap.set('n', 'gho', function() require('meow.yarn').open_tree('call_hierarchy', 'callees') end, { desc = 'LSP: Callee Hierarchy' })

vim.pack.add { gh 'debugloop/telescope-undo.nvim' }
require('telescope').setup {
  extensions = {
    undo = vim.tbl_extend('error', require('custom.telescope').fullscreen_spec(), {
      vim_diff_opts = { ctxlen = 4 },
      preview_title = 'Diff',
    }),
  },
}
require('telescope').load_extension 'undo'
vim.keymap.set('n', '<leader>u', '<cmd>Telescope undo<cr>', { desc = 'undo history' })

vim.pack.add { gh 'NeogitOrg/neogit' }
require('neogit').setup {
  graph_style = require('custom.util').neogit_graph_style(),
}
vim.keymap.set('n', '<leader>gs', '<cmd>Neogit<cr>', { desc = 'Neogit: status' })
vim.keymap.set('n', '<leader>gc', '<cmd>Neogit commit<cr>', { desc = 'Neogit: commit popup' })
vim.keymap.set('n', '<leader>gd', '<cmd>Neogit diff<cr>', { desc = 'Neogit: diff' })

vim.pack.add { gh 'akinsho/git-conflict.nvim' }
---@diagnostic disable-next-line: missing-fields
require('git-conflict').setup { disable_diagnostics = true }

vim.pack.add { gh 'AckslD/nvim-neoclip.lua' }
require('neoclip').setup()
vim.keymap.set('n', '<leader>sC', require('telescope').extensions.neoclip.default, {
  noremap = true,
  desc = '[S]earch [C]lipboard history',
})

vim.pack.add { gh 'andythigpen/nvim-coverage' }
require('coverage').setup {
  auto_reload = true,
}

vim.pack.add { gh 'yorickpeterse/nvim-pqf' }
require('pqf').setup {
  signs = vim.g.have_nerd_font and {
    error = { text = '󰅚 ', hl = 'DiagnosticSignError' },
    warning = { text = '󰀪 ', hl = 'DiagnosticSignWarn' },
    info = { text = '󰋽 ', hl = 'DiagnosticSignInfo' },
    hint = { text = '󰌶 ', hl = 'DiagnosticSignHint' },
  } or {
    error = { text = 'E', hl = 'DiagnosticSignError' },
    warning = { text = 'W', hl = 'DiagnosticSignWarn' },
    info = { text = 'I', hl = 'DiagnosticSignInfo' },
    hint = { text = 'H', hl = 'DiagnosticSignHint' },
  },
}
