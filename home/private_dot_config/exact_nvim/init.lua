-------------------------------------------------
-- Support functions
-------------------------------------------------
local function get_buffer_content()
  return table.concat(
    vim.api.nvim_buf_get_lines(0, 0, -1, false),
    "\n"
  )
end

local function get_visual_selection()
  -- Yank current visual selection into the 'v' register
  --
  -- Note that this makes no effort to preserve this register
  vim.cmd('noau normal! "vy"')

  return vim.fn.getreg('v')
end

local function get_default_remote_branch()
  local handle = io.popen("git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/@@'")
  local default_branch = "origin/main"

  if handle then
    local result = handle:read("*a"):gsub("%s+", "")
    handle:close()
    if result ~= "" then
      default_branch = result
    end
  end

  return default_branch
end

local function run_in_tmux_fn(command, opts)
  return function ()
    opts = opts or {}
    local tmux_cmd = opts.tmux_cmd or "new-window"
    local with_pause = opts.with_pause == nil and true or opts.with_pause

    local full_command = type(command) == "function" and command() or command

    local postfix = with_pause and '; read -n 1' or ''
    local execute = true

    opts.prompt = opts.prompt or false
    if opts.prompt then
      vim.ui.input({ prompt = command }, function(input)
        if input then
          full_command = command .. " " .. input
        else
          execute = false
        end
      end)
    end

    if execute then
      full_command = string.format("tmux %s \"$SHELL -i -c '%s %s'\"", tmux_cmd, full_command, postfix)
      vim.fn.system(full_command)
    end
  end
end

local function run_or_prompt_fn(main_command, opts)
  opts = opts or {}
  local is_shell_command = opts.is_shell_command or false
  local is_quick_execute = opts.quick_execute or false
  local move_result_to_new_tab = opts.move_result_to_new_tab or false
  local postfix = opts.postfix or ""

  local base_command =
    (is_shell_command and "!:" or ":") ..
    main_command ..
    " "

  return function()
    if (is_quick_execute) then
      local word_under_cursor = vim.fn.expand("<cWORD>")

      vim.api.nvim_feedkeys(base_command .. word_under_cursor .. postfix .. "\n", "n", false)
    else
      vim.api.nvim_feedkeys(base_command .. postfix, "n", false)
    end

    if move_result_to_new_tab then
      vim.defer_fn(function()
        vim.cmd('tab split | tabprev | quit | tabnext')
      end, 20)
    end
  end
end

-------------------------------------------------
-- Options
-------------------------------------------------
-- mapleader and maplocalleader here so that all <LEADER> keybindings will work
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- Disable netrw
vim.g.loaded = 1
vim.g.loaded_netrwPlugin = 1

-- Enable 24-bit colour because why not
vim.opt.termguicolors = true

-- Save undo history to a file
vim.opt.undofile = true
vim.opt.undodir = os.getenv('HOME') .. '/.vim/undodir'

-- Case-insensitive searching UNLESS \C or capital in search
vim.opt.ignorecase = true
vim.opt.smartcase = true
-- Highlight search results while typing search pattern
vim.opt.incsearch = true
-- Highlight search results after 'Enter'
vim.opt.hlsearch = true

-- Enable line numbers display
vim.opt.number = true
-- Swap absolute line numbers to relative ones
vim.opt.relativenumber = true

-- Hide buffer when it's abandoned instead of unloading it
vim.opt.hidden = true

-- Ensure that there are at least 8 lines above and below the cursor when scrolling buffer
vim.opt.scrolloff = 8

-- Sets how neovim will display certain whitespace in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Do not highlight horizontal and vertical lines of a cursor by default
vim.opt.cursorline = false
vim.opt.cursorcolumn = false

-- Decrease update time
vim.opt.updatetime = 250

-- 'background' is left unset: nvim reads it from the terminal's reply to an
-- OSC 11 query, at startup and again whenever the terminal reports a theme
-- change. Inside tmux the reply comes from the attached client, so Ghostty and
-- Blink each get their own light or dark, not the Mac's.

-- Comment these two for now: I remember those causing some issues, but let's try again
-- vim.o.swapfile = false
-- vim.o.backup = false

vim.opt.iskeyword:remove('_')

vim.opt.clipboard = 'unnamed,unnamedplus'

vim.opt.signcolumn = "yes"
vim.diagnostic.config({
  update_in_insert = true,
})

-- Detect helm filetype
vim.filetype.add({
  extension = {
    gotmpl = 'gotmpl',
  },
  pattern = {
    [".*/templates/.*%.tpl"] = "helm",
    [".*/templates/.*%.ya?ml"] = "helm",
    ["helmfile.*%.ya?ml"] = "helm",
  },
})

-------------------------------------------------
-- Initialise lazy.nvim
-------------------------------------------------
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', -- latest stable release
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-------------------------------------------------
-- Plugins setup
-------------------------------------------------
require('lazy').setup({
  -------------------------------------------------
  -- UI
  -------------------------------------------------
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    opts = {
      messages = {
        -- TODO: Disabled currently because of the https://github.com/rcarriga/nvim-notify/issues/63
        -- Check periodically to see if it's fixed
        enabled = false,
      },
      popupmenu = {
        enabled = false,
      },
      lsp = {
        -- override markdown rendering so that hover docs use **Treesitter**
        override = {
          ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
          ["vim.lsp.util.stylize_markdown"] = true,
        },
        -- Noice opens this popup even when the server answers after insert mode
        -- ended, and it then stays until the cursor moves. <C-s> asks for it.
        signature = { auto_open = { enabled = false } },
      },
      -- you can enable a preset for easier configuration
      presets = {
        bottom_search = true, -- use a classic bottom cmdline for search
        command_palette = false, -- position the cmdline and popupmenu together
        long_message_to_split = true, -- long messages will be sent to a split
        inc_rename = false, -- enables an input dialog for inc-rename.nvim
        lsp_doc_border = false, -- add a border to hover docs and signature help
      },
    },
    dependencies = {
      -- if you lazy-load any plugin below, make sure to add proper `module="..."` entries
      "MunifTanjim/nui.nvim",
      -- OPTIONAL:
      --   `nvim-notify` is only needed, if you want to use the notification view.
      --   If not available, we use `mini` as the fallback
      "rcarriga/nvim-notify",
    }
  },
  {
    "rcarriga/nvim-notify",
    opts = {
      background_colour = "#FFF0AA"
    },
  },
  -------------------------------------------------
  -- LSP / Autocompletion
  -------------------------------------------------
  {
    'neovim/nvim-lspconfig',
    dependencies = {
      {'williamboman/mason.nvim'},
      {'williamboman/mason-lspconfig.nvim'},
    },
  },

  { 'tpope/vim-sleuth' }, -- Heuristic tabstop / softtabstop / etc.

  -------------------------------------------------
  -- Coding
  -------------------------------------------------

  {
    'echasnovski/mini.pairs',
    version = '*',
    event = 'VeryLazy',
    opts = {},
  },
  {
    'echasnovski/mini.surround',
    opts = {
      mappings = {
        add = 'cv', -- Add surrounding in Normal and Visual modes
        delete = 'cd', -- Delete surrounding
        replace = 'cs', -- Replace surrounding
      },
    },
  },
  {
    'folke/flash.nvim',
    event = "VeryLazy",
    opts = {
      modes = {
        char = {
          enabled = false
        },
      },
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function() require("flash").jump() end },
      { "S", mode = { "n", "x", "o" }, function() require("flash").treesitter() end },
      { "r", mode = "o", function() require("flash").remote() end },
      { "R", mode = { "o", "x" }, function() require("flash").treesitter_search() end },
      { "<c-s>", mode = { "c" }, function() require("flash").toggle() end },
    },
  },
  {
    'Wansmer/treesj',
    lazy = true,
    keys = { 'gS' },
    config = function()
      local treesj = require('treesj')
      local lang_utils = require('treesj.langs.utils')
      treesj.setup({
        dot_repeat = true,
        use_default_keymaps = false,
        langs = {
          ruby = {
            array = lang_utils.set_preset_for_list({
              join = {
                space_in_brackets = false,
              }
            })
          }
        }
      })

      vim.keymap.set('n', 'gS', function() treesj.toggle() end)
    end
  },
  {
    'echasnovski/mini.ai',
    event = 'VeryLazy',
    opts = function()
      local ai = require('mini.ai')
      return {
        n_lines = 250,
        custom_textobjects = {
          b = { { '%b()', '%b[]', '%b{}' }, '^.().*().$' },
          l = ai.gen_spec.treesitter({ a = '@block.outer', i = '@block.inner' }, {}),
          f = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }, {}),
          m = ai.gen_spec.treesitter({ a = '@method.outer', i = '@method.inner' }, {}),
          c = ai.gen_spec.treesitter({ a = '@class.outer', i = '@class.inner' }, {}),
        },
      }
    end,
  },

  -------------------------------------------------
  -- Editor improvements
  -------------------------------------------------
  { 'stevearc/qf_helper.nvim', config = true }, -- QuickFix window improvements
  {
    'folke/trouble.nvim', -- Better QuickFix window
    opts = {}
  },
  {
    'mistricky/codesnap.nvim', -- Code screenshots from a visual selection
    version = '*',
    cmd = { 'CodeSnap', 'CodeSnapSave', 'CodeSnapASCII', 'CodeSnapHighlight', 'CodeSnapSaveHighlight' },
    opts = {
      show_workspace = false,
      snapshot_config = {
        -- codesnap's bundled "candy" with its italic styles removed
        theme = 'candy-upright',
        themes_folders = { vim.fn.stdpath('config') .. '/codesnap-themes' },
        watermark = { content = '' },
        background = '#00000000',
        window = {
          margin = { x = 0, y = 0 },
          title_config = { font_family = 'BerkeleyMono Nerd Font Mono' },
        },
        code_config = {
          font_family = 'BerkeleyMono Nerd Font Mono',
          breadcrumbs = { enable = false },
        },
      },
    },
    config = function(_, opts)
      require('codesnap').setup(opts)
      -- The window bar shows `title`, which codesnap never fills; it is rebuilt per
      -- snapshot, so wrap the builder to put the current file name there
      local config = require('codesnap.config')
      local get_config = config.get_config
      config.get_config = function()
        local snapshot = get_config()
        snapshot.title = vim.fn.expand('%:t')
        return snapshot
      end
    end,
  },
  {
    "nvim-neotest/neotest",
    lazy = true,
    dependencies = {
      "nvim-neotest/nvim-nio",
      "nvim-lua/plenary.nvim",
      "nvim-treesitter/nvim-treesitter",
      -- Runners
      "fredrikaverpil/neotest-golang",
      "olimorris/neotest-rspec",
      "nvim-neotest/neotest-vim-test",
    },
    config = function()
      require("neotest").setup({
        adapters = {
          require("neotest-rspec"),
          require("neotest-golang"),
          require("neotest-vim-test")({
            ignore_file_types = { "ruby", "go" },
          }),
        },
      })
    end
  },

  -------------------------------------------------
  -- Language plugins
  -------------------------------------------------
  {
    'iamcco/markdown-preview.nvim',
    ft = { 'markdown' },
    build = function() vim.fn["mkdp#util#install"]() end,
    init = function()
      vim.g.mkdp_filetypes = { 'markdown' }
    end,
  },

  -------------------------------------------------
  -- Git integration
  -------------------------------------------------
  {
    'lewis6991/gitsigns.nvim',
    opts = {
      signcolumn = false, -- off by default; toggle with <LEADER>tg
    },
    keys = {
      { '<LEADER>tg', function() require('gitsigns').toggle_signs() end, desc = 'Toggle git signs' },
      { '<LEADER>td', function() require('gitsigns').toggle_deleted() end, desc = 'Toggle deleted lines inline' },
      { '<LEADER>tp', function() require('gitsigns').preview_hunk() end, desc = 'Preview hunk (added + removed)' },
      { '<LEADER>tb', function() require('gitsigns').change_base(get_default_remote_branch(), true) end, desc = 'Gitsigns base → default branch' },
      { ']h', function() require('gitsigns').nav_hunk('next') end, desc = 'Next hunk' },
      { '[h', function() require('gitsigns').nav_hunk('prev') end, desc = 'Previous hunk' },
    },
  },
  {
    'tpope/vim-fugitive',
    lazy = false,
    keys = {
      { '<LEADER>gg', vim.cmd.G },
      { '<LEADER>gfo', ':G fetch origin<CR>' },
      { '<LEADER>gbl', ':G blame -C -C -C<CR>' },
      { '<LEADER>glg', ':Gclog --oneline<CR>' },
      { '<LEADER>gcp', ':G cherry-pick<SPACE>' },
      { '<LEADER>gbc', ':G branch --sort=-committerdate<CR>' },
      { '<LEADER>gcm', function ()
        local output = vim.fn.system('git branch -l')

        if string.find(output, 'master') then
          vim.cmd('G checkout master')
        else
          vim.cmd('G checkout main')
        end
      end
      },
      {
        '<LEADER>gop', function()
          local target = vim.fn.expand("<cWORD>")
          vim.cmd("!" .. string.format("url=$(gh pr list --search %s --state=all --json=url --jq=\".[0].url\") && open $url", target))
        end
      },
      { '<LEADER>gso', run_or_prompt_fn('G show') },
      { '<LEADER>gsO', run_or_prompt_fn('G show', { quick_execute = true, move_result_to_new_tab = true }) },
      { '<LEADER>grb', ':G rebase<SPACE>' },
      { '<LEADER>gri', run_or_prompt_fn('G rebase --interactive') },
      { '<LEADER>grI', run_or_prompt_fn('G rebase --interactive', { quick_execute = true, postfix = "~1" }) },
      { '<LEADER>gra', ':G rebase --abort<CR>' },
      { '<LEADER>grc', ':G rebase --continue<CR>' },
      { '<LEADER>grs', ':G reset --soft<SPACE>' },
      { '<LEADER>grh', ':G reset --hard<SPACE>' },
      { '<LEADER>grv', run_or_prompt_fn('G revert') },
      { '<LEADER>grV', run_or_prompt_fn('G revert', { quick_execute = true }) },
      { '<LEADER>gco', ':G checkout<SPACE>' },
      { '<LEADER>gcb', ':G checkout -b<SPACE>' },
      {
        '<LEADER>gcB',
        function()
          local default_branch = get_default_remote_branch()
          local cmd = ":G checkout -b  " .. default_branch
          local left_moves = string.rep("<Left>", #default_branch + 1)
          vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(cmd .. left_moves, true, false, true), "n", false)
        end,
      },
      { '<LEADER>gce', ':G commit --allow-empty -m \'\'<LEFT>' },
      {
        '<LEADER>gpl',
        function()
          vim.system({ 'git', 'pull', '--rebase', '--tags', '--force' }, { text = true }, function(pull)
            vim.schedule(function()
              if pull.code ~= 0 then
                vim.notify((pull.stderr or '') .. (pull.stdout or ''), vim.log.levels.ERROR)
                return
              end
              vim.system(
                { 'git', 'submodule', 'update', '--init', '--recursive' },
                { text = true },
                function(sub)
                  vim.schedule(function()
                    local out = (pull.stdout or '') .. (sub.stdout or '') .. (sub.stderr or '')
                    vim.notify(out, sub.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR)
                    vim.cmd('checktime')
                  end)
                end
              )
            end)
          end)
        end,
      },
      { '<LEADER>gpo', ':G push<CR>' },
      { '<LEADER>gpf', ':G push --force-with-lease origin HEAD<CR>' },
      { '<LEADER>gpF', ':G push --force origin HEAD<CR>' },
      { '<LEADER>gpp', ':G push origin HEAD:' },
      { '<LEADER>gst', ':G stash<CR>' },
      { '<LEADER>gsa', ':G stash apply<CR>' },
      { '<LEADER>gsb', ':G stash pop<CR>' },
      { '<LEADER>gsu', ':G branch --set-upstream-to=origin/' },
      { '<LEADER>gbd', ':G branch -D <SPACE>' },
      {
        '<LEADER>gpc',
        function()
          local handle = io.popen("git rev-parse --abbrev-ref HEAD 2>/dev/null")

          if handle then
            local branch = handle:read("*a"):gsub("%s+", "")

            vim.cmd('G push origin HEAD:' .. branch)
          end
        end
      },
      { '<LEADER>gap', ':G commit --amend --no-edit | G push --force origin HEAD<CR>' },
      { '<LEADER>gf', ':G fetch<CR>' },
      {
        '<LEADER>gpr',
        function()
          vim.fn.system('tmux new-window -n "pr" git-push-pr')
        end,
      },
      {
        '<LEADER>gwp', -- "git worktree prinstine"
        function()
          -- Step 1: Check for uncommitted changes
          local status = vim.fn.system("git status --porcelain 2>/dev/null")
          if status ~= "" then
            vim.notify("Uncommitted changes present", vim.log.levels.ERROR)
            return
          end

          -- Get worktree branch name (directory name)
          local worktree_branch = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")

          -- Get default remote branch
          local default_branch = get_default_remote_branch()

          -- Step 2: Git fetch
          vim.notify("Fetching...", vim.log.levels.INFO)
          local fetch_result = vim.fn.system("git fetch 2>&1")
          if vim.v.shell_error ~= 0 then
            vim.notify("git fetch failed: " .. fetch_result, vim.log.levels.ERROR)
            return
          end

          -- Step 3: Checkout worktree branch
          local checkout_result = vim.fn.system("git checkout " .. worktree_branch .. " 2>&1")
          if vim.v.shell_error ~= 0 then
            vim.notify("git checkout failed: " .. checkout_result, vim.log.levels.ERROR)
            return
          end

          -- Step 4: Check for unpushed commits
          local commits_ahead = vim.fn.system("git log " .. default_branch .. "..HEAD --oneline 2>/dev/null")
          if commits_ahead ~= "" then
            vim.notify("Branch " .. worktree_branch .. " has commits not in " .. default_branch .. ":\n" .. commits_ahead, vim.log.levels.ERROR)
            return
          end

          -- Step 5: Reset hard to default branch
          local reset_result = vim.fn.system("git reset --hard " .. default_branch .. " 2>&1")
          if vim.v.shell_error ~= 0 then
            vim.notify("git reset failed: " .. reset_result, vim.log.levels.ERROR)
            return
          end

          vim.notify("Worktree reset to " .. default_branch, vim.log.levels.INFO)
        end,
      }
    },
  },
  {
    'sindrets/diffview.nvim',
    keys = {
      {
        '<LEADER>gd',
        function()
          local function resolve_base()
            -- Prefer the remote's default branch when a remote HEAD is set.
            local remote = vim.fn.systemlist('git symbolic-ref --short refs/remotes/origin/HEAD')[1]
            if vim.v.shell_error == 0 and remote and remote ~= '' then
              return remote
            end
            -- Fall back to a local default branch (no remote, or origin/HEAD unset).
            for _, b in ipairs({ 'main', 'master' }) do
              vim.fn.system({ 'git', 'rev-parse', '--verify', '--quiet', 'refs/heads/' .. b })
              if vim.v.shell_error == 0 then
                return b
              end
            end
            return nil
          end

          local base = resolve_base()
          if not base then
            vim.notify('diffview: could not resolve a default branch', vim.log.levels.WARN)
            return
          end
          vim.cmd('DiffviewOpen ' .. base .. '..HEAD')
        end,
        desc = 'Diffview vs default branch',
      },
    },
  },
  {
    'tpope/vim-rhubarb',
    config = function ()
      vim.keymap.set('n', '<LEADER>gbr', vim.cmd.GBrowse)
      vim.keymap.set('v', '<LEADER>gbr', function()
        vim.cmd([[ execute "normal! \<ESC>" ]])
        vim.cmd("'<'>GBrowse")
      end)
    end
  },

  -------------------------------------------------
  -- Appearance
  -------------------------------------------------
  {
    'ellisonleao/gruvbox.nvim',
    priority = 1000,
    version = '2.0.0',
    config = function ()
      local gruvbox = require('gruvbox')

      -- Dark uses hard contrast (matches Ghostty "Gruvbox Dark Hard");
      -- light uses medium (matches Ghostty "Gruvbox Light").
      -- Transparent, so a terminal with another theme (Blink) keeps its own
      -- background under gruvbox's text.
      local function apply()
        gruvbox.setup({
          contrast = vim.o.background == 'dark' and 'hard' or '',
          transparent_mode = true,
          overrides = {
            DiffAdd = { fg = "#b8bb26", bg = "NONE" },
            DiffDelete = { fg = "#fb4934", bg = "NONE" },
          },
        })
        vim.cmd([[colorscheme gruvbox]])
      end

      -- gruvbox gives NormalFloat a background but leaves FloatTitle pointing
      -- at Title (fg only), so both draw on the editor's background instead
      -- of the float's. `:colorscheme` resets highlight groups on every call,
      -- so a one-shot nvim_set_hl here would be dropped on the next re-apply;
      -- hooking ColorScheme (which fires on every `:colorscheme` call below,
      -- including the first) is what survives.
      vim.api.nvim_create_autocmd('ColorScheme', {
        callback = function()
          local bg = vim.api.nvim_get_hl(0, { name = 'NormalFloat' }).bg
          for _, name in ipairs({ 'FloatTitle', 'FloatFooter' }) do
            local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
            hl.bg = bg
            vim.api.nvim_set_hl(0, name, hl)
          end
        end,
      })

      apply()
      -- Re-apply whenever the background flips (set by the terminal's OSC 11 reply).
      vim.api.nvim_create_autocmd('OptionSet', { pattern = 'background', callback = apply })
    end
  },

  -- Screenshots of the current buffer or visual selection, via the `silicon`
  -- binary installed by the package script.
  {
    'segeljakt/vim-silicon',
    cmd = 'Silicon',
    init = function()
      vim.g.silicon = {
        -- vim-silicon calls funcref values right before it shells out, so this
        -- picks up whatever the terminal's OSC 11 reply last set 'background' to.
        theme = function()
          return vim.o.background == 'dark' and 'gruvbox-dark' or 'gruvbox-light'
        end,
        font = 'BerkeleyMono Nerd Font Mono',
        -- Padding around the code, kept equal to the gruvbox background so the
        -- image reads as one surface.
        background = function()
          return vim.o.background == 'dark' and '#1d2021' or '#f9f5d7'
        end,
        ['pad-horiz'] = 40,
        ['pad-vert'] = 40,
        ['window-controls'] = false,
        output = '~/Downloads/silicon-{time:%Y-%m-%d-%H%M%S}.png',
      }
    end,
  },

  -------------------------------------------------
  -- Navigation
  -------------------------------------------------
  {
    'declancm/windex.nvim',
    lazy = true,
    keys = {
      { "<LEADER>h", "<CMD>lua require('windex').switch_window('left')<CR>" },
      { "<LEADER>j", "<CMD>lua require('windex').switch_window('down')<CR>" },
      { "<LEADER>k", "<CMD>lua require('windex').switch_window('up')<CR>" },
      { "<LEADER>l", "<CMD>lua require('windex').switch_window('right')<CR>" },
    },
  },
  { 'echasnovski/mini.bracketed', version = '*', config = true },
  -- Open alternative files for the current buffer.
  {
    'rgroli/other.nvim',
    lazy = true,
    config = function()
      -- Config function here is explicit cause Lazy.nvim cannot find that module
      require('other-nvim').setup({
        mappings = {
          'rails'
        }
      })
    end,
    cmd = 'Other'
  },

  -- Files manager
  {
    'stevearc/oil.nvim',
    lazy = true,
    opts = {},
    keys = {
      { '<LEADER>fl', vim.cmd.Oil }
    },
    dependencies = { { "echasnovski/mini.icons", opts = {} } },  -- use if prefer mini.icons
  },

  -- Image preview
  {
    '3rd/image.nvim',
    event = 'VeryLazy',
    build = false,
    opts = {
      backend = 'kitty',
      processor = 'magick_cli',
      max_width_window_percentage = 100,
      max_height_window_percentage = 100,
      tmux_show_only_in_active_window = true,
      integrations = {
        markdown = { enabled = true },
        neorg = { enabled = true },
        html = { enabled = false },
        css = { enabled = false },
      },
    },
  },

  -- Telescope
  {
    'nvim-telescope/telescope.nvim',
    dependencies = {
      { 'nvim-lua/plenary.nvim' },
      { 'nvim-telescope/telescope-fzf-native.nvim', build = 'make' },
      { 'nvim-telescope/telescope-ui-select.nvim' },
    },
    config = function()
      local previewers = require('telescope.previewers')
      local telescope_image_preview = require('telescope_image_preview')

      require('telescope').setup({
        defaults = {
          buffer_previewer_maker = telescope_image_preview.wrap_buffer_previewer_maker(
            previewers.buffer_previewer_maker
          ),
        },
        extensions = {
          ['ui-select'] = {
            require('telescope.themes').get_dropdown(),
          },
        },
        pickers = {
          find_files = {
            mappings = {
              i = {
                ['<C-y>'] = function()
                  local entry = require("telescope.actions.state").get_selected_entry()
                  local cb_opts = vim.opt.clipboard:get()
                  if vim.tbl_contains(cb_opts, "unnamed") then vim.fn.setreg("*", entry.path) end
                  if vim.tbl_contains(cb_opts, "unnamedplus") then
                    vim.fn.setreg("+", entry.path)
                  end
                  vim.fn.setreg("", entry.path)
                end,
              }
            }
          }
        }
      })
      require('telescope').load_extension('fzf')
      require('telescope').load_extension('ui-select')
    end,
  },


  -- Treesitter
  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    build = ':TSUpdate',
  },
  { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main' },
  { 'RRethy/nvim-treesitter-endwise' },
  { 'windwp/nvim-ts-autotag', opts = {} },

})

-------------------------------------------------
-- Configure Treesitter
-------------------------------------------------
vim.defer_fn(function() -- Defer Treesitter setup after first render to improve startup time of 'nvim {filename}'
  require('nvim-treesitter').install {
    'ruby', 'elixir', 'terraform', 'hcl', 'lua', 'vimdoc', 'vim',
    'markdown', 'markdown_inline', 'clojure', 'javascript', 'typescript', 'tsx', 'python', 'go',
    'git_config', 'git_rebase', 'gitcommit', 'gitignore', 'gitattributes',
  }

  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local max_filesize = 100 * 1024 -- 100 KB
      local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
      if ok and stats and stats.size > max_filesize then
        return
      end

      if not pcall(vim.treesitter.start, args.buf) then
        return
      end

      if vim.bo[args.buf].filetype ~= 'ruby' then
        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end,
  })
end, 0)

-------------------------------------------------
-- Configure Telescope
-------------------------------------------------
local actions = require('telescope.actions')
local builtin = require('telescope.builtin')

local search_and_replace_mappings_fn = function(_, map)
  map({ 'n', 'i' }, '<CR>', actions.send_to_qflist + actions.open_qflist)

  return true
end

vim.keymap.set('n', '<LEADER>u', vim.cmd.Undotree)

vim.keymap.set('n', '<LEADER>nd', function()
  require('notify').dismiss({ silent = true, pending = true })
end, { desc = 'Dismiss all notifications' })

vim.keymap.set('n', '<LEADER>cf', function()
  vim.cmd('edit ~/.local/share/chezmoi/home/private_dot_config/exact_nvim/init.lua', { silent = true })
end)

vim.keymap.set('n', '<LEADER>cs', function()
  vim.cmd('!chezmoi apply ~/.config/nvim/init.lua', { silent = true })
  vim.cmd('source ' .. vim.fn.stdpath('config') .. '/init.lua')
end)

vim.keymap.set('n', '<LEADER>cc', run_in_tmux_fn(
  function() return 'chezmoi apply --force --source-path ' .. vim.fn.expand('%') end,
  { tmux_cmd = "split-window -h -p 25", with_pause = false }
))

vim.keymap.set('n', '<LEADER>bb',builtin.buffers)
vim.keymap.set('n', '<LEADER>/', function()
  builtin.live_grep({
    file_ignore_patterns = { "thoughts/" }
  })
end)
vim.keymap.set('n', '<LEADER>?', builtin.resume)
vim.keymap.set('v', '<LEADER>/',
  function()
    require('telescope.builtin').grep_string({
      search = get_visual_selection()
    })
  end
)

vim.keymap.set('n', '<LEADER>fo', vim.cmd.Other)

vim.keymap.set('n', '<LEADER>fd',
  function()
    require('telescope.builtin').find_files({
      cwd = require('telescope.utils').buffer_dir()
    })
  end
)

vim.keymap.set('n', '<LEADER>fr',
  function()
    require('telescope.builtin').grep_string({
      attach_mappings = search_and_replace_mappings_fn
    })
  end
)

vim.keymap.set('v', '<LEADER>fr',
  function()
    require('telescope.builtin').grep_string({
      search = get_visual_selection(),
      attach_mappings = search_and_replace_mappings_fn
    })
  end
)

local telescope_find_files = function()
  require('telescope.builtin').find_files({
    cwd = vim.fn.getcwd(),
    hidden = true,
    file_ignore_patterns = { "^.git/", "^node_modules/" },
  })
end

vim.keymap.set('n', '<LEADER>fb', require('telescope.builtin').buffers)
vim.keymap.set('n', '<LEADER>fh', require('telescope.builtin').help_tags)
vim.keymap.set('n', '<LEADER>ft', function()
  local results = vim.fn.systemlist("fd --type f --no-ignore . thoughts 2>/dev/null | sort -r")
  if #results == 0 then return end
  local order = {}
  for i, r in ipairs(results) do order[r] = i end

  require('telescope.pickers').new({}, {
    prompt_title = 'Thoughts',
    finder = require('telescope.finders').new_table({
      results = results,
      entry_maker = function(line)
        return { value = line, display = line, ordinal = line, path = vim.fn.getcwd() .. "/" .. line }
      end,
    }),
    sorter = require('telescope.sorters').Sorter:new({
      scoring_function = function(_, prompt, line)
        if prompt ~= "" and not line:lower():find(prompt:lower(), 1, true) then return -1 end
        return order[line] or 0
      end,
    }),
    previewer = require('telescope.config').values.file_previewer({}),
  }):find()
end)
vim.keymap.set('n', '<LEADER>fp', telescope_find_files)

-------------------------------------------------
-- Setup LSP / Autocompletion
-------------------------------------------------


-- Configure LSP servers using vim.lsp.config (Neovim 0.11+ API)
-- Must be called BEFORE mason-lspconfig.setup()
local on_init = function(client)
  client.server_capabilities.semanticTokensProvider = nil
end

vim.lsp.config('*', {
  on_init = on_init,
})

vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      diagnostics = {
        globals = { 'vim' }
      },
    }
  }
})

vim.lsp.config('yamlls', {
  settings = {
    yaml = {
      keyOrdering = false,
    }
  }
})

vim.lsp.config('gopls', {})

vim.lsp.config('ts_ls', {})

-- Ruby is pinned per project, and mise-gem-exec resolves the Ruby from its own
-- cwd. nvim spawns servers from wherever nvim was started, which is a sibling
-- worktree often enough, so the process is launched from the project root here.
local function mise_gem_cmd(gem)
  return function(dispatchers, config)
    return vim.lsp.rpc.start(
      { vim.fn.expand("~/.local/bin/mise-gem-exec"), gem },
      dispatchers,
      { cwd = config.root_dir }
    )
  end
end

vim.lsp.config('ruby_lsp', {
  cmd = mise_gem_cmd("ruby-lsp"),
  init_options = {
    addonSettings = {
      ["Ruby LSP Rails"] = {
        enablePendingMigrationsPrompt = false,
      }
    }
  }
})

vim.lsp.config('rubocop', {
  cmd = mise_gem_cmd("rubocop"),
})

require('mason').setup({})
require('mason-lspconfig').setup({
  -- ruby_lsp is deliberately absent: Mason's gem binstub hardcodes the Ruby it
  -- was installed under, so it fails Bundler's version gate in any project on a
  -- different Ruby. The mise-gem-exec cmd above resolves the project's Ruby instead.
  ensure_installed = {
    'lua_ls',
    'ts_ls',
    'gopls',
    'yamlls'
  },
})

-- mason-lspconfig only auto-enables the servers Mason installed, so the
-- mise-backed ruby_lsp above would never start without this.
vim.lsp.enable('ruby_lsp')

-- Neovim draws this menu itself. A plugin menu is a float that the plugin must
-- close, and blink.cmp left it open when the cursor went to a buffer where
-- completion is off.
--
-- A buffer has one source: its language server (LspAttach below), or else the
-- words of the open buffers. The 'o' flag would put both in one menu, but it
-- asks the server after each character and opens a menu on empty lines.
vim.opt.autocomplete = true
vim.opt.complete = { '.', 'w', 'b' }
vim.opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }

local function pum_accept()
  -- 'noselect' leaves every item unselected, so take the first one, as <CR> did before.
  return vim.fn.complete_info({ 'selected' }).selected == -1 and '<C-n><C-y>' or '<C-y>'
end

vim.keymap.set('i', '<CR>', function()
  if vim.fn.pumvisible() == 1 then return pum_accept() end
  -- mini.pairs leaves <CR> alone when it is mapped, so call it here. It loads
  -- after startup and returns raw key codes.
  return _G.MiniPairs and vim.fn.keytrans(MiniPairs.cr()) or '<CR>'
end, { expr = true })

vim.keymap.set({ 'i', 's' }, '<Tab>', function()
  if vim.snippet.active({ direction = 1 }) then return '<Cmd>lua vim.snippet.jump(1)<CR>' end
  if vim.fn.pumvisible() == 0 then return '<Tab>' end
  return #vim.fn.complete_info({ 'items' }).items == 1 and pum_accept() or '<C-n>'
end, { expr = true })

vim.keymap.set({ 'i', 's' }, '<S-Tab>', function()
  if vim.snippet.active({ direction = -1 }) then return '<Cmd>lua vim.snippet.jump(-1)<CR>' end
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
end, { expr = true })

local last_char -- the last character typed in insert mode
vim.keymap.set('i', '<C-Space>', function()
  last_char = nil
  vim.lsp.completion.get()
end)

-- <C-w> deletes one part of a snake_case name, as the motions do.
vim.keymap.set('i', '<C-w>', '<Cmd>let &l:iskeyword = get(b:, "normal_iskeyword", &l:iskeyword)<CR><C-w><Cmd>setlocal iskeyword+=_<CR>')

-------------------------------------------------
-- Autogroups - General
-------------------------------------------------
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

autocmd('VimResized', {
  group = augroup('glebglazov-resize', {clear = true}),
  callback = function()
    vim.cmd('wincmd =')
  end
})

-------------------------------------------------
-- Autogroups — All files
-------------------------------------------------

-- Completion finds the start of a name with 'iskeyword', which has no '_' here.
-- Without it, accepting foo_bar after "foo_b" can give "foo_foo_bar".
local iskeyword_group = augroup('glebglazov-completion-iskeyword', { clear = true })
autocmd('ModeChanged', {
  group = iskeyword_group,
  pattern = '[^i]*:i*',
  callback = function()
    vim.b.normal_iskeyword = vim.bo.iskeyword
    vim.opt_local.iskeyword:append('_')
  end
})
autocmd('ModeChanged', {
  group = iskeyword_group,
  pattern = 'i*:[^i]*',
  callback = function()
    if vim.b.normal_iskeyword then
      vim.bo.iskeyword = vim.b.normal_iskeyword
      vim.b.normal_iskeyword = nil
    end
  end
})

-- Neovim shows a server's late answer even when you typed on, for example past
-- a space. Close a menu that the last character did not ask for.
local late_menu_group = augroup('glebglazov-late-completion', { clear = true })
autocmd('InsertCharPre', {
  group = late_menu_group,
  callback = function() last_char = vim.v.char end
})
autocmd('CompleteChanged', {
  group = late_menu_group,
  callback = function()
    local wanted = vim.b.completion_chars
    if not wanted or not last_char or vim.list_contains(wanted, last_char) or last_char:match('%d') then return end
    vim.schedule(function()
      if vim.fn.pumvisible() == 1 then vim.api.nvim_feedkeys(vim.keycode('<C-e>'), 'n', false) end
    end)
  end
})

autocmd('FileType', {
  group = augroup('glebglazov-no-autocomplete', { clear = true }),
  pattern = { 'fugitive', 'fugitiveblame', 'gitcommit', 'gitrebase', 'help', 'TelescopePrompt', 'oil' },
  callback = function(event)
    vim.bo[event.buf].autocomplete = false
  end
})

autocmd('LspAttach', {
  group = augroup('lsp-attach', { clear = true }),
  callback = function(event)
    local buffnr = event.buf

    -- Accepting an LSP item then expands its snippet and adds its imports.
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method('textDocument/completion', buffnr) then
      -- The server names only characters such as '.', so add those of a word.
      local provider = client.server_capabilities.completionProvider
      if provider then
        local chars = vim.list_extend(vim.split('abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_', ''), provider.triggerCharacters or {})
        provider.triggerCharacters = vim.list.unique(chars)
        vim.b[buffnr].completion_chars = provider.triggerCharacters
      end
      vim.lsp.completion.enable(true, client.id, buffnr, { autotrigger = true })
      vim.bo[buffnr].autocomplete = false
    end

    vim.keymap.set('n', 'K', vim.lsp.buf.hover, {buffer = buffnr})
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, {buffer = buffnr})
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, {buffer = buffnr})
    vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, {buffer = buffnr})
    vim.keymap.set('n', 'go', vim.lsp.buf.type_definition, {buffer = buffnr})
    vim.keymap.set('n', 'gr', vim.lsp.buf.references, {buffer = buffnr})
    vim.keymap.set('n', 'gs', vim.lsp.buf.signature_help, {buffer = buffnr})
    vim.keymap.set('n', 'gl', vim.diagnostic.open_float, {buffer = buffnr})
  end
})

-- A server that stops, or fails to start, gives the buffer its words back.
autocmd('LspDetach', {
  group = augroup('lsp-detach', { clear = true }),
  callback = function(event)
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = event.buf, method = 'textDocument/completion' })) do
      if client.id ~= event.data.client_id then return end
    end
    vim.b[event.buf].completion_chars = nil
    vim.bo[event.buf].autocomplete = true
  end
})

autocmd('BufWritePre', {
  group = augroup('glebglazov-remove-end-of-line-spaces', {clear = true}),
  pattern = '*',
  command = '%s/\\s\\+$//e',
})

autocmd('BufWritePre', {
  group = augroup('glebglazov-remove-end-of-file-empty-lines', {clear = true}),
  pattern = '*',
  command = '%s#\\($\\n\\s*\\)\\+\\%$##e',
})

autocmd('VimEnter', {
  group = augroup('glebglazov-open-git-status-at-startup', {clear = true}),
  callback = function()
    local is_headless = false
    local has_file_arg = false

    local startup_args = vim.v.argv
    for _, arg in ipairs(startup_args) do
      if arg == '--headless' then
        is_headless = true
        break
      elseif not string.match(arg, '^-') and arg ~= vim.v.argv[1] then
        -- Check if argument is not a flag and not the nvim executable name
        has_file_arg = true
      end
    end

    if not is_headless and not has_file_arg then
      -- Check if we're in a bare repo root and cd to default worktree
      local cwd = vim.fn.getcwd()
      local git_dir = cwd .. '/.git'

      -- Detect bare repo: .git is a directory with bare = true config
      local is_bare_repo = vim.fn.isdirectory(git_dir) == 1
        and vim.fn.system('git -C ' .. cwd .. ' config --get core.bare'):gsub('%s+', '') == 'true'

      if is_bare_repo then
        -- We're in a bare repo root, cd to default branch worktree
        local default_branches = {'main', 'master'}
        for _, branch in ipairs(default_branches) do
          local worktree_path = cwd .. '/' .. branch
          if vim.fn.isdirectory(worktree_path) == 1 then
            vim.cmd('cd ' .. worktree_path)
            break
          end
        end
      end

      -- Land on the fugitive status window. Outside a work tree :G has nothing
      -- to show, so the file picker stays the fallback there.
      local in_work_tree = vim.fn.systemlist({'git', 'rev-parse', '--is-inside-work-tree'})[1] == 'true'

      if in_work_tree then
        -- Scheduled: at VimEnter fugitive's status buffer renders empty, it
        -- needs the event loop to spin once before it can populate.
        vim.schedule(function()
          vim.cmd.G()
          vim.cmd.only()
        end)
      else
        telescope_find_files()
      end
    end
  end
})

-------------------------------------------------
-- Autogroups — Fugitive
-------------------------------------------------

local fugitive_group = augroup('glebglazov-fugitive-settings', {clear = true})

autocmd('FileType', {
  group = fugitive_group,
  pattern = 'fugitive',
  callback = function ()
    vim.keymap.set('n', '<TAB>', '=', { remap = true, silent = true, buffer = true }) -- TIL: in vim.keymap.set only "remap" option works
    vim.keymap.set('n', 'ce', ':G commit --allow-empty<CR>', { silent = true, buffer = true })
  end
})

autocmd('FileType', {
  group = fugitive_group,
  pattern = 'gitcommit',
  callback = function()
    vim.opt_local.textwidth = 0
    vim.opt_local.wrapmargin = 0
    vim.opt_local.colorcolumn = "72"
  end
})

-------------------------------------------------
-- Autogroups — Lua
-------------------------------------------------
autocmd('FileType', {
  group = augroup('glebglazov-lua-settings', {clear = true}),
  pattern = 'lua',
  callback = function ()
    local execute_lua_snippet_fn = function(opts)
      local content_fn = opts.content_fn

      return function()
        local file_path = vim.fn.tempname()
        local file = io.open(file_path, "w")

        if file then
          local content = content_fn()

          file:write(content)
          file:close()

          vim.cmd(string.format("luafile %s", file_path))
        else
          print("Failed to open file for writing")
        end
      end
    end

    vim.keymap.set('n', '<LEADER>fe',
      execute_lua_snippet_fn({
        content_fn = get_buffer_content
      }),
      { buffer = true }
    )

    vim.keymap.set('v', '<LEADER>fe',
      execute_lua_snippet_fn({
        content_fn = get_visual_selection
      }),
      { buffer = true }
    )
  end
})

-------------------------------------------------
-- Autogroups — Ruby
-------------------------------------------------
autocmd('FileType', {
  group = augroup('glebglazov-ruby-settings', {clear = true}),
  pattern = 'ruby',
  callback = function ()
    vim.keymap.set('n', '<LEADER>tl', function() vim.cmd('!rubocop -A %') end, { buffer = true })

    local pairs = require('mini.pairs')
    pairs.map_buf(0, 'i', '|', { action = 'closeopen', pair = '||' })
  end
})

-------------------------------------------------
-- Autogroups — Golang
-------------------------------------------------
autocmd('FileType', {
  group = augroup('glebglazov-golang-settings', {clear = true}),
  pattern = 'go',
  callback = function ()
    local full_path = vim.fn.expand("%")
    vim.keymap.set('n', '<LEADER>ef', run_in_tmux_fn("go run " .. full_path), { buffer = true })
  end
})

-------------------------------------------------
-- Autogroups — Markdown
-------------------------------------------------
autocmd('FileType', {
  group = augroup('glebglazov-markdown-settings', {clear = true}),
  pattern = 'markdown',
  callback = function ()
    vim.keymap.set('n', '<LEADER>vf', function() vim.cmd('MarkdownPreview') end, { buffer = true })
  end
})

-- Run gofmt/gofmpt, import packages automatically on save
autocmd('BufWritePre', {
  group = augroup('setGoFormatting', {clear = true}),
  pattern = '*.go',
  callback = function()
    local params = vim.lsp.util.make_range_params()
    params.context = { only = { "source.organizeImports" } }
    local result = vim.lsp.buf_request_sync(0, "textDocument/codeAction", params, 2000)
    for _, res in pairs(result or {}) do
      for _, r in pairs(res.result or {}) do
        if r.edit then
          vim.lsp.util.apply_workspace_edit(r.edit, "utf-16")
        else
          vim.lsp.buf.execute_command(r.command)
        end
      end
    end

    vim.lsp.buf.format()
  end
})

-------------------------------------------------
-- Autogroups — JSON
-------------------------------------------------
autocmd('FileType', {
  group = augroup('glebglazov-json-settings', {clear = true}),
  pattern = 'json',
  callback = function ()
    vim.bo.equalprg = [=[
      sh -c 'input=$(cat); jq_output=$(echo "$input" | jq . 2>/dev/null); [[ $? -eq 0 ]] && echo "$jq_output" || echo "$input"'
    ]=]
  end
})

-------------------------------------------------
-- Local code review
-------------------------------------------------
require('review').setup {
  default_base = get_default_remote_branch,
  keys = {
    add_comment       = '<LEADER>rc',
    delete_comment    = '<LEADER>rd',
    export            = '<LEADER>ree',
    files             = '<LEADER>rf',
    start             = '<LEADER>rs',
    start_commit      = '<LEADER>rS',
    home              = '<LEADER>rr',
    switch            = '<LEADER>rll',
    clear             = '<LEADER>rX',
    finish            = '<LEADER>rQ',
    preview           = '<LEADER>rep',
    pick_comment      = '<LEADER>rlc',
    grep              = '<LEADER>r/',
    send              = '<LEADER>reE',
    -- What the review's keys do. Two ways in: `g?` where the review is being
    -- read -- not `?`, which the changeset window needs for its own backward
    -- search -- and the leader key from everywhere else: the comment form, a
    -- file opened for a closer look.
    help              = 'g?',
    help_anywhere     = '<LEADER>r?',
    -- Short, and bound only on the review's own buffers and its changeset
    -- window -- which is what lets them shadow `]f`, `]c` and `<C-i>` there and
    -- mean nothing anywhere else.
    next_hunk         = ']e',
    prev_hunk         = '[e',
    last_hunk         = ']E',
    first_hunk        = '[E',
    next_file         = ']f',
    prev_file         = '[f',
    next_comment      = ']c',
    prev_comment      = '[c',
    comment_hunk      = '<Tab>',
    toggle_auto_form  = '<LEADER>rta',
    toggle_signs      = '<LEADER>rts',
    toggle_deleted    = '<LEADER>rtd',
    toggle_resolved   = '<LEADER>rtr',
  },
}

vim.keymap.set('n', '<LEADER>as', function() require('agent_pane').message_popup() end,
  { silent = true, desc = 'Agent: send message to agent pane' })

-------------------------------------------------
-- Autogroups — QuickFix
-------------------------------------------------
autocmd('FileType', {
  group = augroup('glebglazov-quickfix-settings', {clear = true}),
  pattern = 'qf',
  callback = function ()
    vim.api.nvim_buf_set_keymap(0, '', 'dd', ':.Reject<cr>', { silent = true })
    -- window-local statusline so the global REVIEW badge doesn't duplicate into qf
    vim.wo.statusline = ' %t%{exists("w:quickfix_title") ? " " . w:quickfix_title : ""} %=%-14(%l,%c%V%) %P'
  end
})

-------------------------------------------------
-- Keybindings
-------------------------------------------------

-- General
vim.keymap.set('n', '<ESC>', ':noh<CR>', { silent = true })
vim.keymap.set('v', '#', 'y/<C-R>"<CR>', { silent = true })
vim.keymap.set('n', '<LEADER><tab>', ':b#<CR>', { silent = true })

-- Prefer the keymap: typing `:ScreenDiff` opens noice's cmdline float, and
-- closing it can repaint the leftover before the report reads the screen.
vim.api.nvim_create_user_command('ScreenDiff', function() require('screen_diff').report() end, {})
vim.keymap.set('n', '<LEADER>sd', function() require('screen_diff').report() end)

vim.keymap.set({'n', 'v'}, '<LEADER>th', function()
  if vim.opt.cursorline:get() or vim.opt.cursorcolumn:get() then
    vim.opt.cursorline = false
    vim.opt.cursorcolumn = false
  else
    vim.opt.cursorline = true
    vim.opt.cursorcolumn = true
  end
end)

-- cd to current files' directory
vim.keymap.set('n', '<LEADER>cdc', ':cd %:p:h<CR>', { silent = true })

-- on search, center the screen
vim.keymap.set(
  'c', '<CR>',
  function() return vim.fn.getcmdtype() == '/' and '<CR>zzzv' or '<CR>' end,
  { expr = true }
)
vim.keymap.set('n', 'n', 'nzzzv')
vim.keymap.set('n', 'N', 'Nzzzv')

-- Copy to clipboard
vim.keymap.set('v', '<LEADER>y', '"+y')
vim.keymap.set('n', '<LEADER>Y', '"+yg_')
vim.keymap.set('n', '<LEADER>y', '"+y')
vim.keymap.set('n', '<LEADER>yy', '"+yy')

local function git_relative_path(path)
  local git_root = vim.fn.systemlist('git rev-parse --show-toplevel')[1]
  if git_root and path:sub(1, #git_root) == git_root then
    return path:sub(#git_root + 2)
  end
  return path
end

local function yank_file_path_fn(opts)
  return function()
    opts = opts or {}
    local path_manipulation_fn = opts.path_manipulation_fn or function(path) return path end

    local path = path_manipulation_fn(vim.fn.expand('%:p'))
    vim.fn.setreg('+', path)
    print("Copied to clipboard: " .. path)
  end
end

-- Git-relative paths
vim.keymap.set('n', '<LEADER>fY', yank_file_path_fn({
  path_manipulation_fn = function(path)
    local line_num = vim.api.nvim_win_get_cursor(0)[1]
    return git_relative_path(path) .. ':' .. line_num
  end
}), { silent = true })
vim.keymap.set('n', '<LEADER>fy', yank_file_path_fn({
  path_manipulation_fn = git_relative_path
}), { silent = true })

-- Absolute paths
vim.keymap.set('n', '<LEADER>faY', yank_file_path_fn({
  path_manipulation_fn = function(path)
    local line_num = vim.api.nvim_win_get_cursor(0)[1]
    return path .. ':' .. line_num
  end
}), { silent = true })
vim.keymap.set('n', '<LEADER>fay', yank_file_path_fn(), { silent = true })

vim.keymap.set('v', '<LEADER>fY', function()
  local v_line = vim.fn.getpos('v')[2]
  local cursor_line = vim.fn.getpos('.')[2]
  local start_line = math.min(v_line, cursor_line)
  local end_line = math.max(v_line, cursor_line)

  local path = git_relative_path(vim.fn.expand('%:p'))
  local range_path = path .. ':' .. start_line .. '-' .. end_line

  vim.fn.setreg('+', range_path)
  print("Copied to clipboard: " .. range_path)
end, { silent = true })

vim.keymap.set('n', '<LEADER>by', 'ggVGy')

-- Navigation
vim.keymap.set('n', '<C-D>', '<C-D>zz')
vim.keymap.set('n', '<C-U>', '<C-U>zz')
vim.keymap.set('v', '<C-D>', '<C-D>zz')
vim.keymap.set('v', '<C-U>', '<C-U>zz')

vim.keymap.set('n', 'H', '^')
vim.keymap.set('n', 'L', '$')
vim.keymap.set('v', 'H', '^')
vim.keymap.set('v', 'L', '$')

-- Paste without messing with register
vim.keymap.set('x', '<leader>p', "\"_dP")

-- Window
vim.keymap.set('n', '<LEADER>w', ':hide<CR>', { silent = true })
vim.keymap.set('t', '<LEADER>w', [[<C-\><C-n>:hide<CR>]])

vim.keymap.set('n', '<LEADER>bd', ':bd<CR>', { silent = true })
vim.keymap.set('n', '<LEADER>Bd', ':%bdelete | edit # | normal `', { silent = true })
vim.keymap.set('n', '<LEADER>d', ':vsp | :wincmd l<CR>', { silent = true })
vim.keymap.set('n', '<LEADER>D', ':sp | :wincmd j<CR>', { silent = true })

-- Running tests
vim.keymap.set('n', '<LEADER>tt', function() require("neotest").run.run() end)
vim.keymap.set('n', '<LEADER>tT', function() require("neotest").run.run(vim.fn.expand("%")) end)
vim.keymap.set('n', '<LEADER>ts', function() require("neotest").run.stop() end)
vim.keymap.set('n', '<LEADER>ta', function() require("neotest").run.attach() end)

-- Files / Projects
vim.keymap.set('n', '<LEADER>fs', ':up<CR>', { silent = true })
vim.keymap.set('n', '<LEADER>fS', ':wq<CR>', { silent = true })
vim.keymap.set('n', '<LEADER>pp', ':tcd ~/Dev/')

vim.keymap.set('n', '<LEADER>pp', ':tcd ~/Dev/')

vim.keymap.set('n', '<LEADER>qq', ':qa<CR>')
vim.keymap.set('n', '<LEADER>QQ', ':qa!<CR>')
