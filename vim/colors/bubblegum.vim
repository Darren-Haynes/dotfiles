" Bubblegum for Vim (dark + light, follows 'background'; "bubblegum", "shhhed" or
" "milo" family from ~/.local/state/bubblegum/family).
" Palettes mirror nvim/neovim-bubblegum/lua/bubblegum/palette.lua.

highlight clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'bubblegum'
set termguicolors

function! s:ReadFamily() abort
  let l:f = expand('~/.local/state/bubblegum/family')
  let l:v = filereadable(l:f) ? get(readfile(l:f, '', 1), 0, '') : ''
  return index(['shhhed', 'milo', 'sway', 'apathy'], trim(l:v)) >= 0 ? trim(l:v) : 'bubblegum'
endfunction
let s:family = s:ReadFamily()
let g:bubblegum_family = s:family

if s:family ==# 'shhhed' && &background ==# 'light'
  let s:p = {
    \ 'bg': '#fbfdff', 'bg_dark': '#eaf1f7', 'bg_alt': '#f4f8fc', 'bg_float': '#f1f6fb',
    \ 'bg_visual': '#d7e1eb', 'bg_search': '#c7dcd1', 'border': '#e1eaf3', 'guide': '#e4edf6',
    \ 'fg': '#1e1a14', 'text': '#1e1a14', 'variable': '#2d2821', 'comment': '#877f73',
    \ 'line_nr': '#a4a4ab', 'line_nr_active': '#62626a', 'punct': '#7f7970',
    \ 'pink': '#2a7848', 'func': '#0050d8', 'blue': '#79658d', 'cyan': '#1e6838', 'purple': '#008cb4',
    \ 'green': '#547559', 'string': '#a85b01', 'constant': '#c42840', 'number': '#c82868',
    \ 'red': '#b84e60', 'orange': '#9c7c00', 'teal': '#236292',
    \ 'diff_add': '#deeae5', 'diff_delete': '#ece3e6', 'diff_change': '#eeebdb',
    \ 'diff_text': '#e2dbbd', 'error_bg': '#f2e4e9', 'warn_bg': '#ece8d6'}
elseif s:family ==# 'milo' && &background ==# 'light'
  let s:p = {
    \ 'bg': '#f6f6f6', 'bg_dark': '#efefef', 'bg_alt': '#f0f0f0', 'bg_float': '#ececec',
    \ 'bg_visual': '#d8d9db', 'bg_search': '#dbd5c5', 'border': '#e1e1e1', 'guide': '#e6e6e6',
    \ 'fg': '#3c3d3f', 'text': '#45474a', 'variable': '#45474a', 'comment': '#707881',
    \ 'line_nr': '#8f96a2', 'line_nr_active': '#56595d', 'punct': '#5f646a',
    \ 'pink': '#24726c', 'func': '#2d6ba0', 'blue': '#bb4c78', 'cyan': '#7c5a18', 'purple': '#207169',
    \ 'green': '#2d6c3c', 'string': '#336c3f', 'constant': '#9f5d1d', 'number': '#9f5d1d',
    \ 'red': '#c84646', 'orange': '#7d5f18', 'teal': '#356c9e',
    \ 'diff_add': '#dae3dc', 'diff_delete': '#f1dcdc', 'diff_change': '#dee5ec',
    \ 'diff_text': '#c1d2e0', 'error_bg': '#efdada', 'warn_bg': '#e5e1d7'}
elseif s:family ==# 'milo'
  let s:p = {
    \ 'bg': '#242424', 'bg_dark': '#2a2a2a', 'bg_alt': '#292929', 'bg_float': '#2d2d2d',
    \ 'bg_visual': '#3a3c3f', 'bg_search': '#4c4535', 'border': '#363636', 'guide': '#323232',
    \ 'fg': '#d6dae0', 'text': '#c5cad2', 'variable': '#c5cad2', 'comment': '#828b95',
    \ 'line_nr': '#676c74', 'line_nr_active': '#aab0b8', 'punct': '#9aa2ab',
    \ 'pink': '#79c6c0', 'func': '#89bde9', 'blue': '#d992ae', 'cyan': '#e2be78', 'purple': '#76c9c1',
    \ 'green': '#8fd39f', 'string': '#95d0a1', 'constant': '#e0a368', 'number': '#e0a368',
    \ 'red': '#d88989', 'orange': '#d9ba73', 'teal': '#8ebbe4',
    \ 'diff_add': '#333c35', 'diff_delete': '#3e3131', 'diff_change': '#30363c',
    \ 'diff_text': '#3d4c57', 'error_bg': '#413434', 'warn_bg': '#3d392f'}
elseif s:family ==# 'sway' && &background ==# 'light'
  let s:p = {
    \ 'bg': '#f5f5f5', 'bg_dark': '#e5e9f0', 'bg_alt': '#e5e9f0', 'bg_float': '#d8dee9',
    \ 'bg_visual': '#c5ccd8', 'bg_search': '#f1e4b8', 'border': '#c5ccd8', 'guide': '#c5ccd8',
    \ 'fg': '#2e3440', 'text': '#2e3440', 'variable': '#4c566a', 'comment': '#7b88a0',
    \ 'line_nr': '#7b88a0', 'line_nr_active': '#2e3440', 'punct': '#4c566a',
    \ 'pink': '#2d6078', 'func': '#16a085', 'blue': '#2d6078', 'cyan': '#16a085', 'purple': '#8e44ad',
    \ 'green': '#27ae60', 'string': '#27ae60', 'constant': '#d68910', 'number': '#d68910',
    \ 'red': '#c0392b', 'orange': '#d68910', 'teal': '#16a085',
    \ 'diff_add': '#d8eedf', 'diff_delete': '#f8d7da', 'diff_change': '#f5edcf',
    \ 'diff_text': '#f1e4b8', 'error_bg': '#f8d7da', 'warn_bg': '#f5edcf'}
elseif s:family ==# 'sway'
  let s:p = {
    \ 'bg': '#2b303b', 'bg_dark': '#252a33', 'bg_alt': '#3b4252', 'bg_float': '#3b4252',
    \ 'bg_visual': '#64727d', 'bg_search': '#5b4b2f', 'border': '#64727d', 'guide': '#64727d',
    \ 'fg': '#ffffff', 'text': '#ffffff', 'variable': '#d8dee9', 'comment': '#a0a8b8',
    \ 'line_nr': '#a0a8b8', 'line_nr_active': '#ffffff', 'punct': '#d8dee9',
    \ 'pink': '#88c0d0', 'func': '#1abc9c', 'blue': '#88c0d0', 'cyan': '#1abc9c', 'purple': '#9b59b6',
    \ 'green': '#2ecc71', 'string': '#2ecc71', 'constant': '#f1c40f', 'number': '#f1c40f',
    \ 'red': '#eb4d4b', 'orange': '#f1c40f', 'teal': '#1abc9c',
    \ 'diff_add': '#304b3d', 'diff_delete': '#4c2b2b', 'diff_change': '#4a4430',
    \ 'diff_text': '#5b4b2f', 'error_bg': '#4c2b2b', 'warn_bg': '#4a4430'}
elseif s:family ==# 'apathy' && &background ==# 'light'
  let s:p = {
    \ 'bg': '#eef7f5', 'bg_dark': '#dcece8', 'bg_alt': '#dcece8', 'bg_float': '#c9e0db',
    \ 'bg_visual': '#a7cec8', 'bg_search': '#c7c9e6', 'border': '#a7cec8', 'guide': '#a7cec8',
    \ 'fg': '#163b35', 'text': '#163b35', 'variable': '#35635b', 'comment': '#527d75',
    \ 'line_nr': '#527d75', 'line_nr_active': '#163b35', 'punct': '#35635b',
    \ 'pink': '#2d766b', 'func': '#3c7431', 'blue': '#2d6078', 'cyan': '#3c7431', 'purple': '#6f3278',
    \ 'green': '#3c7431', 'string': '#3c7431', 'constant': '#756a2d', 'number': '#756a2d',
    \ 'red': '#7d3040', 'orange': '#756a2d', 'teal': '#2d766b',
    \ 'diff_add': '#d5eadf', 'diff_delete': '#f2dce1', 'diff_change': '#e7e7c9',
    \ 'diff_text': '#c7c9e6', 'error_bg': '#f2dce1', 'warn_bg': '#e7e7c9'}
elseif s:family ==# 'apathy'
  let s:p = {
    \ 'bg': '#031a16', 'bg_dark': '#02120f', 'bg_alt': '#0b342d', 'bg_float': '#0b342d',
    \ 'bg_visual': '#184e45', 'bg_search': '#3e4c96', 'border': '#2b685e', 'guide': '#2b685e',
    \ 'fg': '#d2e7e4', 'text': '#d2e7e4', 'variable': '#a7cec8', 'comment': '#5f9c92',
    \ 'line_nr': '#5f9c92', 'line_nr_active': '#a7cec8', 'punct': '#81b5ac',
    \ 'pink': '#3e9688', 'func': '#3e965b', 'blue': '#3e7996', 'cyan': '#3e965b', 'purple': '#883e96',
    \ 'green': '#4c963e', 'string': '#4c963e', 'constant': '#96883e', 'number': '#96883e',
    \ 'red': '#963e4c', 'orange': '#96883e', 'teal': '#3e9688',
    \ 'diff_add': '#173b32', 'diff_delete': '#321d24', 'diff_change': '#30351f',
    \ 'diff_text': '#3e4c96', 'error_bg': '#321d24', 'warn_bg': '#30351f'}
elseif s:family ==# 'shhhed'
  let s:p = {
    \ 'bg': '#1e1e22', 'bg_dark': '#17171a', 'bg_alt': '#232328', 'bg_float': '#26262b',
    \ 'bg_visual': '#38383d', 'bg_search': '#415048', 'border': '#2a2a2f', 'guide': '#27272c',
    \ 'fg': '#dadadf', 'text': '#cbcbcf', 'variable': '#b8b8bc', 'comment': '#797981',
    \ 'line_nr': '#4d4d52', 'line_nr_active': '#9e9ea4', 'punct': '#74747a',
    \ 'pink': '#6ca880', 'func': '#729bcf', 'blue': '#918699', 'cyan': '#8bc37b', 'purple': '#60b1b1',
    \ 'green': '#7f8e7f', 'string': '#c48d2f', 'constant': '#c09090', 'number': '#ca8489',
    \ 'red': '#cc7078', 'orange': '#c8a050', 'teal': '#6088b0',
    \ 'diff_add': '#2e3a35', 'diff_delete': '#3b2f32', 'diff_change': '#393329',
    \ 'diff_text': '#4e422f', 'error_bg': '#412e33', 'warn_bg': '#3d352a'}
elseif &background ==# 'light'
  let s:p = {
    \ 'bg': '#f5f5f5', 'bg_dark': '#e0e0e0', 'bg_alt': '#ececec', 'bg_float': '#ececec',
    \ 'bg_visual': '#d5d5d5', 'bg_search': '#f0dcb5', 'border': '#c8c8c8', 'guide': '#d5d5d5',
    \ 'fg': '#2a2a2a', 'text': '#2a2a2a', 'variable': '#4a4a4a', 'comment': '#888888',
    \ 'line_nr': '#999999', 'line_nr_active': '#2a2a2a', 'punct': '#707070',
    \ 'pink': '#b060a0', 'func': '#b060a0', 'blue': '#006ca8', 'cyan': '#0088cc', 'purple': '#5f5fa0',
    \ 'green': '#4f7f2f', 'string': '#75702a', 'constant': '#7a7a00', 'number': '#a66a00',
    \ 'red': '#c0504d', 'orange': '#b07a30', 'teal': '#2a8a8a',
    \ 'diff_add': '#dcefd0', 'diff_delete': '#f3d4d4', 'diff_change': '#f0ebc8',
    \ 'diff_text': '#e6dfa0', 'error_bg': '#f3d4d4', 'warn_bg': '#f3e3c4'}
else
  let s:p = {
    \ 'bg': '#303030', 'bg_dark': '#2a2a2a', 'bg_alt': '#3a3a3a', 'bg_float': '#252525',
    \ 'bg_visual': '#454545', 'bg_search': '#4f3f30', 'border': '#454545', 'guide': '#454545',
    \ 'fg': '#d7d7d7', 'text': '#a7a7a7', 'variable': '#afafaf', 'comment': '#808080',
    \ 'line_nr': '#808080', 'line_nr_active': '#e2e2e2', 'punct': '#878787',
    \ 'pink': '#d7afd7', 'func': '#d7afd7', 'blue': '#87afd7', 'cyan': '#87d7ff', 'purple': '#afafd7',
    \ 'green': '#afd787', 'string': '#d7d7a7', 'constant': '#d7d787', 'number': '#d7af5f',
    \ 'red': '#d78787', 'orange': '#d7af87', 'teal': '#7fc5c5',
    \ 'diff_add': '#2a3a2a', 'diff_delete': '#402020', 'diff_change': '#3a3a2a',
    \ 'diff_text': '#4a4a2a', 'error_bg': '#402020', 'warn_bg': '#4f3f30'}
endif

" H(group, fg, bg, attrs)  -- fg/bg are palette keys or 'NONE'
function! s:H(group, fg, bg, attr) abort
  let l:fg = a:fg ==# 'NONE' ? 'NONE' : s:p[a:fg]
  let l:bg = a:bg ==# 'NONE' ? 'NONE' : s:p[a:bg]
  execute 'highlight' a:group 'guifg=' . l:fg 'guibg=' . l:bg 'gui=' . a:attr 'cterm=' . a:attr
endfunction

" Editor UI
call s:H('Normal',       'text',    'bg',       'NONE')
call s:H('NormalFloat',  'fg',      'bg_float', 'NONE')
call s:H('Cursor',       'bg',      'cyan',     'NONE')
call s:H('CursorLine',   'NONE',    'bg_alt',   'NONE')
call s:H('CursorColumn', 'NONE',    'bg_alt',   'NONE')
call s:H('ColorColumn',  'NONE',    'bg_alt',   'NONE')
call s:H('LineNr',       'line_nr', 'bg',       'NONE')
call s:H('CursorLineNr', 'line_nr_active', 'bg_alt', 'bold')
call s:H('SignColumn',   'line_nr', 'bg',       'NONE')
call s:H('FoldColumn',   'comment', 'bg',       'NONE')
call s:H('Folded',       'comment', 'bg_alt',   'NONE')
call s:H('EndOfBuffer',  'bg',      'bg',       'NONE')
call s:H('VertSplit',    'border',  'bg',       'NONE')
call s:H('Visual',       'NONE',    'bg_visual','NONE')
call s:H('VisualNOS',    'NONE',    'bg_visual','NONE')
call s:H('Search',       'fg',      'bg_search','NONE')
call s:H('IncSearch',    'bg',      'pink',     'NONE')
call s:H('MatchParen',   'pink',    'NONE',     'bold,underline')
call s:H('NonText',      'guide',   'NONE',     'NONE')
call s:H('Whitespace',   'guide',   'NONE',     'NONE')
call s:H('SpecialKey',   'guide',   'NONE',     'NONE')
call s:H('Conceal',      'comment', 'NONE',     'NONE')
call s:H('Directory',    'cyan',    'NONE',     'NONE')
call s:H('Title',        'pink',    'NONE',     'bold')
call s:H('QuickFixLine', 'NONE',    'bg_visual','NONE')
call s:H('WildMenu',     'bg',      'pink',     'NONE')

" Popup menu
call s:H('Pmenu',        'text',    'bg_float', 'NONE')
call s:H('PmenuSel',     'bg',      'pink',     'NONE')
call s:H('PmenuSbar',    'NONE',    'bg_alt',   'NONE')
call s:H('PmenuThumb',   'NONE',    'comment',  'NONE')

" Statusline / tabline
call s:H('StatusLine',   'fg',      'bg_dark',  'NONE')
call s:H('StatusLineNC', 'comment', 'bg_dark',  'NONE')
call s:H('TabLine',      'comment', 'bg',       'NONE')
call s:H('TabLineFill',  'NONE',    'bg_dark',  'NONE')
call s:H('TabLineSel',   'fg',      'bg_alt',   'bold')

" Messages
call s:H('ErrorMsg',     'red',     'NONE',     'bold')
call s:H('WarningMsg',   'orange',  'NONE',     'NONE')
call s:H('ModeMsg',      'fg',      'NONE',     'bold')
call s:H('MoreMsg',      'green',   'NONE',     'NONE')
call s:H('Question',     'cyan',    'NONE',     'NONE')

" Diff
call s:H('DiffAdd',      'NONE',    'diff_add',    'NONE')
call s:H('DiffDelete',   'red',     'diff_delete', 'NONE')
call s:H('DiffChange',   'NONE',    'diff_change', 'NONE')
call s:H('DiffText',     'NONE',    'diff_text',   'NONE')

" Spell
execute 'highlight SpellBad   guisp=' . s:p.red    . ' gui=undercurl cterm=underline guifg=NONE guibg=NONE'
execute 'highlight SpellCap   guisp=' . s:p.orange . ' gui=undercurl cterm=underline guifg=NONE guibg=NONE'
execute 'highlight SpellLocal guisp=' . s:p.teal   . ' gui=undercurl cterm=underline guifg=NONE guibg=NONE'
execute 'highlight SpellRare  guisp=' . s:p.purple . ' gui=undercurl cterm=underline guifg=NONE guibg=NONE'

" Syntax
call s:H('Comment',      'comment', 'NONE', 'italic')
call s:H('Constant',     'constant','NONE', 'NONE')
call s:H('String',       'string',  'NONE', 'NONE')
call s:H('Character',    'string',  'NONE', 'NONE')
call s:H('Number',       'number',  'NONE', 'NONE')
call s:H('Float',        'number',  'NONE', 'NONE')
call s:H('Boolean',      'constant','NONE', 'NONE')
call s:H('Identifier',   'variable','NONE', 'NONE')
call s:H('Function',     'func',    'NONE', 'NONE')
call s:H('Statement',    'blue',    'NONE', 'NONE')
call s:H('Conditional',  'blue',    'NONE', 'NONE')
call s:H('Repeat',       'blue',    'NONE', 'NONE')
call s:H('Label',        'blue',    'NONE', 'NONE')
call s:H('Operator',     'blue',    'NONE', 'NONE')
call s:H('Keyword',      'blue',    'NONE', 'NONE')
call s:H('Exception',    'blue',    'NONE', 'NONE')
call s:H('PreProc',      'green',   'NONE', 'NONE')
call s:H('Include',      'green',   'NONE', 'NONE')
call s:H('Define',       'green',   'NONE', 'NONE')
call s:H('Macro',        'green',   'NONE', 'NONE')
call s:H('PreCondit',    'green',   'NONE', 'NONE')
call s:H('Type',         'purple',  'NONE', 'NONE')
call s:H('StorageClass', 'blue',    'NONE', 'NONE')
call s:H('Structure',    'purple',  'NONE', 'NONE')
call s:H('Typedef',      'purple',  'NONE', 'NONE')
call s:H('Special',      'red',     'NONE', 'NONE')
call s:H('SpecialChar',  'red',     'NONE', 'NONE')
call s:H('Tag',          'pink',    'NONE', 'NONE')
call s:H('Delimiter',    'punct',   'NONE', 'NONE')
call s:H('SpecialComment','comment','NONE', 'bold')
call s:H('Debug',        'red',     'NONE', 'NONE')
call s:H('Underlined',   'cyan',    'NONE', 'underline')
call s:H('Ignore',       'comment', 'NONE', 'NONE')
call s:H('Error',        'red',     'error_bg', 'NONE')
call s:H('Todo',         'bg',      'orange',   'bold')

" Python legacy syntax: 'self' and decorators
highlight link pythonSelf Constant
highlight link pythonDecorator PreProc
highlight link pythonDecoratorName PreProc

" Terminal (:terminal) palette
if s:family ==# 'shhhed' && &background ==# 'light'
  let g:terminal_ansi_colors = ['#1e1a14', '#b84e60', '#2a7848', '#9c7c00', '#0050d8', '#604f73', '#006c83', '#6e685f',
        \ '#797983', '#c06068', '#3a8a55', '#b69000', '#2868e0', '#855290', '#007783', '#645c50']
elseif s:family ==# 'milo' && &background ==# 'light'
  let g:terminal_ansi_colors = ['#3c3d3f', '#c84646', '#396c44', '#7d5f18', '#356c9e', '#7f5ea3', '#24726c', '#666a72',
        \ '#6a7079', '#b54d4d', '#386241', '#6d5720', '#366388', '#705689', '#296761', '#474c53']
elseif s:family ==# 'milo'
  let g:terminal_ansi_colors = ['#151515', '#d88989', '#9acda5', '#d9ba73', '#8ebbe4', '#bda7d5', '#79c6c0', '#d6dae0',
        \ '#686e76', '#e39b9b', '#aad9b4', '#e5ca88', '#9dc9ed', '#ceb9e2', '#8dd4ce', '#ffffff']
elseif s:family ==# 'sway' && &background ==# 'light'
  let g:terminal_ansi_colors = ['#2e3440', '#c0392b', '#27ae60', '#d68910', '#2d6078', '#8e44ad', '#16a085', '#4c566a',
        \ '#7b88a0', '#c0392b', '#27ae60', '#d68910', '#2d6078', '#8e44ad', '#16a085', '#2e3440']
elseif s:family ==# 'sway'
  let g:terminal_ansi_colors = ['#2b303b', '#eb4d4b', '#2ecc71', '#f1c40f', '#88c0d0', '#9b59b6', '#1abc9c', '#d8dee9',
        \ '#64727d', '#eb4d4b', '#2ecc71', '#f1c40f', '#88c0d0', '#9b59b6', '#1abc9c', '#ffffff']
elseif s:family ==# 'apathy' && &background ==# 'light'
  let g:terminal_ansi_colors = ['#163b35', '#7d3040', '#6f3278', '#756a2d', '#2d6078', '#78313e', '#3c7431', '#35635b',
        \ '#527d75', '#7d3040', '#6f3278', '#756a2d', '#2d6078', '#78313e', '#3c7431', '#163b35']
elseif s:family ==# 'apathy'
  let g:terminal_ansi_colors = ['#031a16', '#3e9688', '#883e96', '#96883e', '#3e7996', '#963e4c', '#4c963e', '#81b5ac',
        \ '#2b685e', '#3e9688', '#883e96', '#96883e', '#3e7996', '#963e4c', '#4c963e', '#d2e7e4']
elseif s:family ==# 'shhhed'
  let g:terminal_ansi_colors = ['#27272c', '#c97279', '#7db277', '#c8a050', '#729bcf', '#a088ac', '#60b1b1', '#c8c8cc',
        \ '#49494e', '#e08088', '#88c880', '#d8b068', '#90bce0', '#b898d8', '#80d0cc', '#dadadf']
elseif &background ==# 'light'
  let g:terminal_ansi_colors = ['#2a2a2a', '#c0504d', '#4f7f2f', '#75702a', '#006ca8', '#b060a0', '#0088cc', '#d5d5d5',
        \ '#666666', '#cc3333', '#5f8f3f', '#8a8230', '#0088cc', '#c070b0', '#2a8a8a', '#f5f5f5']
else
  let g:terminal_ansi_colors = ['#303030', '#d78787', '#afd787', '#d7d787', '#87afd7', '#d7afd7', '#87d7ff', '#d7d7d7',
        \ '#808080', '#ff5555', '#55ff55', '#ffff55', '#5555ff', '#ff55ff', '#55ffff', '#ffffff']
endif
