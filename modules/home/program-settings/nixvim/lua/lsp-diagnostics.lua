do
  local method = "textDocument/publishDiagnostics"
  local publish = vim.lsp.handlers[method]
  local warned_clients = {}

  vim.lsp.handlers[method] = function(err, result, ctx, config)
    if not err and result then
      for _, diagnostic in ipairs(result.diagnostics or {}) do
        local range = diagnostic.range
        local start, finish = range.start, range["end"]
        if finish.line < start.line or (finish.line == start.line and finish.character < start.character) then
          -- Some servers publish reversed ranges while a document is being edited.
          -- Keep the diagnostic at its start rather than passing an invalid range
          -- to Neovim 0.12's diagnostic extmark handling.
          range["end"] = { line = start.line, character = start.character }

          if not warned_clients[ctx.client_id] then
            warned_clients[ctx.client_id] = true
            local client = vim.lsp.get_client_by_id(ctx.client_id)
            local name = client and client.name or tostring(ctx.client_id)
            local message = string.format(
              "LSP %s returned a reversed diagnostic range (%d:%d -> %d:%d); using its start position.",
              name, start.line + 1, start.character + 1, finish.line + 1, finish.character + 1
            )
            vim.schedule(function()
              vim.notify(message, vim.log.levels.WARN)
            end)
          end
        end
      end
    end

    return publish(err, result, ctx, config)
  end
end
