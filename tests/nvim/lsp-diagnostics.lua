-- Run from the repository root:
-- nvim --headless -n -u NONE -i NONE -l tests/nvim/lsp-diagnostics.lua
local notifications = {}
vim.notify = function(message)
  if message:find("reversed diagnostic range", 1, true) then
    notifications[#notifications + 1] = message
  end
end

local guard = "modules/home/program-settings/nixvim/lua/lsp-diagnostics.lua"
if vim.fn.filereadable(guard) == 1 then
  dofile(guard)
end

local bufnr = vim.api.nvim_create_buf(false, true)
vim.api.nvim_buf_set_name(bufnr, "/tmp/nvim-diagnostic-range-test.vue")
local lines = {}
for i = 1, 69 do
  lines[i] = "  color: red;"
end
vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
local uri = vim.uri_from_bufnr(bufnr)
local client_id = 867
local namespace = vim.lsp.diagnostic.get_namespace(client_id)
local publish = vim.lsp.handlers["textDocument/publishDiagnostics"]

local function check(start, finish, expected_finish)
  local ok, err = pcall(publish, nil, {
    uri = uri,
    diagnostics = {
      {
        range = { start = start, ["end"] = finish },
        message = "SCSS diagnostic",
        source = "test-scss",
        severity = 1,
        code = "test-code",
      },
    },
  }, { client_id = client_id })
  assert(ok, tostring(err))
  local diagnostics = vim.diagnostic.get(bufnr, { namespace = namespace })
  assert(#diagnostics == 1, "diagnostic must be preserved")
  local d = diagnostics[1]
  assert(d.lnum == start.line and d.col == start.character, "start changed")
  assert(d.end_lnum == expected_finish.line and d.end_col == expected_finish.character, "wrong end")
  assert(d.message == "SCSS diagnostic" and d.source == "test-scss", "diagnostic content changed")
  assert(d.severity == 1 and d.code == "test-code", "diagnostic metadata changed")
end

-- The exact reported failure, through Neovim's actual LSP diagnostic handler.
check({ line = 65, character = 0 }, { line = 0, character = 0 }, { line = 65, character = 0 })
check({ line = 65, character = 8 }, { line = 65, character = 2 }, { line = 65, character = 8 })
-- Valid multiline, same-line and zero-length ranges must remain intact.
check({ line = 1, character = 2 }, { line = 3, character = 0 }, { line = 3, character = 0 })
check({ line = 1, character = 2 }, { line = 1, character = 8 }, { line = 1, character = 8 })
check({ line = 1, character = 2 }, { line = 1, character = 2 }, { line = 1, character = 2 })
publish(nil, { uri = uri, diagnostics = {} }, { client_id = client_id })
assert(#vim.diagnostic.get(bufnr, { namespace = namespace }) == 0, "empty publication must clear diagnostics")
vim.wait(20)
assert(#notifications == 1, "warn only once per client: " .. vim.inspect(notifications))
assert(notifications[1]:find("867", 1, true), "warning must identify the client")
print("PASS: reversed ranges repaired; valid diagnostics preserved; warning deduplicated")
