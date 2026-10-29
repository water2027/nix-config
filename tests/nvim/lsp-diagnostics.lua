-- Run from the repository root:
-- nvim --headless -n -u NONE -i NONE -l tests/nvim/lsp-diagnostics.lua
local notifications = {}
-- Capture the callback before loading the guard, as an in-flight request may do.
local pull = vim.lsp.handlers["textDocument/diagnostic"]
vim.notify = function(message)
  if message:find("reversed diagnostic range", 1, true) then
    notifications[#notifications + 1] = message
  end
end

local guard = "modules/home/program-settings/nixvim/lua/lsp-diagnostics.lua"
if vim.fn.filereadable(guard) == 1 then
  dofile(guard)
  local guarded_set = vim.diagnostic.set
  dofile(guard)
  assert(vim.diagnostic.set == guarded_set, "reloading must not stack wrappers")
end

local bufnr = vim.api.nvim_create_buf(false, true)
vim.api.nvim_buf_set_name(bufnr, "/tmp/nvim-diagnostic-range-test.vue")
local lines = {}
for i = 1, 100 do
  lines[i] = "  color: red;"
end
vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
local uri = vim.uri_from_bufnr(bufnr)
local client_id = 867
local namespace = vim.lsp.diagnostic.get_namespace(client_id)
local publish = vim.lsp.handlers["textDocument/publishDiagnostics"]
vim.lsp.diagnostic._enable(bufnr)

local function check(start, finish, expected_finish, is_pull)
  local result = {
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
  }
  local ctx = { client_id = client_id, bufnr = bufnr, params = { textDocument = { uri = uri } } }
  local ns = namespace
  local handler = publish
  if is_pull then
    result = { kind = "full", items = result.diagnostics }
    handler = pull
    ns = vim.lsp.diagnostic.get_namespace(client_id, true)
  end
  local ok, err = pcall(handler, nil, result, ctx)
  assert(ok, tostring(err))
  local diagnostics = vim.diagnostic.get(bufnr, { namespace = ns })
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
-- Pull diagnostics use a different callback and bypass the global push handler.
check({ line = 53, character = 0 }, { line = 0, character = 0 }, { line = 53, character = 0 }, true)
-- Valid multiline, same-line and zero-length ranges must remain intact.
check({ line = 1, character = 2 }, { line = 3, character = 0 }, { line = 3, character = 0 })
check({ line = 1, character = 2 }, { line = 1, character = 8 }, { line = 1, character = 8 })
check({ line = 1, character = 2 }, { line = 1, character = 2 }, { line = 1, character = 2 })
check({ line = 1, character = 2 }, { line = 3, character = 0 }, { line = 3, character = 0 }, true)
publish(nil, { uri = uri, diagnostics = {} }, { client_id = client_id })
assert(#vim.diagnostic.get(bufnr, { namespace = namespace }) == 0, "empty publication must clear diagnostics")
vim.wait(20)
assert(#notifications == 2, "warn only once per namespace: " .. vim.inspect(notifications))
assert(notifications[1]:find("867", 1, true), "warning must identify the client")
print("PASS: push and captured pull callbacks repaired; valid diagnostics preserved; reload safe; warnings deduplicated")
