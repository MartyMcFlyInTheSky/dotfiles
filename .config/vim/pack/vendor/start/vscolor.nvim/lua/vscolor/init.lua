local M = {}


-- Opinionated improvements over vscode colortheme
-- - noexcept specifiers for lambdas colored correctly ([] noexcept (){})
-- - different colors for lambda capture groups
-- attributes [[maybe_unused]] have same colorings
--

function M.apply()
    -- From https://github.com/microsoft/vscode/tree/f7152e2ee24c188d120e79a64ec1fdf12fdfe8d6/extensions/theme-defaults/themes
    -- Treesitter highlights
    
    -- General highlighting

    -- scope: string.tag
    vim.api.nvim_set_hl(0, "@string", { fg = vim.g.salmon })

    -- scope: comment
    vim.api.nvim_set_hl(0, "@comment", { fg = "#6A9955" })

    -- scope: entity.other.attribute-name
    vim.api.nvim_set_hl(0, "@property", { fg = "#9cdcfe" })
    vim.api.nvim_set_hl(0, "@keyword.import", { fg = "#C586C0" })

    -- return statement
    vim.api.nvim_set_hl(0, "@keyword.return", { fg = "#C586C0" })

    -- Variable and parameter name
    vim.api.nvim_set_hl(0, "@variable.parameter", { fg = "#9CDCFE" })
    vim.api.nvim_set_hl(0, "@variable.parameter.refsymbol", { fg = "#569CD6" })
    vim.api.nvim_set_hl(0, "@variable.member", { fg = "#9CDCFE" })
    vim.api.nvim_set_hl(0, "@variable", { fg = "#9CDCFE" })

    -- attribute declaration
    vim.api.nvim_set_hl(0, "@attribute", { fg = "#4EC9B0" })

    -- literals
    vim.api.nvim_set_hl(0, "@number", { fg = "#B5CEA8" })
    -- vim.api.nvim_set_hl(0, "@character", { fg = "#B5CEA8" }) ??? tbd

    -- cpp
    -- name: Control flow / Special keywords
        -- vim.api.nvim_set_hl(0, "@constant", { fg = "#C586C0" })
        vim.api.nvim_set_hl(0, "@constant", { fg = "#4FC1FF" })
        -- exception keywords (try, catch, noexcept, throw)
        vim.api.nvim_set_hl(0, "@keyword.exception", { fg = "#C586C0"})
        -- conditional keywords (if ,else, case, switch)
        vim.api.nvim_set_hl(0, "@keyword.conditional", { fg = "#C586C0"})
        vim.api.nvim_set_hl(0, "@keyword.repeat", { fg = "#C586C0"})

    -- namespace
    vim.api.nvim_set_hl(0, "@module", { fg = "#4EC9B0"})
    vim.api.nvim_set_hl(0, "@type", { fg = "#4EC9B0"})

    -- type definition
    vim.api.nvim_set_hl(0, "@type.definition", { fg = "#569CD6"})

    -- auto, double, int, ...
    vim.api.nvim_set_hl(0, "@type.builtin", { fg = "#569CD6"})
    -- this
    vim.api.nvim_set_hl(0, "@variable.builtin", { fg = "#569CD6"})

    -- const
    vim.api.nvim_set_hl(0, "@keyword.modifier", { fg = "#569CD6"})

    -- boolean
    vim.api.nvim_set_hl(0, "@boolean", { fg = "#569CD6"})

    -- functions
    vim.api.nvim_set_hl(0, "@function.builtin", { fg = "#DCDCAA"})
    -- function call
    vim.api.nvim_set_hl(0, "@function.call", { fg = "#DCDCAA"})

    -- function declaration
    vim.api.nvim_set_hl(0, "@function", { fg = "#DCDCAA"})

    -- highlight lambda capture brackets
    vim.api.nvim_set_hl(0, "@lambda.capture.bracket", { fg = "#ff8400"})

    -- Lua
    -- goto, in, local
    vim.api.nvim_set_hl(0, "@keyword", { fg = "#569CD6"})
    -- function keywords
    vim.api.nvim_set_hl(0, "@keyword.function", { fg = "#C586C0"})
    -- String in function calls (no idea why this is special?)
    vim.api.nvim_set_hl(0, "@string.regexp", { fg = "#CE9178"})


    -- Integrations:
    -- Rainbow parentheses
    -- Mimick the now integrated Bracket Pair Colorizer 2 (https://marketplace.visualstudio.com/items?itemName=CoenraadS.bracket-pair-colorizer-2) and extend it a bit
    local yellow = "#ffd700"
    local magenta = "#da70d6"
    local blue = "#179fff"

    -- local dark_yellow = "#ffae00"
    -- local violet = "#b96fd9"
    -- local light_blue = "#17ecff"
    --
    -- local orange = "#ff8400"

    vim.api.nvim_set_hl(0, "RainbowDelimiterRed", { fg = yellow })
    vim.api.nvim_set_hl(0, "RainbowDelimiterYellow", { fg = magenta })
    vim.api.nvim_set_hl(0, "RainbowDelimiterBlue", { fg = blue })
    vim.api.nvim_set_hl(0, "RainbowDelimiterOrange", { fg = yellow })
    vim.api.nvim_set_hl(0, "RainbowDelimiterGreen", { fg = magenta })
    vim.api.nvim_set_hl(0, "RainbowDelimiterViolet", { fg = blue })
    vim.api.nvim_set_hl(0, "RainbowDelimiterCyan", { fg = yellow })

end

-- Reasons:
-- treesitter grammar for C/C++ doesn't distinguish enum members
-- some tokens like [[attribute]] are not distinguished granular enough like vscode like seperation of brackets and identifiers (not important)

function M.setup(opts)
    print("Setup called in vscolor!")
end

return M

