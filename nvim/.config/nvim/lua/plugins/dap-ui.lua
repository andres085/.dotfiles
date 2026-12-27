-- Mantiene la UI de nvim-dap-ui siempre con el tamaño de su config.
--
-- Problema: neo-tree y el panel lateral de dap-ui se abren los dos a la izquierda.
-- Al cerrar neo-tree, Neovim le regala sus columnas a la ventana vecina (el panel
-- de dap-ui), y cada <leader>e suma ~40 columnas más. Además dap-ui "recuerda"
-- el tamaño actual al hacer toggle, así que el agrandamiento persiste.
--
-- Solución: cada vez que neo-tree abre o cierra, y cada vez que se hace toggle
-- de la UI, se resetean los layouts de dap-ui a su tamaño inicial (`reset = true`).

-- Resetea los layouts abiertos de dap-ui a su tamaño original.
-- Solo actúa si dap-ui ya fue cargado: así abrir neo-tree fuera del debug no
-- fuerza la carga del plugin.
local function reset_dapui_sizes()
  local windows = package.loaded["dapui.windows"]
  if not windows or not windows.layouts then
    return
  end
  for _, layout in ipairs(windows.layouts) do
    if layout:is_open() then
      layout:resize({ reset = true })
    end
  end
end

return {
  {
    "rcarriga/nvim-dap-ui",
    -- stylua: ignore
    keys = {
      { "<leader>du", function() require("dapui").toggle({ reset = true }) end, desc = "Dap UI" },
    },
  },
  {
    "nvim-neo-tree/neo-tree.nvim",
    optional = true,
    opts = function(_, opts)
      opts.event_handlers = opts.event_handlers or {}
      for _, event in ipairs({ "neo_tree_window_after_open", "neo_tree_window_after_close" }) do
        table.insert(opts.event_handlers, {
          event = event,
          -- schedule: esperar a que Neovim termine de reacomodar las ventanas
          handler = function()
            vim.schedule(reset_dapui_sizes)
          end,
        })
      end
    end,
  },
}
