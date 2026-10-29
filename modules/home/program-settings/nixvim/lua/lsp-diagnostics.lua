do
  -- Pull diagnostics and already captured callbacks bypass publishDiagnostics.
  -- Guard the shared storage boundary and allow safe reloading with :luafile.
  local key = "water.diagnostic-range-guard"
  if not package.loaded[key] then
    local set = vim.diagnostic.set
    local warned_namespaces = {}
    package.loaded[key] = true

    vim.diagnostic.set = function(namespace, bufnr, diagnostics, opts)
      for _, diagnostic in ipairs(diagnostics) do
        local row, col = diagnostic.lnum, diagnostic.col or 0
        local end_row = diagnostic.end_lnum or row
        local end_col = diagnostic.end_col or col
        if end_row < row or (end_row == row and end_col < col) then
          -- Preserve the message at its start instead of passing an invalid
          -- range to Neovim 0.12's diagnostic extmark handling.
          diagnostic.end_lnum = row
          diagnostic.end_col = col

          if not warned_namespaces[namespace] then
            warned_namespaces[namespace] = true
            local name = vim.diagnostic.get_namespace(namespace).name
            local message = string.format(
              "%s returned a reversed diagnostic range (%d:%d -> %d:%d); using its start position.",
              name, row + 1, col + 1, end_row + 1, end_col + 1
            )
            vim.schedule(function()
              vim.notify(message, vim.log.levels.WARN)
            end)
          end
        end
      end

      return set(namespace, bufnr, diagnostics, opts)
    end
  end
end
