" autoload/pairpressure/pairs.vim - close brackets and quotes as you type
" License: MIT (see LICENSE)
"
" Each function returns the keys to insert (see s:map() in autoload/pairpressure.vim);
" the cursor moves with CTRL-G U, so undo and "." keep working (Vim 8.0 has
" CTRL-G U).

let s:save_cpo = &cpo
set cpo&vim

let s:right = "\<C-g>U\<Right>"
let s:left = "\<C-g>U\<Left>"

function! s:prev() abort
  return matchstr(getline('.'), '.\%' . col('.') . 'c')
endfunction

function! s:next() abort
  return matchstr(getline('.'), '\%' . col('.') . 'c.')
endfunction

" { [ ( : the closing one too, unless a word follows the cursor.
function! pairpressure#pairs#open(open, close) abort
  if s:next() =~# '\w'
    return a:open
  endif
  return a:open . a:close . s:left
endfunction

" } ] ) : step over the one after the cursor, if it is the same.
function! pairpressure#pairs#close(close) abort
  return s:next() ==# a:close ? s:right : a:close
endfunction

" " ' : a pair, or step over the closing quote. A single one after a letter
" (don't, it's) or a backslash, or before a word.
function! pairpressure#pairs#quote(q) abort
  let prev = s:prev()
  let next = s:next()
  if next ==# a:q
    return s:right
  elseif prev =~# '\w' || prev ==# '\' || prev ==# a:q || next =~# '\w'
    return a:q
  endif
  return a:q . a:q . s:left
endfunction

let s:empty = {'()': 1, '[]': 1, '{}': 1, '""': 1, "''": 1}

" <BS> between an empty pair deletes both.
function! pairpressure#pairs#bs() abort
  return has_key(s:empty, s:prev() . s:next()) ? "\<BS>\<Del>" : "\<BS>"
endfunction

" <CR> between { } [ ] ( ) or <tag></tag>: the closing one on its own line,
" the cursor on an indented line between them.
function! pairpressure#pairs#cr() abort
  let pair = s:prev() . s:next()
  if pair ==# '{}' || pair ==# '[]' || pair ==# '()'
        \ || (get(b:, 'pairpressure_tags_on', 0) && s:prev() ==# '>'
        \     && strpart(getline('.'), col('.') - 1) =~# '^</')
    return "\<CR>\<Esc>O"
  endif
  return "\<CR>"
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
