local M = {}

local group = "TrailingWhitespace"

function M.setup()
  vim.api.nvim_set_hl(0, "TrailingWhitespace", { bg = "red", ctermbg = "red" })

  local augroup = vim.api.nvim_create_augroup(group, { clear = true })

  -- match is window-local, so set or clear it whenever a window's buffer changes.
  -- md-render pads its preview lines with spaces and flags those buffers with
  -- b:md_render.
  local function highlight(pattern)
    if vim.b.md_render then
      vim.cmd("match none")
    else
      vim.cmd("match TrailingWhitespace /" .. pattern .. "/")
    end
  end

  vim.api.nvim_create_autocmd({ "BufWinEnter", "WinEnter", "InsertLeave" }, {
    group = augroup,
    callback = function()
      highlight([[\s\+$]])
    end,
  })

  -- Don't flag trailing space on the line you're currently typing on
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = augroup,
    callback = function()
      highlight([[\s\+\%#\@<!$]])
    end,
  })
end

return M
