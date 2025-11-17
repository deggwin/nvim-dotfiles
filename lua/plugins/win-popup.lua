vim.keymap.set("t", "<esc><esc>", "<c-\\><c-n>")

local state = {
	floating = {
		buf = -1,
		win = -1,
	},
}

local function create_float_window(opts)
	opts = opts or {}

	-- Get current screen dimensions
	local screen_width = vim.o.columns
	local screen_height = vim.o.lines

	-- Calculate dimensions (default to 80% of screen)
	local width = opts.width or math.floor(screen_width * 0.6)
	local height = opts.height or math.floor(screen_height * 0.6)

	-- Calculate position to center the window
	local col = math.floor((screen_width - width) / 2)
	local row = math.floor((screen_height - height) / 2)

	-- Create a new buffer
	local buf = nil
	if vim.api.nvim_buf_is_valid(opts.buf) then
		buf = opts.buf
	else
		buf = vim.api.nvim_create_buf(false, true)
	end

	-- Define window options
	local win_opts = {
		relative = "editor",
		width = width,
		height = height,
		col = col,
		row = row,
		style = "minimal",
		border = "rounded", -- Options: "single", "double", "rounded", "solid", "shadow"
	}

	-- Create the floating window
	local win = vim.api.nvim_open_win(buf, true, win_opts)

	return { buf = buf, win = win }
end

local toggle_terminal = function()
	if not vim.api.nvim_win_is_valid(state.floating.win) then
		state.floating = create_float_window({ buf = state.floating.buf })
		if vim.bo[state.floating.buf].buftype ~= "terminal" then
			vim.cmd.terminal()
		end
	else
		vim.api.nvim_win_hide(state.floating.win)
	end
end

-- Create with default 80% size
vim.api.nvim_create_user_command("Floaterminal", toggle_terminal, {})
vim.keymap.set({ "n", "t" }, "<space>tt", toggle_terminal)
