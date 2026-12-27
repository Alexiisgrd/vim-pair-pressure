" pairpressure.vim - brackets, quotes and tags closed as you type
" Requires: Vim 8.0 or later.
" License:  MIT (see LICENSE)

if exists('g:loaded_pairpressure') || &compatible || v:version < 800
  finish
endif
let g:loaded_pairpressure = 1

let s:save_cpo = &cpo
set cpo&vim

command! -bar PairPressure call pairpressure#toggle()
nnoremap <silent> <Plug>(pairpressure) :<C-u>PairPressure<CR>

" It was a part of vim-coolor: its settings still work.
for [s:old, s:new] in [['pairs', 'brackets'], ['tags', 'tags']]
  if exists('g:coolor_' . s:old) && !exists('g:pairpressure_' . s:new)
    let g:pairpressure_{s:new} = g:coolor_{s:old}
  endif
endfor
unlet s:old s:new

augroup pairpressure
  autocmd!
  autocmd FileType * call pairpressure#setup()
augroup END

" Options shown in vim-tuner (:Tuner). vim-tuner is not needed: this only
" fills a dictionary.
if !exists('g:tuner_registry')
  let g:tuner_registry = {}
endif
let g:tuner_registry['vim-pair-pressure'] = {
      \ 'description': 'Closes brackets, quotes and tags as you type (:PairPressure).',
      \ 'description_fr': 'Ferme les parentheses, les guillemets et les balises pendant la saisie (:PairPressure).',
      \ 'options': [
      \   {'name': 'pairpressure_enabled', 'type': 'bool', 'default': 1, 'on_change': 'pairpressure#refresh',
      \    'description': 'Close brackets, quotes and tags. :PairPressure is for one buffer.',
      \    'description_fr': 'Fermer parentheses, guillemets et balises. :PairPressure vaut pour un seul tampon.'},
      \   {'name': 'pairpressure_brackets', 'type': 'bool', 'default': 1, 'on_change': 'pairpressure#refresh',
      \    'description': 'Close ( [ { " '' as you type, step over the closing one.',
      \    'description_fr': 'Fermer ( [ { " '' pendant la saisie, passer par-dessus le caractere fermant.'},
      \   {'name': 'pairpressure_tags', 'type': 'bool', 'default': 1, 'on_change': 'pairpressure#refresh',
      \    'description': 'XML, HTML, SVG and templates: > adds the closing tag, </ completes it.',
      \    'description_fr': 'XML, HTML, SVG et modeles : > ajoute la balise fermante, </ la complete.'},
      \   {'name': 'pairpressure_filetypes', 'type': 'expr', 'default': pairpressure#filetypes(),
      \    'on_change': 'pairpressure#refresh',
      \    'description': 'The file types where it works. [''*'']: all of them, code included.',
      \    'description_fr': 'Les types de fichiers ou il marche. [''*''] : tous, le code compris.'},
      \ ]}

let &cpo = s:save_cpo
unlet s:save_cpo
