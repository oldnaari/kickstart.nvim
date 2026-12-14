-- Search emoji by name or keyword and insert one after the cursor.
--
-- The list is data/emoji.json, built by bin/emoji-data from open datasets:
-- Unicode's emoji list and names, CLDR keywords in English, Russian and
-- Armenian, emojilib, and gemoji's :shortcodes:. Kaomoji follow the emoji.
-- Each entry is { emoji, name, keywords }; the picker matches the name and the
-- keywords, and shows the keywords dimmed.

local M = {}

M.path = require('prose').root .. '/data/emoji.json'

M.install_hint = 'rebuild it with bin/emoji-data'

---Whether the emoji list exists.
function M.available()
  return vim.uv.fs_stat(M.path) ~= nil
end

local entries -- the decoded list, read on the first pick

local function load()
  if not entries then
    entries = vim.json.decode(table.concat(vim.fn.readfile(M.path), '\n'))
  end
  return entries
end

local function make_entry(e)
  return {
    value = e,
    ordinal = e[2] .. ' ' .. e[3],
    display = function()
      local head = e[1] .. '  ' .. e[2]
      if e[3] == '' then
        return head
      end
      local line = head .. '  ' .. e[3]
      return line, { { { #head, #line }, 'Comment' } }
    end,
  }
end

function M.pick()
  if not pcall(require, 'telescope') then
    vim.notify('Emoji picker needs telescope.nvim', vim.log.levels.ERROR, { title = 'Prose' })
    return
  end
  if not M.available() then
    vim.notify('No emoji list found: ' .. M.install_hint, vim.log.levels.ERROR, { title = 'Prose' })
    return
  end

  local actions = require 'telescope.actions'
  local conf = require('telescope.config').values
  -- Like Telescope's own symbols picker: stay in Insert mode if we came from it.
  local insert = vim.fn.mode() == 'i' and actions.insert_symbol_i or actions.insert_symbol
  local opts = require('telescope.themes').get_dropdown { prompt_title = 'Emoji' }

  require('telescope.pickers')
    .new(opts, {
      finder = require('telescope.finders').new_table { results = load(), entry_maker = make_entry },
      sorter = conf.generic_sorter(opts),
      attach_mappings = function()
        actions.select_default:replace(insert)
        return true
      end,
    })
    :find()
end

return M
