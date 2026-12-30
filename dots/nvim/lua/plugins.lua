local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	local out = vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"--branch=stable",
		"https://github.com/folke/lazy.nvim.git",
		lazypath,
	})
	if vim.v.shell_error ~= 0 then
		error("Error cloning lazy.nvim:\n" .. out)
	end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({

	-- Detect tabstop/shiftwidth automatically
	"tpope/vim-sleuth",

	-- Lua LSP aware of Neovim runtime
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},

	-- Treesitter (main branch: parsers are installed here, highlighting is
	-- started per buffer with vim.treesitter.start)
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local ts = require("nvim-treesitter")
			ts.install({
				"bash",
				"c",
				"diff",
				"html",
				"htmldjango",
				"lua",
				"luadoc",
				"markdown",
				"markdown_inline",
				"python",
				"query",
				"vim",
				"vimdoc",
			})

			local available = ts.get_available()
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("treesitter-start", { clear = true }),
				callback = function(args)
					local lang = vim.treesitter.language.get_lang(args.match)
					if not lang or pcall(vim.treesitter.start, args.buf, lang) then
						return
					end
					-- Parser missing: install it if one exists (old auto_install)
					if vim.tbl_contains(available, lang) then
						ts.install(lang):await(function()
							if vim.api.nvim_buf_is_valid(args.buf) then
								pcall(vim.treesitter.start, args.buf, lang)
							end
						end)
					end
				end,
			})
		end,
	},

	-- Which-key
	{
		"folke/which-key.nvim",
		event = "VimEnter",
		opts = function()
			local spec = {
				{ "<leader>b", group = "[B]uffer" },
				{ "<leader>c", group = "[C]ode", mode = { "n", "x" } },
				{ "<leader>d", group = "[D]ocument" },
				{ "<leader>f", group = "[F]ind" },
				{ "<leader>g", group = "[G]it" },
				{ "<leader>r", group = "[R]un" },
				{ "<leader>s", group = "[S]plit" },
				{ "<leader>t", group = "[T]oggle" },
				{ "<leader>w", group = "[W]orkspace" },
				-- Harpoon keys stay out of the popup
				{ "<leader>a", hidden = true },
				{ "<leader>q", hidden = true },
				{ "<leader>n", hidden = true },
				{ "<leader>p", hidden = true },
			}
			for i = 1, 9 do
				table.insert(spec, { "<leader>" .. i, hidden = true })
			end
			return { spec = spec }
		end,
	},

	-- Telescope
	{
		"nvim-telescope/telescope.nvim",
		event = "VimEnter",
		branch = "master",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
				cond = function()
					return vim.fn.executable("make") == 1
				end,
			},
			"nvim-telescope/telescope-ui-select.nvim",
			{ "nvim-tree/nvim-web-devicons", enabled = vim.g.have_nerd_font },
		},
		config = function()
			local telescope = require("telescope")
			local themes = require("telescope.themes")
			telescope.setup({
				extensions = { ["ui-select"] = { themes.get_dropdown() } },
			})
			pcall(telescope.load_extension, "fzf")
			pcall(telescope.load_extension, "ui-select")

			local builtin = require("telescope.builtin")
			local map = function(lhs, rhs, desc)
				vim.keymap.set("n", lhs, rhs, { desc = desc })
			end

			map("<leader>fh", builtin.help_tags, "[F]ind [H]elp")
			map("<leader>fk", builtin.keymaps, "[F]ind [K]eymaps")
			map("<leader>ff", builtin.find_files, "[F]ind [F]iles")
			map("<leader>fs", builtin.builtin, "[F]ind [S]elect Telescope")
			map("<leader>fw", builtin.grep_string, "[F]ind current [W]ord")
			map("<leader>fg", builtin.live_grep, "[F]ind by [G]rep")
			map("<leader>fd", builtin.diagnostics, "[F]ind [D]iagnostics")
			map("<leader>fr", builtin.resume, "[F]ind [R]esume")
			map("<leader>fb", builtin.buffers, "[F]ind [B]uffers")
			map("<leader>fo", builtin.oldfiles, "[F]ind [O]ld files")
			map("<leader>fn", function()
				builtin.find_files({ cwd = vim.fn.stdpath("config") })
			end, "[F]ind [N]eovim config")
			map("<leader>/", function()
				builtin.current_buffer_fuzzy_find(themes.get_dropdown({ winblend = 10, previewer = false }))
			end, "[/] Fuzzy search buffer")
			map("<leader>f/", function()
				builtin.live_grep({ grep_open_files = true, prompt_title = "Live Grep in Open Files" })
			end, "[F]ind [/] in open files")
			map("<leader>f.", function()
				builtin.find_files({ hidden = true, file_ignore_patterns = { "^%.git/" } })
			end, "[F]ind files incl. hidden [.]")
			map("<leader>fq", builtin.quickfix, "[F]ind in [Q]uickfix list")
			map("<leader>f:", builtin.command_history, "[F]ind [:] command history")
			map("<leader>gf", builtin.git_files, "[G]it [F]iles")
			map("<leader>gc", builtin.git_commits, "[G]it [C]ommits")
		end,
	},

	-- Gitsigns
	{
		"lewis6991/gitsigns.nvim",
		opts = {
			signs = {
				add = { text = "+" },
				change = { text = "~" },
				delete = { text = "_" },
				topdelete = { text = "‾" },
				changedelete = { text = "~" },
				untracked = { text = "┆" },
			},
			on_attach = function(bufnr)
				local gs = require("gitsigns")
				local function map(mode, lhs, rhs, desc)
					vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
				end

				-- Navigation (falls back to built-in ]c/[c in diff mode)
				map("n", "]c", function()
					if vim.wo.diff then
						vim.cmd.normal({ "]c", bang = true })
					else
						gs.nav_hunk("next")
					end
				end, "Next git [c]hange")
				map("n", "[c", function()
					if vim.wo.diff then
						vim.cmd.normal({ "[c", bang = true })
					else
						gs.nav_hunk("prev")
					end
				end, "Prev git [c]hange")

				-- Hunks
				map("n", "<leader>gs", gs.stage_hunk, "[G]it [S]tage hunk")
				map("n", "<leader>gr", gs.reset_hunk, "[G]it [R]eset hunk")
				map("n", "<leader>gS", gs.stage_buffer, "[G]it [S]tage buffer")
				map("n", "<leader>gR", gs.reset_buffer, "[G]it [R]eset buffer")
				map("n", "<leader>gp", gs.preview_hunk, "[G]it [P]review hunk")
				map("n", "<leader>gd", gs.diffthis, "[G]it [D]iff index")
				map("n", "<leader>gD", function()
					gs.diffthis("@")
				end, "[G]it [D]iff last commit")
				map("n", "<leader>gb", gs.blame_line, "[G]it [B]lame line")
				map("v", "<leader>gs", function()
					gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "[G]it [S]tage hunk")
				map("v", "<leader>gr", function()
					gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
				end, "[G]it [R]eset hunk")

				map("n", "<leader>tb", gs.toggle_current_line_blame, "[T]oggle git [B]lame")
			end,
		},
	},

	-- Colour highlighter (toggled with <leader>tc, see keymaps.lua)
	{ "brenoprata10/nvim-highlight-colors", opts = {} },

	-- LSP
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"mason-org/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
			{ "j-hui/fidget.nvim", opts = {} },
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			vim.diagnostic.config({
				virtual_text = { prefix = "●" },
				severity_sort = true,
			})

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
				callback = function(event)
					local buf = event.buf
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					local builtin = require("telescope.builtin")
					local map = function(keys, func, desc, mode)
						vim.keymap.set(mode or "n", keys, func, { buffer = buf, desc = "LSP: " .. desc })
					end

					-- Built-in defaults kept as-is: grn (rename), gra (code action).
					-- These override the built-in gr* maps to use Telescope.
					map("gd", builtin.lsp_definitions, "[G]oto [D]efinition")
					map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
					map("grr", builtin.lsp_references, "[G]oto [R]eferences")
					map("gri", builtin.lsp_implementations, "[G]oto [I]mplementation")
					map("grt", builtin.lsp_type_definitions, "[G]oto [T]ype definition")
					map("<leader>ds", builtin.lsp_document_symbols, "[D]ocument [S]ymbols")
					map("<leader>ws", builtin.lsp_dynamic_workspace_symbols, "[W]orkspace [S]ymbols")

					-- Diagnostics
					map("<leader>cq", vim.diagnostic.setloclist, "[C]ode [Q]uickfix list")
					map("<leader>cd", vim.diagnostic.open_float, "[C]ode [D]iagnostics float")
					map("<leader>cy", function()
						local diags = vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 })
						if #diags > 0 then
							vim.fn.setreg("+", diags[1].message)
							vim.notify("Yanked diagnostic")
						else
							vim.notify("No diagnostic on line", vim.log.levels.WARN)
						end
					end, "[C]ode [Y]ank")

					if client and client:supports_method("textDocument/inlayHint") then
						map("<leader>ti", function()
							vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }))
						end, "[T]oggle [I]nlay hints")
					end

					-- Highlight other uses of the word under the cursor
					if client and client:supports_method("textDocument/documentHighlight") then
						local group = vim.api.nvim_create_augroup("lsp-highlight", { clear = false })
						vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
							buffer = buf,
							group = group,
							callback = vim.lsp.buf.document_highlight,
						})
						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = buf,
							group = group,
							callback = vim.lsp.buf.clear_references,
						})
						vim.api.nvim_create_autocmd("LspDetach", {
							group = vim.api.nvim_create_augroup("lsp-detach", { clear = true }),
							callback = function(event2)
								vim.lsp.buf.clear_references()
								vim.api.nvim_clear_autocmds({ group = "lsp-highlight", buffer = event2.buf })
							end,
						})
					end
				end,
			})

			local servers = {
				lua_ls = {
					settings = {
						Lua = {
							completion = { callSnippet = "Replace" },
							telemetry = { enable = false },
						},
					},
				},
				pyright = {
					settings = {
						python = {
							analysis = {
								typeCheckingMode = "basic",
								autoSearchPaths = true,
								useLibraryCodeForTypes = true,
								diagnosticMode = "workspace",
							},
						},
					},
				},
				ruff = {
					-- pyright handles hover, conform handles formatting
					on_attach = function(client)
						client.server_capabilities.hoverProvider = false
						client.server_capabilities.documentFormattingProvider = false
					end,
				},
				bashls = {
					settings = {
						bashIde = { globPattern = "**/*@(.sh|.inc|.bash|.command)" },
					},
				},
			}

			vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
			for name, config in pairs(servers) do
				vim.lsp.config(name, config)
			end

			require("mason-tool-installer").setup({
				ensure_installed = vim.list_extend(vim.tbl_keys(servers), { "stylua" }),
			})
			-- Enables every server installed through Mason
			require("mason-lspconfig").setup()
		end,
	},

	-- Formatter
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		cmd = "ConformInfo",
		keys = {
			{
				"<leader>F",
				function()
					require("conform").format({ async = true, lsp_format = "fallback" })
				end,
				mode = "",
				desc = "[F]ormat buffer",
			},
		},
		opts = {
			notify_on_error = false,
			format_on_save = function(bufnr)
				if not vim.g.format_on_save then
					return nil
				end
				return {
					timeout_ms = 10000,
					lsp_format = ({ c = "never", cpp = "never" })[vim.bo[bufnr].filetype] or "fallback",
				}
			end,
			formatters_by_ft = {
				lua = { "stylua" },
				python = { "ruff_fix", "ruff_format" },
				sh = { "shfmt" },
				bash = { "shfmt" },
				javascript = { "prettier" },
				html = { "prettier" },
				htmldjango = { "djlint" },
				css = { "prettier" },
				rasi = { "prettier" },
			},
		},
	},

	-- Linter (Python is covered by the ruff LSP)
	{
		"mfussenegger/nvim-lint",
		event = { "BufWritePost", "BufReadPost", "InsertLeave" },
		config = function()
			require("lint").linters_by_ft = {
				bash = { "shellcheck" },
				sh = { "shellcheck" },
			}
			vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
				callback = function()
					require("lint").try_lint()
				end,
			})
		end,
	},

	-- Snippets
	{
		"L3MON4D3/LuaSnip",
		dependencies = { "rafamadriz/friendly-snippets" },
		config = function()
			require("luasnip.loaders.from_vscode").lazy_load()
		end,
	},

	-- Completion
	{
		"hrsh7th/nvim-cmp",
		event = "InsertEnter",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip",
			"hrsh7th/cmp-nvim-lsp",
			"hrsh7th/cmp-path",
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")

			cmp.setup({
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},
				completion = { completeopt = "menu,menuone,noinsert" },
				-- preset.insert already maps <C-n>/<C-p>
				mapping = cmp.mapping.preset.insert({
					["<C-b>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<S-CR>"] = cmp.mapping.confirm({ select = true }),
					["<Tab>"] = cmp.mapping.select_next_item(),
					["<S-Tab>"] = cmp.mapping.select_prev_item(),
					["<C-Space>"] = cmp.mapping.complete(),
					["<C-j>"] = cmp.mapping(function()
						if luasnip.expand_or_locally_jumpable() then
							luasnip.expand_or_jump()
						end
					end, { "i", "s" }),
					["<C-h>"] = cmp.mapping(function()
						if luasnip.locally_jumpable(-1) then
							luasnip.jump(-1)
						end
					end, { "i", "s" }),
				}),
				sources = {
					{ name = "lazydev", group_index = 0 },
					{ name = "nvim_lsp" },
					{ name = "luasnip" },
					{ name = "path" },
				},
			})
		end,
	},

	-- Autopairs (hooks into cmp so confirming a function adds parens)
	{
		"windwp/nvim-autopairs",
		event = "InsertEnter",
		dependencies = { "hrsh7th/nvim-cmp" },
		config = function()
			require("nvim-autopairs").setup({})
			require("cmp").event:on("confirm_done", require("nvim-autopairs.completion.cmp").on_confirm_done())
		end,
	},

	-- Todo comments
	{
		"folke/todo-comments.nvim",
		event = "VimEnter",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = { signs = false },
	},

	-- Harpoon v2
	{
		"ThePrimeagen/harpoon",
		branch = "harpoon2",
		dependencies = { "nvim-lua/plenary.nvim" },
		config = function()
			local harpoon = require("harpoon")
			harpoon:setup()

			vim.keymap.set("n", "<leader>a", function()
				harpoon:list():add()
			end, { desc = "Harpoon add" })
			vim.keymap.set("n", "<leader>q", function()
				harpoon.ui:toggle_quick_menu(harpoon:list())
			end, { desc = "Harpoon menu" })
			vim.keymap.set("n", "<leader>n", function()
				harpoon:list():next()
			end, { desc = "Harpoon next" })
			vim.keymap.set("n", "<leader>p", function()
				harpoon:list():prev()
			end, { desc = "Harpoon prev" })
			for i = 1, 9 do
				vim.keymap.set("n", "<leader>" .. i, function()
					harpoon:list():select(i)
				end, { desc = "Harpoon file " .. i })
			end
		end,
	},

	-- Mini
	{
		"echasnovski/mini.nvim",
		config = function()
			require("mini.ai").setup({ n_lines = 500 })
			require("mini.surround").setup({
				custom_surroundings = {
					["("] = { output = { left = "(", right = ")" } },
					[")"] = { output = { left = "( ", right = " )" } },
					["{"] = { output = { left = "{", right = "}" } },
					["}"] = { output = { left = "{ ", right = " }" } },
					["["] = { output = { left = "[", right = "]" } },
					["]"] = { output = { left = "[ ", right = " ]" } },
				},
			})

			local statusline = require("mini.statusline")
			statusline.setup({ use_icons = vim.g.have_nerd_font })
			---@diagnostic disable-next-line: duplicate-set-field
			statusline.section_location = function()
				return "%2l:%-2v"
			end
		end,
	},

	-- Markdown rendering
	{
		"MeanderingProgrammer/render-markdown.nvim",
		ft = "markdown",
		dependencies = { "nvim-treesitter/nvim-treesitter", "echasnovski/mini.nvim" },
		opts = {
			heading = {
				icons = { "" },
				signs = { " " },
				position = "inline",
				width = "block",
				left_pad = 1,
				right_pad = 0,
			},
			code = {
				render_modes = false,
				sign = true,
				conceal_delimiters = true,
				language = true,
				position = "left",
				language_icon = true,
				language_name = true,
				language_info = true,
				language_pad = 1,
				disable_background = { "diff" },
				background_inset = 1,
				width = "block",
				left_margin = 2,
				left_pad = 1,
				right_pad = 1,
				min_width = 0,
			},
			bullet = { left_pad = 2 },
			latex = { enabled = false },
		},
		keys = {
			{
				"<leader>tm",
				function()
					require("render-markdown").toggle()
				end,
				desc = "Toggle render-markdown",
			},
		},
	},

	{
		"sphamba/smear-cursor.nvim",
		opts = {
			smear_between_buffers = true,
			smear_between_neighbor_lines = true,
			scroll_buffer_space = true,
			legacy_computing_symbols_support = true,
			smear_insert_mode = true,
			stiffness = 0.8,
			trailing_stiffness = 0.6,
			stiffness_insert_mode = 0.7,
			trailing_stiffness_insert_mode = 0.7,
			damping = 0.95,
			damping_insert_mode = 0.95,
			distance_stop_animating = 0.5,
		},
	},
})
