-- Neo-tree is a Neovim plugin to browse the file system
-- https://github.com/nvim-neo-tree/neo-tree.nvim

vim.pack.add {
  { src = 'https://github.com/nvim-neo-tree/neo-tree.nvim', version = vim.version.range '*' },
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/MunifTanjim/nui.nvim',
}

vim.keymap.set('n', '\\', function() require('neo-tree.command').execute { position = 'current' } end, { desc = 'NeoTree reveal', silent = true })

require('neo-tree').setup {
  event_handlers = {
    {
      event = 'neo_tree_buffer_enter',
      handler = function(_) vim.cmd [[ setlocal relativenumber ]] end,
    },
  },
  filesystem = {
    hijack_netrw_behavior = 'disabled',
    window = {
      mappings = {
        ['\\'] = 'close_window',
      },
    },
  },
}
