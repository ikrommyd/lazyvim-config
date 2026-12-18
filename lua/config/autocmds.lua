-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Cython (.pyx/.pxd/.pxi, filetype "pyrex"): when CTRL-] finds several tags
-- with the same name, prefer the current module (foo.pyx/.pxd/.pxi), then
-- the current directory; ties keep Vim's own order.
local function module_stem(path)
  return (path:gsub("%.[^./]*$", ""))
end

function _G.cython_tagfunc(pattern, flags, info)
  if flags:find("i") then
    return vim.NIL -- insert-mode completion: use the normal tag search
  end
  -- Ctrl-] on a word: ask cython-lsp first, fall back to the tags file.
  if flags:find("c") and #vim.lsp.get_clients({ bufnr = 0, name = "cython_lsp" }) > 0 then
    local res = vim.lsp.tagfunc(pattern, flags)
    if type(res) == "table" and #res > 0 then
      return res
    end
  end
  local expr = flags:find("r") and pattern or "^" .. vim.fn.escape(pattern, [[\.*$^~[]]) .. "$"
  local cur = vim.fn.fnamemodify(info.buf_ffname, ":p")
  local tags = vim.fn.taglist(expr, cur)
  local score = {}
  for i, t in ipairs(tags) do
    local f = vim.fn.fnamemodify(t.filename, ":p")
    local rank = module_stem(f) == module_stem(cur) and 0 or vim.fs.dirname(f) == vim.fs.dirname(cur) and 1 or 2
    score[t] = rank * 1e6 + i
  end
  table.sort(tags, function(a, b)
    return score[a] < score[b]
  end)
  return tags
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "pyrex",
  callback = function(ev)
    vim.bo[ev.buf].tagfunc = "v:lua.cython_tagfunc"
  end,
})
