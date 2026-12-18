# Neovim Config
___

## Dependencies

- Nerd Font
- `git`, `make` and a C compiler for plugin builds
- `tree-sitter-cli` for building Treesitter parsers
- `ripgrep` for Telescope

## Layout

```plaintext
nvim/
├── init.lua                 loads the modules below in order
└── lua/
    ├── options.lua          editor options and globals
    ├── theme.lua            applies the groob colour scheme
    ├── keymaps.lua          core keymaps and directory buffer keymaps
    ├── autocmds.lua         editor autocommands
    ├── plugins.lua          lazy.nvim bootstrap, plugin specs and plugin keymaps
    └── themes/groob/
        ├── init.lua         highlight groups
        └── colors.lua       colour palette
```


## Autocommands

- Highlight yanked text with the `YankHighlight` group
- Stop comments continuing onto new lines (removes `c`, `r`, `o` from `formatoptions`)
- On save, strip trailing whitespace and trailing blank lines at the end of the file

## Keymaps

All keymaps are normal mode unless stated otherwise.

### General

| Key | Action |
|---|---|
| `<Esc>` | Clear search highlight |
| `<leader>m` | Exit multicursor |
| `<C-l>` | Does nothing |
| `<leader>sv` | Vertical split |
| `<leader>sh` | Horizontal split |
| `<leader>se` | Make all splits equal size |
| `<leader>sc` | Close the current split |
| `<A-j>` | Window left |
| `<A-k>` | Window right |
| `<A-h>` | Window down |
| `<A-l>` | Window up |
| `<A-Left>` / `<A-Right>` | Make the split wider / narrower |
| `<A-Up>` / `<A-Down>` | Make the split taller / shorter |
| `<leader>wq` | Close buffer and open the current directory |
| `]b` / `[b` | Next / previous buffer (Neovim default) |
| `<leader>bd` | Delete the buffer but keep the split open |
| `<leader>rr` | Run the current file (`./%`) |
| `<leader>rx` | Make the current file executable (`chmod +x`) |
| `<leader>e` | Open the directory of the current file |
| `<Esc><Esc>` | Exit terminal mode (terminal mode) |
| `<leader>F` | Format buffer (`conform.nvim`) |

### Editing

| Key | Action |
|---|---|
| `<` / `>` | Indent left / right and keep the selection (visual mode) |
| `<leader>P` | Paste over the selection without overwriting the clipboard (visual mode) |
| `<leader>cr` | Search and replace the word under the cursor in the whole file |

### Toggles

| Key | Action |
|---|---|
| `<leader>tf` | Format on save |
| `<leader>tc` | Colour highlighting |
| `<leader>td` | Diagnostics |
| `<leader>ti` | Inlay hints (only when the LSP supports them) |
| `<leader>tb` | Git blame on the current line |
| `<leader>tm` | Markdown rendering |
| `<leader>tw` | Line wrap |
| `<leader>ts` | Spell check |
| `<leader>tn` | Relative line numbers |
| `<leader>tt` | Terminal split at the bottom (keeps the same shell between toggles) |

### Directory Buffer

Active in `directory` buffers, with netrw-style keys.

| Key | Action |
|---|---|
| `-` | Parent directory |
| `o` | Open in split |
| `v` | Open in vertical split |
| `r` | Refresh |
| `%` | New file |
| `d` | New directory |
| `R` | Rename |
| `D` | Delete (asks to confirm) |

### Find (Telescope)

| Key | Action |
|---|---|
| `<leader>ff` | Files |
| `<leader>fg` | Live grep |
| `<leader>fw` | Grep word under cursor |
| `<leader>fb` | Open buffers |
| `<leader>fo` | Recently opened files |
| `<leader>fh` | Help tags |
| `<leader>fk` | Keymaps |
| `<leader>fd` | Diagnostics |
| `<leader>fr` | Resume last picker |
| `<leader>fs` | List all Telescope pickers |
| `<leader>fn` | Files in the Neovim config |
| `<leader>/` | Fuzzy search current buffer |
| `<leader>f/` | Live grep in open files |
| `<leader>f.` | Files, including hidden files |
| `<leader>fq` | Quickfix list |
| `<leader>f:` | Command history |
| `<leader>gf` | Git-tracked files |
| `<leader>gc` | Git commits |

### LSP

Set when a language server attaches to the buffer.

| Key | Action |
|---|---|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `grr` | References |
| `gri` | Implementations |
| `grt` | Type definition |
| `grn` | Rename (Neovim default) |
| `gra` | Code action (Neovim default) |
| `K` | Hover documentation (Neovim default) |
| `<leader>ds` | Document symbols |
| `<leader>ws` | Workspace symbols |
| `<leader>cd` | Show line diagnostics in a float |
| `<leader>cq` | Send diagnostics to the location list |
| `<leader>cy` | Copy the diagnostic on the current line |

### Git (Gitsigns)

| Key | Action |
|---|---|
| `]c` | Next hunk |
| `[c` | Previous hunk |
| `<leader>gs` | Stage hunk (normal and visual) |
| `<leader>gr` | Reset hunk (normal and visual) |
| `<leader>gS` | Stage buffer |
| `<leader>gR` | Reset buffer |
| `<leader>gp` | Preview hunk |
| `<leader>gd` | Diff against index |
| `<leader>gD` | Diff against last commit |
| `<leader>gb` | Blame line |

### Harpoon

| Key | Action |
|---|---|
| `<leader>a` | Add file |
| `<leader>q` | Open menu |
| `<leader>n` | Next file |
| `<leader>p` | Previous file |
| `<leader>1` to `<leader>9` | Jump to file 1 to 9 |

### Completion (Insert Mode)

| Key | Action |
|---|---|
| `<Tab>` / `<C-n>` | Next item |
| `<S-Tab>` / `<C-p>` | Previous item |
| `<S-CR>` | Confirm |
| `<C-Space>` | Open completion menu |
| `<C-b>` / `<C-f>` | Scroll documentation |
| `<C-j>` | Expand snippet or jump to next placeholder |
| `<C-h>` | Jump to previous placeholder |

### Text Editing (mini.nvim)

| Key | Action |
|---|---|
| `sa` | Add surrounding |
| `sd` | Delete surrounding |
| `sr` | Replace surrounding |
| `sf` / `sF` | Find surrounding right / left |
| `sh` | Highlight surrounding |
| `i` / `a` | Inside / around text objects (operator and visual mode) |
| `gc` / `gcc` | Toggle comment / comment line (Neovim default) |


## Plugins

### Editing

- `vim-sleuth`: detects indentation settings per file
- `mini.nvim`: `mini.ai` for extra text objects, `mini.surround` for surrounding pairs, `mini.statusline` for the status line
- `nvim-autopairs`: closes brackets and quotes automatically
- `todo-comments.nvim`: highlights `TODO`, `FIXME` and similar comments
- `harpoon` (v2): quick switching between a short list of marked files

### Navigation and UI

- `telescope.nvim`: fuzzy finder for files, grep, buffers, LSP results and more
- `telescope-fzf-native.nvim`: faster sorting for Telescope
- `telescope-ui-select.nvim`: uses Telescope for selection prompts such as code actions
- `which-key.nvim`: shows available keys after pressing a prefix
- `gitsigns.nvim`: git change markers in the sign column and hunk actions
- `nvim-highlight-colors`: shows colour codes such as `#ea83a5` in their colour
- `render-markdown.nvim`: renders headings, code blocks and lists in markdown buffers
- `smear-cursor.nvim`: animated cursor movement
- `fidget.nvim`: LSP progress messages

### Language Support

- `nvim-treesitter` (`main` branch): installs parsers and enables Treesitter highlighting per buffer. Missing parsers install automatically when a file of that type is opened.
- `nvim-lspconfig`: default configs for language servers
- `mason.nvim`: installs language servers and tools
- `mason-lspconfig.nvim`: enables every LSP server installed through Mason
- `mason-tool-installer.nvim`: makes sure the listed servers and tools are installed
- `lazydev.nvim`: Neovim API completion and types when editing Lua config

### Completion, Formatting and Linting

- `nvim-cmp`: completion menu with LSP, snippet, path and `lazydev` sources
- `LuaSnip` + `friendly-snippets`: snippet engine and snippet collection
- `conform.nvim`: formatting and format on save
- `nvim-lint`: runs `shellcheck` on shell scripts

## Theme

The `groob` theme lives in `lua/themes/groob`.

- `colors.lua` holds the palette
- `init.lua` defines the highlight groups
- `local transparent = true` at the top of `init.lua` makes backgrounds transparent so the terminal shows through
- Comments are italic and function names are bold

## Useful Commands

| Command | Purpose |
|---|---|
| `:Lazy` | Manage plugins |
| `:Lazy sync` | Install, update and clean plugins |
| `:Mason` | Manage LSP servers and tools |
| `:ConformInfo` | Show formatters for the current buffer |
| `:checkhealth` | Check the config and plugins for problems |
| `:checkhealth nvim-treesitter` | Check the tree-sitter CLI and installed parsers |
| `:TSUpdate` | Update Treesitter parsers |
| `:Inspect` | Show highlight groups under the cursor |
| `:InspectTree` | Show the Treesitter syntax tree |
