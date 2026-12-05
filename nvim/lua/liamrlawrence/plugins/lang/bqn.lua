return {
    "mlochbaum/BQN",
    ft = { "bqn" },

    init = function(plugin)
        vim.opt.rtp:append(plugin.dir .. "/editors/vim")
        vim.filetype.add({ extension = { bqn = "bqn" } })
    end,

    config = function()
        -- BQN glyph cheatsheet: toggles a popup in the top-right corner.
        -- Works in normal and insert mode and doesn't take focus, so you can keep typing.
        -- Layout is taken from the official keymap in mlochbaum/BQN editors/vim/keymap/bqn.vim;
        -- glyph colors use the same highlight links as its syntax/bqn.vim. Keys stay plain.
        vim.keymap.set({ "n", }, "<Leader>/bh", function()
            local open = vim.g.bqn_keymap_win
            if open and vim.api.nvim_win_is_valid(open) then
                vim.api.nvim_win_close(open, true)
                vim.g.bqn_keymap_win = nil
                return
            end

            local split = function(s) return vim.fn.split(s, "\\zs") end

            -- glyph -> highlight group (same links as BQN's syntax file; unlisted glyphs stay Normal)
            local hl = {}
            for group, glyphs in pairs({
                Type     = "𝔽𝔾𝕎𝕏𝕊+-×÷⋆√⌊⌈|¬∧∨<>≠=≤≥≡≢⊣⊢⥊∾≍⋈↑↓↕«»⌽⍉/⍋⍒⊏⊑⊐⊒∊⍷⊔!⍕⍎", -- functions
                Macro    = "˙˜˘¨⌜⁼´˝`",                                          -- 1-modifiers
                Operator = "∘○⊸⟜⌾⊘◶⎉⚇⍟⎊",                                       -- 2-modifiers
                PreProc  = "⟨⟩‿⋄",                                               -- list syntax, separator
                Number   = "¯∞π",
                Constant = "·",
                Comment  = "⍳↙↖",                                                -- in keymap, not valid BQN
            }) do
                for _, c in ipairs(split(glyphs)) do hl[c] = group end
            end

            -- { indent, unshifted keys, their glyphs, shifted keys, their glyphs }  (space = unmapped)
            local rows = {
                { 0,  "`1234567890-=", "˜˘¨⁼⌜´˝ ∞¯•÷×", "~!@#$%^&*()_+", "¬⎉⚇⍟◶⊘⎊⍎⍕⟨⟩√⋆" },
                { 7,  "qwertyuiop[]",  "⌽𝕨∊↑∧ ⊔⊏⊐π←→",  "QWERTYUIOP{}",  "↙𝕎⍷𝕣⍋  ⊑⊒⍳⊣⊢" },
                { 9,  "asdfghjkl;'",   "⍉𝕤↕𝕗𝕘⊸∘○⟜⋄↩",   "ASDFGHJKL:\"",   "↖𝕊 𝔽𝔾« ⌾»·˙" },
                { 11, "zxcvbnm,./",    "⥊𝕩↓∨⌊ ≡∾≍≠",    "ZXCVBNM<>?",    "⋈𝕏 ⍒⌈ ≢≤≥⇐" },
            }

            local lines, marks = {}, {}
            local function add(text_parts)
                -- text_parts: list of { text, hl_group_or_nil }; records byte ranges for highlights
                local out = ""
                for _, p in ipairs(text_parts) do
                    if p[2] then table.insert(marks, { #lines, #out, #out + #p[1], p[2] }) end
                    out = out .. p[1]
                end
                table.insert(lines, (out:gsub("%s+$", "")))
            end
            local function row(indent, keys, glyphs)
                local k, g = split(keys), split(glyphs)
                local parts = { { " " .. string.rep(" ", indent) } }
                for i = 1, #k do
                    local glyph = g[i] == " " and "" or g[i]
                    table.insert(parts, { k[i] .. " " })
                    table.insert(parts, { glyph, hl[glyph] })
                    table.insert(parts, { string.rep(" ", 3 - vim.fn.strdisplaywidth(glyph)) })
                end
                add(parts)
            end

            for _, r in ipairs(rows) do
                row(r[1], r[4], r[5]) -- shifted on top, like a keycap
                row(r[1], r[2], r[3])
                add({})
            end
            add({ { " space " }, { "‿", hl["‿"] }, { "        prefix: \\" } })

            local width = 0
            for _, l in ipairs(lines) do width = math.max(width, vim.fn.strdisplaywidth(l)) end

            local buf = vim.api.nvim_create_buf(false, true)
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
            local ns = vim.api.nvim_create_namespace("bqn_keymap_popup")
            for _, m in ipairs(marks) do
                vim.api.nvim_buf_set_extmark(buf, ns, m[1], m[2], { end_col = m[3], hl_group = m[4] })
            end
            vim.bo[buf].modifiable = false
            vim.bo[buf].bufhidden = "wipe"

            vim.g.bqn_keymap_win = vim.api.nvim_open_win(buf, false, {
                relative = "editor", anchor = "NE", row = 1, col = vim.o.columns - 1,
                width = width + 1, height = #lines,
                style = "minimal", border = "rounded", focusable = false,
                title = " BQN keymap ", title_pos = "center",
            })
        end, { desc = "Toggle BQN keymap cheatsheet" })
    end,
}

