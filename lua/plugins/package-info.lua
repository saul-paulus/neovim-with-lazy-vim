return {
  "vuki656/package-info.nvim",
  dependencies = { "MunifTanjim/nui.nvim" },
  event = "BufRead package.json",
  opts = {},
  -- Upstream does not ship .txt help files, causing lazy.nvim helptags E151.
  -- Create a stub doc file so helptags generation does not fail.
  build = function()
    local doc = vim.fn.stdpath("data") .. "/lazy/package-info.nvim/doc/package-info.txt"
    if vim.fn.filereadable(doc) == 0 then
      vim.fn.mkdir(vim.fn.fnamemodify(doc, ":h"), "p")
      vim.fn.writefile({
        "*package-info.txt*  Package information for Neovim",
        "",
        "Stub help file to prevent lazy.nvim helptags E151 error.",
        "Upstream package-info.nvim does not ship .txt help files.",
        "",
        "vim:tw=78:ts=8:noet:ft=help:norl:",
      }, doc)
    end
  end,
}
