" TODO
" - colors for all flaoting windows
" - colors for treesitter context
" - colors for gitsigns
" - color for inactive code (e.g. excluded with a cmake definition)
" - fix: coloring when calling constructor, e.g. return OpmetRequestHandler(log, std::move(taf), std::move(metar)); -> OpmetRequestHandler is colored wrongly
"

" Name: vscolor.vim
" lua << EOF
" -- clear cache so this reloads changes.
" package.loaded['vscolor'] = nil
" 
" require('vscolor').set()
" EOF

function! SynGroup()
    let l:s = synID(line('.'), col('.'), 1)
    echo synIDattr(l:s, 'name') . ' -> ' . synIDattr(synIDtrans(l:s), 'name')
endfun

function! SynStack ()
    for i1 in synstack(line("."), col("."))
        let i2 = synIDtrans(i1)
        let n1 = synIDattr(i1, "name")
        let n2 = synIDattr(i2, "name")
        echo n1 "->" n2
    endfor
endfunction
"map gm :call SynStack()<CR>


" Tell vim we only support dark terminal backgrounds
" (https://vi.stackexchange.com/questions/12104/what-does-set-background-dark-do)
set background=dark
hi clear

if exists("g:colors_name")
    hi clear
endif
if exists('syntax on')
    syntax reset
endif

let g:colors_name='vscolor'

" Enable truecolor if available (safe in both)
if has('termguicolors')
  set termguicolors
endif


" Color palette
let s:fontgray = "#CCCCCC"
let s:linenrdarkgray = "#6E7681"
let s:backgray = "#1F1F1F"
let s:lighter_backgray = "#272727"
let s:whitewhite = "#FFFFFF"
let s:blue = "#4FC1FF"
let s:cursor = "#AEAFAD"
let s:darkgray_selected = "#2A2D2E"
let s:purple = "#C586C0"
let s:salmon = "#CE9178"
let s:green = "#6A9955"
let s:typegreen = "#4EC9B0"
let s:literalyellow = "#B5CEA8"
let s:funcyellow = "#DCDCAA"
let s:yellow = "#FFD700"
let s:orange = "#FF8400"
let s:darkgray = "#181818"
let s:vscodeblue = "#0078D4"
let s:attributeblue = "#9CDCFE"
let s:hlorange = "#9E6A03"
let s:hlbrown = "#623315"
let s:titleblue = "#569CD6"
let s:selectionblue = "#264F78"
let s:bookmarkgreen = "#00FF25"

" Diff colors -- resolved by actually running CodeDiff's real
" highlights.setup() (~/.local/share/nvim/lazy/vscode-diff.nvim/lua/codediff/ui/highlights.lua)
" headlessly against this colorscheme (see /tmp/opencode/probe_codediff_colors.lua),
" rather than guessed, since CodeDiff derives some colors (line_insert/line_delete)
" from whatever DiffAdd/DiffDelete already resolve to, with hardcoded fallbacks
" when a group has no effective background (e.g. DiffDelete here).
let s:diffaddbg = "#005523"    " == CodeDiffLineInsert (mirrors builtin DiffAdd bg)
let s:diffdeletebg = "#351D2B" " == CodeDiffLineDelete (builtin DiffDelete had no bg -> fallback)
let s:diffchangebg = "#4F5258" " == CodeDiffLineMove (mirrors builtin DiffChange bg)
let s:difftextbg = "#6E727B"   " == CodeDiffCharMove (brightened line_move)
let s:difffillerfg = "#444444" " == CodeDiffFiller fg (the "╱╱╱╱" filler glyph color)

" Extra char-level "which side" variants, used via winhighlight in our own
" scripts (see :MergeConflict in init.lua) to remap native DiffChange/DiffText
" per-window, since a single global DiffChange/DiffText can't split changed
" hunks into red(old)/green(new) the way CodeDiff does per-side.
let s:difftextaddbg = "#007631"    " == CodeDiffCharInsert
let s:difftextdeletebg = "#4A283C" " == CodeDiffCharDelete


function! s:hi(group, guisp, guifg, guibg, gui, cterm)
  let cmd = ""
  if a:guisp != ""
    let cmd = cmd . " guisp=" . a:guisp
  endif
  if a:guifg != ""
    let cmd = cmd . " guifg=" . a:guifg
  endif
  if a:guibg != ""
    let cmd = cmd . " guibg=" . a:guibg
  endif
  if a:gui != ""
    let cmd = cmd . " gui=" . a:gui
  endif
  if a:cterm != ""
    let cmd = cmd . " cterm=" . a:cterm
  endif
  if cmd != ""
    exec "hi " . a:group . cmd
  endif
endfunction


" --- Editor highlighting -------------------------------------------------
"
" End of buffer background
call s:hi("EndOfBuffer",   "NONE", s:backgray, "NONE", "NONE", "NONE") " python: doctest highlighting

" Editor area
call s:hi("Normal",         "NONE", s:fontgray, s:backgray, "NONE", "NONE")
call s:hi("LineNr",         "NONE", s:linenrdarkgray, s:backgray, "NONE", "NONE")
call s:hi("FoldColumn",     "NONE", s:linenrdarkgray, s:backgray, "NONE", "NONE")
call s:hi("SignColumn",     "NONE", s:linenrdarkgray, s:backgray, "NONE", "NONE")

" Cursor line
call s:hi("CursorLine",     "NONE", "NONE",    "NONE",    "NONE", "NONE")
call s:hi("CursorLineNr",   "NONE", s:fontgray, s:backgray, "NONE", "NONE")
call s:hi("CursorLineFold", "NONE", s:fontgray, s:backgray,    "NONE", "NONE")
call s:hi("CursorLineSign", "NONE", s:fontgray, s:backgray,    "NONE", "NONE")

" Splits seperator
call s:hi("VertSplit",     "NONE", s:linenrdarkgray, s:backgray, "NONE", "NONE")

call s:hi("ColorColumn",    "NONE", "NONE",    s:darkgray_selected, "NONE", "NONE")

" Statusline
call s:hi("StatusLine",     "NONE", s:whitewhite, s:darkgray_selected, "NONE", "NONE")
call s:hi("StatusLineNC",   "NONE", s:fontgray, s:darkgray, "NONE", "NONE")

" Searches
call s:hi("CurSearch",     "NONE", s:orange, "NONE", "reverse", "reverse") " Current search item
call s:hi("Search",   "NONE", "NONE", s:hlbrown, "NONE", "NONE") " Search item

call s:hi("IncSearch",     "NONE", s:orange, "NONE", "reverse", "reverse") " color current search as you type (vim9)

" Visual mode selection
call s:hi("Visual",     "NONE", "NONE", s:selectionblue, "NONE", "NONE") " color current search as you type (vim9)


"==============================================================================
"  Integrations
"==============================================================================

" LSP specific highlights (:h vim.lsp.buf.document_highlight())
call s:hi("LspReferenceText", "NONE", "NONE", s:hlbrown, "NONE", "NONE")
call s:hi("LspReferenceRead", "NONE", "NONE", s:hlbrown, "NONE", "NONE")
call s:hi("LspReferenceWrite", "NONE", "NONE", s:hlbrown, "NONE", "NONE")

" Native vim/nvim diff mode (:diffthis, vimdiff) -- matched to CodeDiff plugin
call s:hi("DiffAdd",    "NONE", "NONE", s:diffaddbg, "NONE", "NONE")
call s:hi("DiffDelete", "NONE", s:difffillerfg, s:diffdeletebg, "NONE", "NONE")
call s:hi("DiffChange", "NONE", "NONE", s:diffchangebg, "NONE", "NONE")
call s:hi("DiffText",   "NONE", "NONE", s:difftextbg, "NONE", "NONE")

" Side-specific variants for winhighlight remapping (see :MergeConflict)
call s:hi("DiffTextAdd",    "NONE", "NONE", s:difftextaddbg, "NONE", "NONE")
call s:hi("DiffTextDelete", "NONE", "NONE", s:difftextdeletebg, "NONE", "NONE")

" Match CodeDiff's filler glyph ("╱╱╱╱") instead of vim's default "-"
set fillchars+=diff:╱

" marks.vim

call s:hi("MarkSignHL",     "NONE", s:bookmarkgreen, "NONE", "NONE", "NONE") " color current search as you type (vim9)

" nvim-dap

if has('nvim')
    :lua vim.api.nvim_set_hl(0, 'YellowCursor', { fg='#FFCC00', bg=None })
    :lua vim.api.nvim_set_hl(0, 'YellowBack', { bg="#4C4C19" })
    :lua vim.fn.sign_define('DapStopped', { text='', texthl='YellowCursor', linehl='YellowBack', numhl=''})
    ":lua vim.fn.sign_define('DapBreakpoint', {text='B', texthl='', linehl='', numhl=''})
    ":lua vim.fn.sign_define('DapBreakpointCondition', {text='C', texthl='', linehl='', numhl=''})
    ":lua vim.fn.sign_define('DapLogPoint', {text='L', texthl='', linehl='', numhl=''})
    ":lua vim.fn.sign_define('DapStopped', {text='>', texthl='', linehl='#5D5A22', numhl='#5D5A22'})
    ":lua vim.fn.sign_define('DapBreakpointRejected', {text='R', texthl='', linehl='', numhl=''})
endif

" nvim-treesitter-context

call s:hi("TreesitterContext", "Black", "NONE", "NONE", "NONE", "NONE")
call s:hi("TreesitterContextBottom", "Black", "NONE", "NONE", "undercurl", "NONE")
call s:hi("TreesitterContextLineNumber", "Black", s:linenrdarkgray, "NONE", "NONE", "NONE")
call s:hi("TreesitterContextLineNumberBottom", "Black", s:linenrdarkgray, "NONE", "undercurl", "NONE")
"hi TreesitterContextBottom gui=underline guisp=Black
"hi TreesitterContextLineNumberBottom gui=underline guisp=Black
"
" nivm-dap-virtual-text
" TODO:
" - commented colors
call s:hi("NvimDapVirtualText", "NONE", s:orange, "NONE", "NONE", "NONE")
"call s:hi("NvimDapVirtualTextError", "Black", s:linenrdarkgray, "NONE", "undercurl", "NONE")
"call s:hi("DiagnosticVirtualTextError", "Black", s:linenrdarkgray, "NONE", "undercurl", "NONE")
"call s:hi("DiagnosticVirtualTextWarn", "Black", s:linenrdarkgray, "NONE", "undercurl", "NONE")
"call s:hi("NvimDapVirtualTextChanged", "Black", s:linenrdarkgray, "NONE", "undercurl", "NONE")


"==============================================================================
"  Syntax highlighting
"==============================================================================

" Fallbacks

call s:hi("Statement",   "NONE", s:blue, "NONE", "NONE", "NONE") " python False, None, True..
call s:hi("Conditional",   "NONE", s:purple, "NONE", "NONE", "NONE") " python if, else, ..

" NOTE: not is actually blue but we don't have a group for that
call s:hi("Operator",   "NONE", s:purple, "NONE", "NONE", "NONE") " python: and, if, is, not, or..
call s:hi("Exception",   "NONE", s:purple, "NONE", "NONE", "NONE") " python: except, finally, raise, try
call s:hi("Include",   "NONE", s:purple, "NONE", "NONE", "NONE") " python: from, import, ..
call s:hi("Define",   "NONE", s:typegreen, "NONE", "NONE", "NONE") " python: decorator (@)
call s:hi("Function",   "NONE", s:funcyellow, "NONE", "NONE", "NONE")
call s:hi("Comment", "NONE", s:green, "NONE", "NONE", "NONE") " Comments
call s:hi("Todo",   "NONE", s:blue, "NONE", "NONE", "NONE")
call s:hi("String",   "NONE", s:salmon, "NONE", "NONE", "NONE")
call s:hi("Number",   "NONE", s:literalyellow, "NONE", "NONE", "NONE")
call s:hi("Structure",   "NONE", s:typegreen, "NONE", "NONE", "NONE")
call s:hi("Error",   "NONE", "#ff0000", "#ff0000", "NONE", "NONE")

call s:hi("Constant",       "NONE", s:blue, "NONE", "NONE", "NONE")

call s:hi("Special",   "NONE", s:salmon, "NONE", "NONE", "NONE") " python: doctest highlighting, markdown hashes (###)
call s:hi("MatchParen",   "NONE", "NONE", s:hlbrown, "NONE", "NONE") " python: doctest highlighting

call s:hi("Title",   "NONE", s:titleblue, "NONE", "NONE", "NONE") " markdown: titles

"  C and C++

"  NOTE: Builting syntax files are terribly inacurate, especially for c++
call s:hi("cInclude",       "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("cIncluded",      "NONE", s:salmon, "NONE", "NONE", "NONE")
call s:hi("cppString",      "NONE", s:salmon, "NONE", "NONE", "NONE")

call s:hi("cStorageClass",  "NONE", s:blue, "NONE", "NONE", "NONE")
call s:hi("cppType",        "NONE", s:blue, "NONE", "NONE", "NONE")
call s:hi("cType",          "NONE", s:blue, "NONE", "NONE", "NONE")
call s:hi("Type",           "NONE", s:blue, "NONE", "NONE", "NONE")

call s:hi("cStatement",     "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("cppStatement",   "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("Statement",      "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("cConditional",   "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("cppExceptions",  "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("cLabel",         "NONE", s:purple, "NONE", "NONE", "NONE")
call s:hi("cRepeat",        "NONE", s:purple, "NONE", "NONE", "NONE")

call s:hi("cppNumber",      "NONE", s:literalyellow, "NONE", "NONE", "NONE")

call s:hi("cBlock",         "NONE", s:yellow, "NONE", "NONE", "NONE")
call s:hi("cComment",       "NONE", s:green, "NONE", "NONE", "NONE")
call s:hi("vimCommentTitle","NONE", s:green, "NONE", "NONE", "NONE")

call s:hi("cParen",         "NONE", s:yellow, "NONE", "NONE", "NONE")
call s:hi("cBracket",       "NONE", s:orange, "NONE", "NONE", "NONE")

" Vimscript
"
call s:hi("vimString",      "NONE", s:salmon, "NONE", "NONE", "NONE")
call s:hi("vimHiGuiRgb",    "NONE", s:literalyellow, "NONE", "NONE", "NONE")
call s:hi("vimHiGroup",     "NONE", s:typegreen, "NONE", "NONE", "NONE")
call s:hi("vimGroup",       "NONE", s:typegreen, "NONE", "NONE", "NONE")

call s:hi("vimHiKeyList",   "NONE", "#D4D4D4", "NONE", "NONE", "NONE")
call s:hi("vimHiGuiFgBg",   "NONE", s:fontgray, "NONE", "NONE", "NONE")
call s:hi("vimHiGui",       "NONE", s:fontgray, "NONE", "NONE", "NONE")
call s:hi("vimHiCterm",     "NONE", s:fontgray, "NONE", "NONE", "NONE")

call s:hi("vimHiAttrib",    "NONE", s:blue, "NONE", "NONE", "NONE")

call s:hi("vimKey",         "NONE", s:funcyellow, "NONE", "NONE", "NONE")
call s:hi("vimFunction",    "NONE", s:funcyellow, "NONE", "NONE", "NONE")
call s:hi("vimFuncName",    "NONE", s:funcyellow, "NONE", "NONE", "NONE")
call s:hi("vimFunc",        "NONE", s:funcyellow, "NONE", "NONE", "NONE")
call s:hi("vimFuncBody",    "NONE", s:orange, "NONE", "NONE", "NONE")

call s:hi("vimParenSep",    "NONE", s:yellow, "NONE", "NONE", "NONE")

call s:hi("vimVar",         "NONE", s:fontgray, "NONE", "NONE", "NONE")

" Python

call s:hi("pythonAttribute", "NONE", s:attributeblue, "NONE", "NONE", "NONE")
call s:hi("pythonExceptions", "NONE", s:typegreen, "NONE", "NONE", "NONE")

" Markdown

call s:hi("markdownItalic", "NONE", s:salmon, "NONE", "NONE", "NONE")
call s:hi("markdownDelimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownDelimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownListMarker", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownLinkText", "NONE", s:salmon, "NONE", "NONE", "NONE")
call s:hi("markdownUrl", "NONE", s:fontgray, "NONE", "underline", "underline")
call s:hi("markdownSpecial", "NONE", s:titleblue, "NONE", "underline", "underline")
call s:hi("markdownH1Delimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownH2Delimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownH3Delimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownH4Delimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownH5Delimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownH6Delimiter", "NONE", s:titleblue, "NONE", "NONE", "NONE")
call s:hi("markdownCode", "NONE", s:attributeblue, "NONE", "NONE", "NONE")
call s:hi("markdownCodeDelimiter", "NONE", s:salmon, "NONE", "NONE", "NONE")
call s:hi("markdownError", "NONE", s:fontgray, "NONE", "NONE", "NONE") " Disable errors as they are somehow broken

" Suppress these JSON warning colors even before a JSON buffer is loaded.
highlight! link jsonCommentError Normal
highlight! link jsonNoQuotesError Normal
highlight! link jsonStringSQError Normal

" Treesitter highlight groups for neovim

if has('nvim')
    " --- Tree-sitter scopes -------------------------------------------------
    " string.tag
    call s:hi("@string",                    "NONE", "#CE9178", "NONE", "NONE", "NONE")

    " comment
    call s:hi("@comment",                   "NONE", "#6A9955", "NONE", "NONE", "NONE")
    call s:hi("@property",                  "NONE", "#9CDCFE", "NONE", "NONE", "NONE")
    call s:hi("@constant",                  "NONE", "#4FC1FF", "NONE", "NONE", "NONE")
    call s:hi("@variable",                  "NONE", "#9CDCFE", "NONE", "NONE", "NONE")
    " attribute
    call s:hi("@attribute",                 "NONE", "#4EC9B0", "NONE", "NONE", "NONE")

    " entity.other.attribute-name
    call s:hi("@keyword.import",            "NONE", "#C586C0", "NONE", "NONE", "NONE")

    " return statement
    call s:hi("@keyword.return",            "NONE", "#C586C0", "NONE", "NONE", "NONE")

    " variable / params
    call s:hi("@variable.parameter",        "NONE", "#9CDCFE", "NONE", "NONE", "NONE")
    call s:hi("@variable.parameter.refsymbol","NONE","#569CD6","NONE","NONE","NONE")
    call s:hi("@variable.member",           "NONE", "#9CDCFE", "NONE", "NONE", "NONE")

    " literals
    call s:hi("@number",                    "NONE", "#B5CEA8", "NONE", "NONE", "NONE")
    " call s:hi("@character",              "NONE", "#B5CEA8", "NONE", "NONE", "NONE") " (tbd)
    
    " C / C++

    " call s:hi("@constant",               "NONE", "#C586C0", "NONE", "NONE", "NONE")

    call s:hi("@keyword.exception",         "NONE", "#C586C0", "NONE", "NONE", "NONE")
    call s:hi("@keyword.conditional",       "NONE", "#C586C0", "NONE", "NONE", "NONE")
    call s:hi("@keyword.repeat",            "NONE", "#C586C0", "NONE", "NONE", "NONE")

    call s:hi("@module",                    "NONE", "#4EC9B0", "NONE", "NONE", "NONE")
    call s:hi("@type",                      "NONE", "#4EC9B0", "NONE", "NONE", "NONE")
    call s:hi("@type.definition",           "NONE", "#569CD6", "NONE", "NONE", "NONE")
    call s:hi("@type.builtin",              "NONE", "#569CD6", "NONE", "NONE", "NONE")
    call s:hi("@variable.builtin",          "NONE", "#569CD6", "NONE", "NONE", "NONE")
    call s:hi("@keyword.modifier",          "NONE", "#569CD6", "NONE", "NONE", "NONE")
    call s:hi("@boolean",                   "NONE", "#569CD6", "NONE", "NONE", "NONE")

    " functions
    call s:hi("@function.builtin",          "NONE", "#DCDCAA", "NONE", "NONE", "NONE")
    call s:hi("@function.call",             "NONE", "#DCDCAA", "NONE", "NONE", "NONE")
    call s:hi("@function",                  "NONE", "#DCDCAA", "NONE", "NONE", "NONE")

    " lambda capture brackets
    call s:hi("@lambda.capture.bracket",    "NONE", "#FF8400", "NONE", "NONE", "NONE")

    " Lua

    call s:hi("@keyword",                   "NONE", "#569CD6", "NONE", "NONE", "NONE")
    call s:hi("@keyword.function",          "NONE", "#C586C0", "NONE", "NONE", "NONE")
    call s:hi("@string.regexp",             "NONE", "#CE9178", "NONE", "NONE", "NONE")

    " --- Integrations: Rainbow Delimiters ----------------------------------
    call s:hi("RainbowDelimiterRed",        "NONE", "#FFD700", "NONE", "NONE", "NONE")
    call s:hi("RainbowDelimiterYellow",     "NONE", "#DA70D6", "NONE", "NONE", "NONE")
    call s:hi("RainbowDelimiterBlue",       "NONE", "#179FFF", "NONE", "NONE", "NONE")
    call s:hi("RainbowDelimiterOrange",     "NONE", "#FFD700", "NONE", "NONE", "NONE")
    call s:hi("RainbowDelimiterGreen",      "NONE", "#DA70D6", "NONE", "NONE", "NONE")
    call s:hi("RainbowDelimiterViolet",     "NONE", "#179FFF", "NONE", "NONE", "NONE")
    call s:hi("RainbowDelimiterCyan",       "NONE", "#FFD700", "NONE", "NONE", "NONE")
endif
"

" Set terminal colors for playing well with plugins like fzf
" let g:terminal_ansi_colors = [
"   \ s:surface1, s:red, s:green, s:yellow, s:blue, s:pink, s:teal, s:subtext1,
"   \ s:surface2, s:red, s:green, s:yellow, s:blue, s:pink, s:teal, s:subtext0
" \ ]
