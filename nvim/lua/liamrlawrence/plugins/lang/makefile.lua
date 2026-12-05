return __LazyVirtualPlugin({
    "liamrlawrence/makefile.nvim",
    ft = { "make" },

    -- "gc" in Makefile will put # after @ on lines, so the comments aren't printed out
    config = function()
       -- Toggle "\t@cmd" <-> "\t@#cmd"; otherwise use the built-in commenter
        local function make_toggle(first, last)
            local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
            local all_at, any_plain = true, false

            for _, l in ipairs(lines) do
                if l:match("^%s*$") then
                    -- ignore blank lines
                elseif l:match("^\t@") then
                    if not l:match("^\t@#") then any_plain = true end
                else
                    all_at = false
                    break
                end
            end

            -- Range has non-"\t@" lines: defer to Neovim's normal gc
            if not all_at then
                return require("vim._comment").toggle_lines(first, last)
            end

            -- Same rule as gc: if any line is uncommented, comment all; else uncomment all
            for i, l in ipairs(lines) do
                if l:match("^\t@") then
                    if any_plain then
                        lines[i] = (l:gsub("^\t@#?", "\t@#"))
                    else
                        lines[i] = (l:gsub("^\t@#", "\t@"))
                    end
                end
            end
            vim.api.nvim_buf_set_lines(0, first - 1, last, false, lines)
        end

        -- operatorfunc needs a global (v:lua) function
        _G.__langs_makefile = {
            make_comment_op = function() make_toggle(vim.fn.line("'["), vim.fn.line("']")) end
        }

        local function op()
            vim.go.operatorfunc = "v:lua.__langs_makefile.make_comment_op"
            return "g@"
        end

        vim.api.nvim_create_autocmd("FileType", {
            pattern = "make",
            callback = function(ev)
                local o = { buffer = ev.buf, expr = true }
                vim.keymap.set({ "n", "x" }, "gc", op, o)
                vim.keymap.set("n", "gcc", function() return op() .. "_" end, o)
            end,
        })
    end,
})

