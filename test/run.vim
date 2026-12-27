" Run the tests from the root of the repository:
"
"   test/run.sh [path/to/vim]
"
" The exit code is 0 when every test passes.

set nocompatible t_Co=256 hidden noswapfile
let s:root = expand('<sfile>:p:h:h')
execute 'set runtimepath^=' . fnameescape(s:root)
filetype plugin indent on
syntax on
runtime plugin/pairpressure.vim

let s:results = []

" A new buffer of file type {ft} with {lines}.
function! s:buffer(ft, lines) abort
  enew!
  call setline(1, a:lines)
  execute 'setfiletype' a:ft
endfunction

function! s:type(ft, keys) abort
  enew!
  execute 'setfiletype' a:ft
  call feedkeys('i' . a:keys . "\<Esc>", 'xt')
  return getline(1, '$')
endfunction

function! Test_pairs() abort
  call assert_equal(['{"a": [1, 2], "b": "x"}'], s:type('json', '{"a": [1, 2], "b": "x"}'))
  call assert_equal(['{', "\t\"k\": 1", '}'], s:type('json', "{\<CR>\"k\": 1"))
  call assert_equal([''], s:type('json', "{\<BS>"))
  call assert_equal(['["x"]'], s:type('json', '["x"]'))
  call assert_equal(['a: don''t'], s:type('yaml', 'a: don''t'))
  call assert_equal(['key = (word)'], s:type('toml', 'key = (word'))
  " Not before a word.
  enew!
  setfiletype json
  call setline(1, 'word')
  call feedkeys("0i(\<Esc>", 'xt')
  call assert_equal('(word', getline(1))
endfunction

function! Test_tags() abort
  call assert_equal(['<root a="1"></root>'], s:type('xml', '<root a="1">'))
  call assert_equal(['<root>', "\t<item/>", '</root>'], s:type('xml', "<root>\<CR><item/>"))
  call assert_equal(['<a><b>t</b></a>'], s:type('xml', '<a><b>t</'))
  call assert_equal(['<p>Hi<br>there</p>'], s:type('html', '<p>Hi<br>there</'))
  call assert_equal(['<script>if (a<b && c>d) {}</script>'],
          \ s:type('html', '<script>if (a<b && c>d) {'))
  call assert_equal(['<a x=">"'], s:type('xml', '<a x=">'))
  call assert_equal(['<!-- <b> -->'], s:type('xml', '<!-- <b> -->'))
  " "</" completes the innermost open tag, over several lines.
  call s:buffer('xml', ['<root>', '  <list>', '    <item>x</item>', '  '])
  setlocal shiftwidth=2 expandtab
  call feedkeys("GA</\<Esc>", 'xt')
  call assert_equal('  </list>', getline(4))
  call setline(4, '      ')
  call feedkeys("GA</\<Esc>", 'xt')
  call assert_equal('  </list>', getline(4))
  " The templates are HTML: their tags close too.
  call assert_equal(['<p>Hi<br>{{ name }}</p>'], s:type('vue', '<p>Hi<br>{{ name }}</'))
  call assert_equal(['<li class="{{c}}"></li>'], s:type('handlebars', '<li class="{{c}}">'))
  " An existing closing tag is not doubled.
  call s:buffer('html', ['<b></b>'])
  call feedkeys("03li</\<Esc>", 'xt')
  call assert_equal('<b></b>', getline(1))
endfunction

function! Test_toggle() abort
  call s:type('json', '')
  PairPressure
  call assert_equal([], b:pairpressure_maps)
  call feedkeys("i{\<Esc>", 'xt')
  call assert_equal('{', getline(1))
  PairPressure
  call assert_true(len(b:pairpressure_maps) > 0)
  " In a file type that is not in the list.
  call assert_equal(['f(x'], s:type('c', 'f(x'))
  PairPressure
  call assert_equal('f(x', getline(1))
  call feedkeys("cc(x\<Esc>", 'xt')
  call assert_equal('(x)', getline(1))
endfunction

function! Test_options() abort
  " Only the tags, then nothing.
  let g:pairpressure_brackets = 0
  call assert_equal(['{<a></a>'], s:type('xml', '{<a>'))
  let g:pairpressure_tags = 0
  call assert_equal(['<a>'], s:type('xml', '<a>'))
  unlet g:pairpressure_brackets g:pairpressure_tags
  " Every file type, but not the windows of tools.
  let g:pairpressure_filetypes = ['*']
  call assert_equal(['f(x)'], s:type('c', 'f(x'))
  enew!
  setlocal buftype=nofile
  setfiletype qf
  call assert_equal([], b:pairpressure_maps)
  unlet g:pairpressure_filetypes
  " A change applies to the open buffers, and the current one stays.
  call s:buffer('json', [''])
  let json = bufnr('%')
  call s:buffer('yaml', [''])
  let yaml = bufnr('%')
  let g:pairpressure_enabled = 0
  call pairpressure#refresh()
  call assert_equal([yaml, [], []],
        \ [bufnr('%'), getbufvar(json, 'pairpressure_maps'), b:pairpressure_maps])
  unlet g:pairpressure_enabled
  call pairpressure#refresh()
  call assert_true(len(getbufvar(json, 'pairpressure_maps')) > 0)
endfunction

" The mappings of the user stay, when it is turned off too.
function! Test_mappings() abort
  inoremap ( <lt>mine>
  call assert_equal(['<mine>[]'], s:type('json', '(['))
  PairPressure
  call assert_equal('<mine>', maparg('(', 'i'))
  iunmap (
endfunction

function! Test_from_coolor() abort
  let g:coolor_pairs = 0
  unlet g:loaded_pairpressure
  runtime plugin/pairpressure.vim
  call assert_equal(0, g:pairpressure_brackets)
  unlet g:coolor_pairs g:pairpressure_brackets
endfunction

function! Test_tuner() abort
  let help = join(readfile(s:root . '/doc/pairpressure.txt'), "\n")
  for option in g:tuner_registry['vim-pair-pressure'].options
    call assert_equal('pairpressure#refresh', option.on_change)
    call assert_match('\*g:' . option.name . '\*', help)
  endfor
endfunction

" The French texts: README.fr.md, the help (same tags as in English), and the
" descriptions of the options shown by vim-tuner.
function! Test_french() abort
  let tags = {}
  for ext in ['txt', 'frx']
    let tags[ext] = []
    let file = glob(s:root . '/doc/*.' . ext)
    for line in readfile(file)
      call assert_true(strdisplaywidth(line) <= 80, file . ': ' . line)
      call assert_notmatch('[^\x01-\x7e]', line, file)
      call substitute(line, '\%(^\|\s\)\*\zs[^* \t|]\+\ze\*\%(\s\|$\)', '\=add(tags[ext], submatch(0))', 'g')
    endfor
  endfor
  call assert_equal(uniq(sort(tags.txt)), uniq(sort(tags.frx)))
  call assert_true(filereadable(s:root . '/README.fr.md'))
  for spec in values(get(g:, 'tuner_registry', {}))
    for item in [spec] + get(spec, 'options', [])
      call assert_true(get(item, 'description_fr', '') !=# '', string(item))
      call assert_notmatch('[^\x01-\x7e]', get(item, 'description_fr', ''))
    endfor
  endfor
endfunction

function! Test_ascii() abort
  for file in split(glob(s:root . '/{plugin,autoload,autoload/pairpressure,doc,test}/*.{vim,txt,sh}'), "\n")
        \ + [s:root . '/README.md']
    call assert_equal([], filter(readfile(file), 'v:val =~# "[^\\x01-\\x7e]"'), file)
  endfor
endfunction

let s:failed = 0
for s:name in ['Test_pairs', 'Test_tags', 'Test_toggle', 'Test_options', 'Test_mappings',
      \ 'Test_from_coolor', 'Test_tuner', 'Test_french', 'Test_ascii']
  let v:errors = []
  try
    call call(s:name, [])
  catch
    call add(v:errors, v:exception . ' @ ' . v:throwpoint)
  endtry
  if empty(v:errors)
    call add(s:results, 'ok   ' . s:name)
  else
    let s:failed += 1
    call add(s:results, 'FAIL ' . s:name)
    call extend(s:results, map(copy(v:errors), '"     " . v:val'))
  endif
endfor
call add(s:results, printf('%s -- Vim %d.%d', s:failed ? 'FAILED' : 'PASSED',
      \ v:version / 100, v:version % 100))
if $PAIRPRESSURE_TEST_OUT !=# ''
  call writefile(s:results, $PAIRPRESSURE_TEST_OUT)
endif
if s:failed
  cquit!
endif
qall!
