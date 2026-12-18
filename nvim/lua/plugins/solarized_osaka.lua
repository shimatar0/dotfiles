return {
  "craftzdog/solarized-osaka.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    vim.opt.termguicolors = true
    vim.opt.background = "light"
    require("solarized-osaka").setup({
      transparent = false,
    })
    vim.cmd.colorscheme("solarized-osaka-light")
  end,
}
