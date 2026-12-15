-- Feeds synthetic dafny/verification/status/gutter notifications; exits 1 on any FAIL.
local ns = vim.api.nvim_create_namespace("dafny_verification_gutter")
local function notify(result)
	vim.lsp.handlers["dafny/verification/status/gutter"](nil, result)
end
local results, failed = {}, false
local function check(name, ok)
	table.insert(results, (ok and "PASS " or "FAIL ") .. name)
	failed = failed or not ok
end
local function marks(buf)
	return #vim.api.nvim_buf_get_extmarks(buf, ns, 0, -1, {})
end
local function connector_fg()
	return vim.api.nvim_get_hl(0, { name = "DafnyGutterConnectorVerified00" }).fg
end

local path = vim.fn.tempname() .. ".dfy"
vim.fn.writefile({ "method M()", "{", "}", "" }, path)
vim.cmd.edit(path)
local buf = vim.api.nvim_get_current_buf()
local uri = vim.uri_from_fname(path)
local statuses = { 200, 200, 200, 0 }

notify({ uri = uri, version = 1, perLineStatus = statuses })
check("render: one sign per status line", marks(buf) == 3)

vim.cmd("DafnyGutterDisable")
vim.cmd("DafnyGutterEnable")
check("enable: restores signs without a new notification", marks(buf) == 3)

notify({ uri = uri, version = 2, perLineStatus = statuses })
vim.cmd("enew")
local before = connector_fg()
vim.wait(400)
check("animation: stops while the buffer is hidden", connector_fg() == before)

vim.cmd("buffer " .. buf)
before = connector_fg()
vim.wait(400)
check("animation: resumes when the buffer is shown again", connector_fg() ~= before)

local count = #vim.api.nvim_list_bufs()
notify({ uri = vim.uri_from_fname(vim.fn.tempname() .. ".dfy"), version = 1, perLineStatus = { 200 } })
check("unopened file: adds no buffer", #vim.api.nvim_list_bufs() == count)

io.stdout:write(table.concat(results, "\n") .. "\n")
vim.cmd(failed and "cquit 1" or "qall!")
