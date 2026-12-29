-- Clear search highlights
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

-- Ctrl-L does nothing (overrides the Neovim default)
vim.keymap.set("n", "<C-l>", "<Nop>")

-- Exit multicursor (replaces the Ctrl-L default)
vim.keymap.set("n", "<leader>m", function()
	vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "Exit [M]ulticursor" })

-- Splits
vim.keymap.set("n", "<leader>sv", ":vsplit<CR>", { desc = "[S]plit [V]ertical" })
vim.keymap.set("n", "<leader>sh", ":split<CR>", { desc = "[S]plit [H]orizontal" })
vim.keymap.set("n", "<leader>se", "<C-w>=", { desc = "[S]plits [E]qual size" })
vim.keymap.set("n", "<leader>sc", "<C-w>c", { desc = "[S]plit [C]lose" })

-- Resize splits
vim.keymap.set("n", "<A-Right>", "<cmd>vertical resize +2<CR>", { desc = "Split wider" })
vim.keymap.set("n", "<A-Left>", "<cmd>vertical resize -2<CR>", { desc = "Split narrower" })
vim.keymap.set("n", "<A-Up>", "<cmd>resize +2<CR>", { desc = "Split taller" })
vim.keymap.set("n", "<A-Down>", "<cmd>resize -2<CR>", { desc = "Split shorter" })

-- Window navigation
vim.keymap.set("n", "<A-j>", "<C-w><C-h>", { desc = "Window left" })
vim.keymap.set("n", "<A-k>", "<C-w><C-l>", { desc = "Window right" })
vim.keymap.set("n", "<A-h>", "<C-w><C-j>", { desc = "Window down" })
vim.keymap.set("n", "<A-l>", "<C-w><C-k>", { desc = "Window up" })

-- Terminal
vim.keymap.set("t", "<A-k>", "<cmd>wincmd k<cr>", { desc = "Window up from terminal" })

-- Buffer
vim.keymap.set("n", "<leader>wq", ":bd<CR>:e .<CR>", { desc = "Quit to directory" })
-- Next/previous buffer: built-in ]b / [b
vim.keymap.set("n", "<leader>bd", function()
	local buf = vim.api.nvim_get_current_buf()
	if vim.bo[buf].modified then
		vim.notify("Buffer has unsaved changes", vim.log.levels.WARN)
		return
	end
	-- Show another buffer in every window that has this one open, so no
	-- split closes when it is deleted
	for _, win in ipairs(vim.fn.win_findbuf(buf)) do
		vim.api.nvim_win_call(win, function()
			vim.cmd.bprevious()
			if vim.api.nvim_get_current_buf() == buf then
				vim.cmd.enew()
			end
		end)
	end
	vim.cmd.bdelete(buf)
end, { desc = "[B]uffer [D]elete, keep split" })

-- Terminal
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

-- Toggle: format on save
vim.keymap.set("n", "<leader>tf", function()
	vim.g.format_on_save = not vim.g.format_on_save
	vim.notify("Format on save: " .. (vim.g.format_on_save and "enabled" or "disabled"))
end, { desc = "[T]oggle [F]ormat on save" })

-- Toggle: colorizer
vim.g.colorizer_enabled = true
vim.keymap.set("n", "<leader>tc", function()
	vim.g.colorizer_enabled = not vim.g.colorizer_enabled
	vim.cmd(vim.g.colorizer_enabled and "HighlightColors On" or "HighlightColors Off")
	vim.notify("Colorizer: " .. (vim.g.colorizer_enabled and "enabled" or "disabled"))
end, { desc = "[T]oggle [C]olorizer" })

-- Toggle: diagnostics
vim.g.diagnostics_enabled = true
vim.keymap.set("n", "<leader>td", function()
	vim.g.diagnostics_enabled = not vim.g.diagnostics_enabled
	vim.diagnostic.enable(vim.g.diagnostics_enabled)
	vim.notify("Diagnostics: " .. (vim.g.diagnostics_enabled and "enabled" or "disabled"))
end, { desc = "[T]oggle [D]iagnostics" })

-- Toggle: window options
local function toggle_option(lhs, option, label, desc)
	vim.keymap.set("n", lhs, function()
		vim.wo[option] = not vim.wo[option]
		vim.notify(label .. ": " .. (vim.wo[option] and "enabled" or "disabled"))
	end, { desc = desc })
end
toggle_option("<leader>tw", "wrap", "Wrap", "[T]oggle line [W]rap")
toggle_option("<leader>ts", "spell", "Spell", "[T]oggle [S]pell check")
toggle_option("<leader>tn", "relativenumber", "Relative numbers", "[T]oggle relative [N]umbers")

-- Toggle: terminal split at the bottom. The terminal keeps running while
-- hidden, so toggling it back shows the same shell.
local term_buf
vim.keymap.set("n", "<leader>tt", function()
	if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
		local wins = vim.fn.win_findbuf(term_buf)
		if #wins > 0 then
			for _, win in ipairs(wins) do
				pcall(vim.api.nvim_win_close, win, false)
			end
			return
		end
		vim.cmd("botright 12split")
		vim.api.nvim_win_set_buf(0, term_buf)
	else
		vim.cmd("botright 12split | terminal")
		term_buf = vim.api.nvim_get_current_buf()
	end
	vim.cmd.startinsert()
end, { desc = "[T]oggle [T]erminal" })

-- Execute current file
vim.keymap.set("n", "<leader>rr", ":!./%<CR>", { desc = "[R]un [R]file" })
vim.keymap.set("n", "<leader>rx", "<cmd>!chmod +x %<CR>", { desc = "[R]un: make e[X]ecutable" })

-- Indent in visual mode without losing the selection
vim.keymap.set("x", "<", "<gv", { desc = "Indent left" })
vim.keymap.set("x", ">", ">gv", { desc = "Indent right" })

-- Paste over a selection without overwriting the clipboard
vim.keymap.set("x", "<leader>P", [["_dP]], { desc = "[P]aste, keep clipboard" })

-- Search and replace the word under the cursor
vim.keymap.set("n", "<leader>cr", [[:%s/\<<C-r><C-w>\>//gI<Left><Left><Left>]], { desc = "[C]ode [R]eplace word" })

------------------------------------------------------------------------
-- DIRECTORY (dir.lua, netrw-style keys)
------------------------------------------------------------------------

local function entry(buf)
	local dir = vim.api.nvim_buf_get_name(buf)
	local name = vim.api.nvim_get_current_line():gsub("/$", "")
	return vim.fs.joinpath(dir, name), dir, name
end

local function reload()
	vim.api.nvim_feedkeys(vim.keycode("<Plug>(nvim-dir-reload)"), "m", false)
end

vim.keymap.set("n", "<leader>e", function()
	vim.cmd.edit(vim.fn.fnameescape(vim.fn.expand("%:p:h")))
end, { desc = "Explorer" })

vim.api.nvim_create_autocmd("FileType", {
	pattern = "directory",
	callback = function(args)
		local buf = args.buf
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
		end

		map("-", "<Plug>(nvim-dir-up)", "Parent dir")
		map("o", "<Plug>(nvim-dir-split)", "Open in split")
		map("v", "<Plug>(nvim-dir-vsplit)", "Open in vsplit")
		map("r", reload, "Refresh")

		map("%", function()
			local _, dir = entry(buf)
			vim.ui.input({ prompt = "New file: " }, function(name)
				if name and name ~= "" then
					vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(dir, name)))
				end
			end)
		end, "New file")

		map("d", function()
			local _, dir = entry(buf)
			vim.ui.input({ prompt = "New directory: " }, function(name)
				if name and name ~= "" then
					vim.fn.mkdir(vim.fs.joinpath(dir, name), "p")
					reload()
				end
			end)
		end, "New directory")

		map("R", function()
			local path, dir, name = entry(buf)
			vim.ui.input({ prompt = "Rename to: ", default = name }, function(new)
				if new and new ~= "" and new ~= name then
					local ok, err = vim.uv.fs_rename(path, vim.fs.joinpath(dir, new))
					if not ok then
						vim.notify(err, vim.log.levels.ERROR)
					end
					reload()
				end
			end)
		end, "Rename")

		map("D", function()
			local path, _, name = entry(buf)
			if vim.fn.confirm("Delete " .. name .. "?", "&Yes\n&No", 2) == 1 then
				vim.fs.rm(path, { recursive = true, force = true })
				reload()
			end
		end, "Delete")
	end,
})
