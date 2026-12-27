" autoload/pairpressure.vim - map the keys in the buffers where it works
" License: MIT (see LICENSE)
"
" What a key inserts is in pairpressure/pairs.vim and pairpressure/tags.vim.

let s:save_cpo = &cpo
set cpo&vim

let s:data_types = ['json', 'jsonc', 'json5', 'jsonl', 'yaml', 'toml', 'dosini', 'cfg',
      \ 'editorconfig', 'jproperties', 'dotenv']
let s:tag_types = ['xml', 'svg', 'html', 'xhtml', 'xslt', 'xsd', 'vue', 'svelte', 'astro',
      \ 'handlebars', 'mustache', 'twig', 'jinja', 'ejs', 'blade', 'razor', 'aspx', 'velocity',
      \ 'freemarker']

" The default of g:pairpressure_filetypes.
function! pairpressure#filetypes() abort
  return s:data_types + s:tag_types
endfunction

function! s:opt(name, default) abort
  let value = get(g:, 'pairpressure_' . a:name, a:default)
  return type(value) == type(a:default) ? value : a:default
endfunction

" Does it work in the current buffer? :PairPressure decides first.
function! s:wanted() abort
  if exists('b:pairpressure_enabled')
    return b:pairpressure_enabled
  endif
  let types = s:opt('filetypes', pairpressure#filetypes())
  return s:opt('enabled', 1) && &filetype !=# '' && &buftype ==# ''
        \ && (index(types, &filetype) >= 0 || index(types, '*') >= 0)
endfunction

" The mappings go through CTRL-R =, not <expr>: CTRL-R makes Vim insert
" the characters typed just before (fast typing, a paste) before it looks at
" the line, so the function sees the text as it really is.
function! s:map(lhs, rhs) abort
  " A mapping of the user or of another plugin stays.
  if maparg(a:lhs, 'i') ==# ''
    execute 'inoremap <buffer> <silent>' a:lhs '<C-r>=' . a:rhs . '<CR>'
    call add(b:pairpressure_maps, a:lhs)
  endif
endfunction

function! s:unmap() abort
  for lhs in get(b:, 'pairpressure_maps', [])
    if maparg(lhs, 'i') =~# 'pairpressure#'
      execute 'silent! iunmap <buffer>' lhs
    endif
  endfor
  let b:pairpressure_maps = []
  let b:pairpressure_tags_on = 0
endfunction

" Map the keys in the current buffer, or take them back.
function! pairpressure#setup() abort
  call s:unmap()
  if !s:wanted()
    return
  endif
  if s:opt('brackets', 1)
    call s:map('{', 'pairpressure#pairs#open("{", "}")')
    call s:map('[', 'pairpressure#pairs#open("[", "]")')
    call s:map('(', 'pairpressure#pairs#open("(", ")")')
    call s:map('}', 'pairpressure#pairs#close("}")')
    call s:map(']', 'pairpressure#pairs#close("]")')
    call s:map(')', 'pairpressure#pairs#close(")")')
    call s:map('"', 'pairpressure#pairs#quote(''"'')')
    call s:map("'", 'pairpressure#pairs#quote("''")')
    call s:map('<BS>', 'pairpressure#pairs#bs()')
  endif
  let b:pairpressure_tags_on = s:opt('tags', 1) && index(s:tag_types, &filetype) >= 0
  if b:pairpressure_tags_on
    call s:map('>', 'pairpressure#tags#gt()')
    call s:map('/', 'pairpressure#tags#slash()')
  endif
  if !empty(b:pairpressure_maps) && maparg('<CR>', 'i') ==# ''
    execute 'inoremap <buffer> <silent> <expr> <CR>'
          \ 'pumvisible() ? "\<C-y>" : "\<C-r>=pairpressure#pairs#cr()\<CR>"'
    call add(b:pairpressure_maps, '<CR>')
  endif
endfunction

" :PairPressure - on or off in the current buffer, whatever its file type.
function! pairpressure#toggle() abort
  let b:pairpressure_enabled = empty(get(b:, 'pairpressure_maps', []))
  call pairpressure#setup()
  echo 'PairPressure: ' . (empty(b:pairpressure_maps) ? 'off' : 'on') . ' in this buffer'
endfunction

" Apply the options again in every buffer: mappings belong to the buffers.
function! pairpressure#refresh(...) abort
  let current = bufnr('%')
  let view = winsaveview()
  let hidden = &hidden
  set hidden
  try
    for buffer in filter(range(1, bufnr('$')), 'bufloaded(v:val) && getbufvar(v:val, "&filetype") !=# ""')
      execute 'noautocmd silent keepalt keepjumps buffer' buffer
      call pairpressure#setup()
    endfor
  finally
    execute 'noautocmd silent keepalt keepjumps buffer' current
    call winrestview(view)
    let &hidden = hidden
  endtry
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
