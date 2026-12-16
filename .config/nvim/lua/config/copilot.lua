local keys = require("config.keys")

local group = vim.api.nvim_create_augroup("config_copilot_blink", { clear = true })
vim.api.nvim_create_autocmd("User", {
	pattern = "BlinkCmpMenuOpen",
	group = group,
	callback = function()
		require("copilot.suggestion").dismiss()
		vim.b.copilot_suggestion_hidden = true
	end,
})

vim.api.nvim_create_autocmd("User", {
	pattern = "BlinkCmpMenuClose",
	group = group,
	callback = function()
		vim.b.copilot_suggestion_hidden = false
	end,
})

local setup_started = false
local pending_actions = {}

local function run_pending_actions()
	local actions = pending_actions
	pending_actions = {}

	vim.schedule(function()
		for _, action in ipairs(actions) do
			action()
		end
	end)
end

local function with_copilot(action)
	if require("copilot.client").initialized then
		action()
		return
	end

	table.insert(pending_actions, action)
	if setup_started then
		return
	end

	setup_started = true
	require("copilot.client.config").add_callback(run_pending_actions)
	require("copilot").setup({
		panel = { enabled = false },
		suggestion = {
			auto_trigger = false,
			trigger_on_accept = false,
			keymap = {
				next = false,
				prev = false,
				accept = keys.completion.copilot_accept,
			},
		},
	})
end

keys.map("i", keys.completion.copilot_next, function()
	require("blink.cmp").hide()
	with_copilot(function()
		require("copilot.suggestion").next()
	end)
end, { desc = "Next Copilot suggestion" })

keys.map("i", keys.completion.copilot_prev, function()
	require("blink.cmp").hide()
	with_copilot(function()
		require("copilot.suggestion").prev()
	end)
end, { desc = "Previous Copilot suggestion" })
