vim.api.nvim_create_autocmd("FileType", {
    desc = "Enable Treesitter",
    group = vim.api.nvim_create_augroup("enable_treesitter", {}),
    -- Don't filter by `pattern`, install and enable Treesitter parsers for all languages.
    callback = function()
        -- Enable Treesitter syntax highlighting.
        if pcall(vim.treesitter.start) then
            -- Use Treesitter indentation and folds.
            vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            vim.wo.foldmethod = "expr"
            vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
        end
    end,
})

return {
    {
        "nvim-treesitter/nvim-treesitter",
        lazy = false,
        branch = "main",
        build = function() require("nvim-treesitter").update() end,
    },
    -- Custom Textobjects
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        keys = function()
            local keys = {
                --- Swaps
                {
                    "<leader>rsp",
                    function() require("nvim-treesitter-textobjects.swap").swap_next("@parameter.inner") end,
                    desc = "Swap with next parameter",
                },
                {
                    "<leader>rsP",
                    function() require("nvim-treesitter-textobjects.swap").swap_previous("@parameter.inner") end,
                    desc = "Swap with previous parameter",
                },
            }

            local selects = {
                { "af", "@function.outer" },
                { "if", "@function.inner" },
                { "ac", "@class.outer" },
                { "ic", "@class.inner" },
                { "ap", "@parameter.outer" },
                { "ip", "@parameter.inner" },
                { "al", "@loop.outer" },
                { "il", "@loop.inner" },
                { "ab", "@block.outer" },
                { "ib", "@block.inner" },
                { "as", "@local.scope" },
            }
            for _, obj in ipairs(selects) do
                keys[#keys + 1] = {
                    obj[1],
                    function() require("nvim-treesitter-textobjects.select").select_textobject(obj[2], "textobjects") end,
                    mode = { "x", "o" },
                    desc = obj[2],
                }
            end

            return keys
        end,
        opts = {
            select = {
                enable = true,
                lookahead = true,
                selection_modes = {
                    ["@parameter.outer"] = "v", -- char-wise
                    ["@function.outer"] = "V", -- line-wise
                    ["@class.outer"] = "<c-v>", -- block-wise
                },
            },
        },
    },

    -- Adjust indent with treesitter injections
    {
        "wurli/contextindent.nvim",
        -- This is the only config option; you can use it to restrict the files
        -- which this plugin will affect (see :help autocommand-pattern).
        opts = { pattern = "*.md" },
        dependencies = { "nvim-treesitter/nvim-treesitter" },
    },
    --- Display current code context as sticky header
    {
        "nvim-treesitter/nvim-treesitter-context",
        opts = {
            mode = "topline",
            multiline_threshold = 5,
        },
    },

    {
        "folke/todo-comments.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        cmd = { "TodoTrouble" },
        lazy = false,
        config = true,
        -- stylua: ignore
        keys = {
            { "]t", function() require("todo-comments").jump_next() end, desc = "Next todo comment" },
            { "[t", function() require("todo-comments").jump_prev() end, desc = "Previous todo comment" },
            { "<leader>kt", function() Snacks.picker.todo_comments() end, desc = "TODOs" },
            { "<leader>kT", function() Snacks.picker.todo_comments({ keywords = { "TODO", "FIX", "FIXME" } }) end, desc = "Todo/Fix/Fixme" },
        },
    },
    {
        "eero-lehtinen/oklch-color-picker.nvim",
        event = "VeryLazy",
        keys = {
            -- One-handed keymap recommended, you will be using the mouse
            {
                "<leader>uc",
                function() require("oklch-color-picker").pick_under_cursor() end,
                desc = "Color pick under cursor",
            },
        },
        ---@type oklch.Opts
        opts = {},
    },
    {
        "rachartier/tiny-glimmer.nvim",
        event = "VeryLazy",
        opts = {
            -- your configuration
        },
    },
    {
        "zeybek/camouflage.nvim",
        event = { "BufReadPre", "BufNewFile" },
        keys = {
            { "<leader>umt", "<cmd>CamouflageToggle<cr>", desc = "Toggle Camouflage" },
            { "<leader>umr", "<cmd>CamouflageReveal<cr>", desc = "Reveal Line" },
            { "<leader>umf", "<cmd>CamouflageFollowCursor<cr>", desc = "Follow Cursor" },
        },
        opts = {
            enabled = false,
            style = "text",
            hidden_text = "••••••",
            policy = {
                rules = {
                    {
                        id = "ignore-env-assign",
                        action = "ignore",
                        value_prefix = "$",
                        parser = "env",
                    },
                },
            },
        },
    },
}
