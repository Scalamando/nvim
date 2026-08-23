if vim.g.did_load_autocmds_plugin then
  return
end
vim.g.did_load_autocmds_plugin = true

local function augroup(name)
  return vim.api.nvim_create_augroup('config_' .. name, { clear = true })
end

-- Highlight on yank
vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup 'highlight_yank',
  pattern = '*',
  callback = function()
    vim.hl.on_yank()
  end,
})

-- Close some filetypes with <q>
vim.api.nvim_create_autocmd('FileType', {
  group = augroup 'close_with_q',
  pattern = {
    'PlenaryTestPopup',
    'checkhealth',
    'dbout',
    'git',
    'gitsigns-blame',
    'grug-far',
    'help',
    'lspinfo',
    'neotest-output',
    'neotest-output-panel',
    'neotest-summary',
    'notify',
    'qf',
    'spectre_panel',
    'startuptime',
    'tsplayground',
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set('n', 'q', function()
        vim.cmd 'close'
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = 'Quit buffer',
      })
    end)
  end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd({ 'FileType' }, {
  group = augroup 'json_conceal',
  pattern = { 'json', 'jsonc', 'json5' },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Activate treesitter
vim.api.nvim_create_autocmd('FileType', {
  pattern = {
    'bash',
    'c',
    'diff',
    'go',
    'javascript',
    'lua',
    'luadoc',
    'markdown',
    'markdown_inline',
    'python',
    'yaml',
    'typst',
    'tsx',
    'toml',
    'svelte',
    'scss',
    'rust',
    'ruby',
    'regex',
    'prisma',
    'php',
    'perl',
    'nix',
    'make',
    'json',
    'json5',
    'jsdoc',
    'http',
    'gomod',
    'go-template',
    'godot-resource',
    'gdscript',
    'dockerfile',
    'css',
    'cpp',
    'comment',
    'query',
    'sql',
    'typescript',
    'typescriptreact',
    'vim',
    'vimdoc',
    'vue',
  },
  callback = function(args)
    local buf, filetype = args.buf, args.match

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then
      return
    end

    -- check if parser exists and load it
    if not vim.treesitter.language.add(language) then
      return
    end
    -- enables syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- enables treesitter based folds
    -- for more info on folds see `:help folds`
    -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    -- vim.wo.foldmethod = 'expr'

    -- enables treesitter based indentation
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
