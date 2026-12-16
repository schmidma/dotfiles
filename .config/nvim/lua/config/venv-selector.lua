local keys = require("config.keys")

local function active_venv()
	local path = require("venv-selector").venv()
	if not path or path == "" then
		return ""
	end

	return "󰌠 " .. vim.fn.fnamemodify(path, ":t")
end

local function is_python_lsp(client)
	local filetypes = client and client.config and client.config.filetypes
	return type(filetypes) == "table" and vim.tbl_contains(filetypes, "python")
end

require("venv-selector").setup({
	options = {
		enable_cached_venvs = true,
		cached_venv_automatic_activation = true,
		-- picker = "auto",
		statusline_func = {
			lualine = active_venv,
		},
	},
})

vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("config_venv_selector_lsp_refresh", { clear = true }),
	callback = function(ev)
		local client = vim.lsp.get_client_by_id(ev.data.client_id)
		if not is_python_lsp(client) or client.config._venv_selector then
			return
		end

		if not require("venv-selector").python() then
			return
		end

		vim.defer_fn(function()
			if vim.api.nvim_buf_is_valid(ev.buf) then
				vim.api.nvim_buf_call(ev.buf, require("venv-selector").restart_lsp_servers)
			end
		end, 100)
	end,
})

keys.map("n", keys.venv.select, vim.cmd.VenvSelect, { desc = "Select virtualenv" })
