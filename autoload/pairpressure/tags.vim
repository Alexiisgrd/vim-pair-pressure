" autoload/pairpressure/tags.vim - close XML and HTML tags as you type
" License: MIT (see LICENSE)

let s:save_cpo = &cpo
set cpo&vim

let s:name = '[A-Za-z_:][-A-Za-z0-9._:]*'

" HTML elements that have no closing tag.
let s:void = {}
for s:t in ['area', 'base', 'br', 'col', 'embed', 'hr', 'img', 'input', 'link',
      \ 'meta', 'param', 'source', 'track', 'wbr', 'keygen', 'command']
  let s:void[s:t] = 1
endfor
unlet s:t

" HTML rules (void elements, any case, <script> and <style>): HTML and the
" templates made of HTML.
function! s:html() abort
  return &filetype =~# '^\%(x\=html\|vue\|svelte\|astro\|handlebars\|mustache\|twig\|jinja\|ejs\|blade\|razor\|aspx\|velocity\|freemarker\|php\|eruby\|jsp\|liquid\|htmldjango\)$'
endfunction

function! s:is_void(name) abort
  return s:html() && has_key(s:void, tolower(a:name))
endfunction

" 1 when the "<" at {col} of line {lnum} starts a tag: not in CSS,
" JavaScript, a comment or a string (when there is syntax to tell).
function! s:in_markup(lnum, col) abort
  if !exists('g:syntax_on') || &syntax ==# ''
    return 1
  endif
  " synstack(): synID() can give a stale item here.
  let names = map(synstack(a:lnum, a:col), 'synIDattr(v:val, "name")')
  if empty(names)
    return 1
  endif
  for name in names
    if name =~? 'comment\|cdata\|string\|value\|css\|js\|javascript\|script\|style'
          \ && name !~? 'tag'
      return 0
    endif
  endfor
  return 1
endfunction

" The text of the tag being typed: from its "<" to the cursor (on a few
" lines at most), and the position of the "<"; or ['', 0, 0].
function! s:open_tag() abort
  let lnum = line('.')
  let text = strpart(getline('.'), 0, col('.') - 1)
  let first = lnum
  while stridx(text, '<') < 0 && first > max([1, lnum - 10])
    let first -= 1
    let text = getline(first) . "\n" . text
  endwhile
  let at = strridx(text, '<')
  if at < 0
    return ['', 0, 0]
  endif
  let tag = strpart(text, at)
  " The "<" position in the buffer.
  let before = split(strpart(text, 0, at), "\n", 1)
  let l = first + len(before) - 1
  let c = strlen(before[-1]) + 1
  return [tag, l, c]
endfunction

" Typed ">": after "<name ..." add "</name>" after the cursor.
function! pairpressure#tags#gt() abort
  let [tag, lnum, col] = s:open_tag()
  let name = matchstr(tag, '^<\zs' . s:name)
  if name ==# '' || tag =~# '/$' || tag =~# '>'
        \ || len(split(tag, '"', 1)) % 2 == 0 || len(split(tag, "'", 1)) % 2 == 0
        \ || s:is_void(name) || !s:in_markup(lnum, col)
    return '>'
  endif
  let close = '</' . name . '>'
  if strpart(getline('.'), col('.') - 1, strlen(close)) ==# close
    return '>'
  endif
  return '>' . close . repeat("\<C-g>U\<Left>", strlen(close))
endfunction

" The innermost tag still open before the cursor, or ''.
function! pairpressure#tags#unclosed() abort
  let lnum = line('.')
  let first = max([1, lnum - 1000])
  let text = join(getline(first, lnum - 1), "\n")
  let text .= (lnum > 1 ? "\n" : '') . strpart(getline('.'), 0, col('.') - 1)
  let text = substitute(text, '<!--\_.\{-}-->\|<!\[CDATA\[\_.\{-}]]>\|<?\_.\{-}?>\|<!\_[^>]*>', '', 'g')
  let html = s:html()
  if html
    let text = substitute(text, '\c<\(script\|style\)\>\_[^>]*>\_.\{-}</\1\s*>', '', 'g')
  endif
  let stack = []
  let pat = '<\(/\=\)\(' . s:name . '\)\%("[^"]*"\|''[^'']*''\|[^"''>]\)*>'
  let start = 0
  while 1
    let m = matchlist(text, pat, start)
    if empty(m)
      break
    endif
    let start = matchend(text, pat, start)
    let name = m[2]
    if m[1] ==# '/'
      let key = html ? tolower(name) : name
      let i = len(stack) - 1
      while i >= 0 && (html ? tolower(stack[i]) : stack[i]) !=# key
        let i -= 1
      endwhile
      if i >= 0
        call remove(stack, i, -1)
      endif
    elseif m[0] !~# '/>$' && !s:is_void(name)
      call add(stack, name)
    endif
  endwhile
  return empty(stack) ? '' : stack[-1]
endfunction

" Typed "/": after "<", complete the closing tag of the open element.
function! pairpressure#tags#slash() abort
  let col = col('.')
  if col < 2 || getline('.')[col - 2] !=# '<' || !s:in_markup(line('.'), col - 1)
    return '/'
  endif
  let name = pairpressure#tags#unclosed()
  if name ==# ''
    return '/'
  endif
  let after = strpart(getline('.'), col - 1)
  let close = '</' . name . '>'
  if strpart(after, 0, strlen(close)) ==# close
    " "</" just before the closing tag already there: step over it.
    return "\<BS>" . repeat("\<C-g>U\<Right>", strlen(close))
  endif
  " Do not double a ">" that is already after the cursor.
  let keys = '/' . name . (after[0] ==# '>' ? '' : '>')
  " Alone on its line, the closing tag is indented again by the indent
  " script of the buffer (CTRL-F, when 'indentkeys' has "!^F").
  if getline('.')[: col - 2] =~# '^\s*<$' && (&l:indentexpr !=# '' || &l:cindent)
        \ && &l:indentkeys =~# '!^F'
    let keys .= "\<C-f>"
  endif
  return keys
endfunction

let &cpo = s:save_cpo
unlet s:save_cpo
