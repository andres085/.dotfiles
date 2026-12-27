return {
  {
    "folke/tokyonight.nvim",
    opts = {
      transparent = true,
      styles = {
        sidebars = "transparent",
        floats = "transparent",
      },
      on_highlights = function(hl, _)
        hl.LineNr = { fg = "#565f89" }
        hl.LineNrAbove = { fg = "#565f89" }
        hl.LineNrBelow = { fg = "#565f89" }
      end,
    },
  },
}
