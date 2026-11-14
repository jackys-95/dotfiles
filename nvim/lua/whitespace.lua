local M = {}

local group = "TrailingWhitespace"

function M.setup()
  vim.api.nvim_set_hl(0, "TrailingWhitespace", { bg = "red", ctermbg = "red" })

  local augroup = vim.api.nvim_create_augroup(group, { clear = true })

  -- Highlight trailing whitespace in every window (match is window-local)
  vim.api.nvim_create_autocmd({ "BufWinEnter", "InsertLeave" }, {
    group = augroup,
    pattern = "*",
    command = [[match TrailingWhitespace /\s\+$/]],
  })

  -- Don't flag trailing space on the line you're currently typing on
  vim.api.nvim_create_autocmd("InsertEnter", {
    group = augroup,
    pattern = "*",
    command = [[match TrailingWhitespace /\s\+\%#\@<!$/]],
  })
end

return M
