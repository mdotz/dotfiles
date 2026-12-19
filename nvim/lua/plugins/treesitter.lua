-- nvim-treesitter's main branch: no more `configs.setup{ highlight, indent, auto_install }`.
-- Highlighting and indent are turned on per buffer here, and a missing parser
-- is installed the first time its filetype is opened (needs the tree-sitter CLI).
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local ts = require('nvim-treesitter')
    local available = {}
    for _, lang in ipairs(ts.get_available()) do
      available[lang] = true
    end

    vim.api.nvim_create_autocmd('FileType', {
      group = vim.api.nvim_create_augroup('treesitter_start', { clear = true }),
      callback = function(args)
        local buf = args.buf
        local lang = vim.treesitter.language.get_lang(args.match)
        if not lang or not available[lang] then
          return
        end

        local function start()
          if vim.api.nvim_buf_is_valid(buf) and pcall(vim.treesitter.start, buf, lang) then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end

        if vim.list_contains(ts.get_installed(), lang) then
          start()
        else
          ts.install(lang):await(vim.schedule_wrap(start))
        end
      end,
    })
  end,
}
