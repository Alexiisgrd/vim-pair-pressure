# vim-pair-pressure

English | [French](README.fr.md)

**Brackets, quotes and tags closed as you type**, in JSON, YAML, TOML, XML,
HTML, templates, or everywhere. For every Vim from 8.0 on.

![brackets and tags](assets/demo.gif)

- **Brackets and quotes**: `(` `[` `{` `"` `'` insert the pair, the closing one
  is stepped over, and `<CR>` between `{}` opens an indented line. An apostrophe
  stays an apostrophe.
- **Tags** in XML, HTML, SVG and the HTML templates (Vue, Jinja,
  Handlebars...): `<item>` adds `</item>`, and `</` completes the closing tag of
  the open element. Not after `<br>`, in a comment or in JavaScript.
- **Undo and `.` work** as usual.
- **Your mappings stay**: a key that you mapped yourself is left alone.
- **Works with [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)** for the
  options. It is not needed.
- Tested on Vim 8.0.0000 and on Vim 9.

## Screenshots

On Vim 8.0.0000, without any other plugin:

![Vim 8.0](assets/vim80.png)

The options in vim-tuner:

![tuner](assets/tuner.png)

## Installation

The repository follows the standard plugin layout, so any method works.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-pair-pressure.git
```

Then run `:Helptags` once to build the help tags.

### Vim 8 native packages

No plugin manager needed (see `:help packages`):

```sh
mkdir -p ~/.vim/pack/plugins/start
cd ~/.vim/pack/plugins/start
git clone https://github.com/Alexiisgrd/vim-pair-pressure.git
vim -u NONE -c 'helptags vim-pair-pressure/doc' -c q
```

### [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'Alexiisgrd/vim-pair-pressure'
```

Then `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-pair-pressure'
```

Then `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-pair-pressure')
```

Then `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-pair-pressure')
```

Then `:call dein#install()`.

### Manually

Copy `plugin/`, `autoload/` and `doc/` into `~/.vim/` (or `vimfiles\` on
Windows), then run `:helptags ~/.vim/doc`.

Your vimrc needs `filetype plugin on` (most vimrc files have it already).

## Usage

Type: it is on at once.

| Key, in insert mode | Action |
| --- | --- |
| `(` `[` `{` | insert the pair (not before a word) |
| `)` `]` `}` | step over the closing character |
| `"` `'` | insert the pair, or step over the closing quote |
| `<BS>` | in an empty pair, delete both |
| `<CR>` | between `{}` `[]` `()` or `<a></a>`, open a line between them |
| `>` | XML, HTML, templates: close the tag, `<a>` becomes `<a></a>` |
| `</` | XML, HTML, templates: complete the closing tag of the open element |

`:PairPressure` turns it off, or on again, in the current buffer. It works in any
file type.

## Configuration

The defaults:

```vim
let g:pairpressure_enabled = 1
let g:pairpressure_brackets = 1      " brackets and quotes
let g:pairpressure_tags = 1          " tags of XML, HTML and templates
```

The file types where it works are those of data, XML, HTML and templates. To add
some, or to have it everywhere:

```vim
let g:pairpressure_filetypes = pairpressure#filetypes() + ['lua', 'c']
let g:pairpressure_filetypes = ['*']
```

Everything else is in `:help pairpressure`.

## Coming from vim-coolor

This was a part of [vim-coolor](https://github.com/Alexiisgrd/vim-coolor).
`g:coolor_pairs` and `g:coolor_tags` still work, and `:CoolorToggle` is
`:PairPressure`.

## Running the tests

```sh
test/run.sh                 # with the vim in your PATH
test/run.sh /path/to/vim    # with another Vim, e.g. a Vim 8.0.0000 build
```

## License

MIT, see [LICENSE](LICENSE).
