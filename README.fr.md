# vim-pair-pressure

[English](README.md) | Francais

**Parentheses, guillemets et balises fermes pendant la saisie**, en JSON, YAML,
TOML, XML, HTML, dans les modeles de pages, ou partout. Pour tous les Vim
depuis 8.0.

![parentheses et balises](assets/demo.gif)

- **Parentheses et guillemets** : `(` `[` `{` `"` `'` inserent la paire, on
  passe par-dessus le caractere fermant, et `<CR>` entre `{}` ouvre une ligne
  indentee. Une apostrophe reste une apostrophe.
- **Balises** en XML, HTML, SVG et dans les modeles HTML (Vue, Jinja,
  Handlebars...) : `<item>` ajoute `</item>`, et `</` complete la balise
  fermante de l'element ouvert. Pas apres `<br>`, dans un commentaire ou en
  JavaScript.
- **L'annulation et `.` marchent** comme d'habitude.
- **Vos raccourcis restent** : une touche que vous avez vous-meme reglee est
  laissee telle quelle.
- **Marche avec [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)** pour les
  options. Il n'est pas necessaire.
- Teste sur Vim 8.0.0000 et sur Vim 9.

## Captures d'ecran

Sur Vim 8.0.0000, sans aucun autre plugin :

![Vim 8.0](assets/vim80.png)

Les options dans vim-tuner :

![tuner](assets/tuner.png)

## Installation

Le depot suit l'organisation habituelle des plugins : toutes les methodes
conviennent.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-pair-pressure.git
```

Lancez ensuite `:Helptags` une fois pour creer les index de l'aide.

### Paquets natifs de Vim 8

Aucun gestionnaire de plugins n'est necessaire (voir `:help packages`) :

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

Puis `:PlugInstall`.

### [Vundle](https://github.com/VundleVim/Vundle.vim)

```vim
Plugin 'Alexiisgrd/vim-pair-pressure'
```

Puis `:PluginInstall`.

### [minpac](https://github.com/k-takata/minpac)

```vim
call minpac#add('Alexiisgrd/vim-pair-pressure')
```

Puis `:call minpac#update()`.

### [dein.vim](https://github.com/Shougo/dein.vim)

```vim
call dein#add('Alexiisgrd/vim-pair-pressure')
```

Puis `:call dein#install()`.

### A la main

Copiez `plugin/`, `autoload/` et `doc/` dans `~/.vim/` (ou `vimfiles\` sous
Windows), puis lancez `:helptags ~/.vim/doc`.

Votre vimrc a besoin de `filetype plugin on` (la plupart l'ont deja).

## Utilisation

Tapez : il est en marche tout de suite.

| Touche, en mode insertion | Action |
| --- | --- |
| `(` `[` `{` | insere la paire (pas devant un mot) |
| `)` `]` `}` | passe par-dessus le caractere fermant |
| `"` `'` | insere la paire, ou passe par-dessus le guillemet fermant |
| `<BS>` | dans une paire vide, efface les deux |
| `<CR>` | entre `{}` `[]` `()` ou `<a></a>`, ouvre une ligne entre les deux |
| `>` | XML, HTML, modeles : ferme la balise, `<a>` devient `<a></a>` |
| `</` | XML, HTML, modeles : complete la balise fermante de l'element ouvert |

`:PairPressure` l'arrete, ou le remet en marche, dans le tampon courant. La
commande marche dans tous les types de fichiers.

## Configuration

Les valeurs par defaut :

```vim
let g:pairpressure_enabled = 1
let g:pairpressure_brackets = 1      " parentheses et guillemets
let g:pairpressure_tags = 1          " balises de XML, HTML et des modeles
```

Les types de fichiers ou il marche sont ceux de donnees, XML, HTML et les
modeles. Pour en ajouter, ou pour l'avoir partout :

```vim
let g:pairpressure_filetypes = pairpressure#filetypes() + ['lua', 'c']
let g:pairpressure_filetypes = ['*']
```

Tout le reste est dans `:help pairpressure@fr`.

## Venir de vim-coolor

C'etait une partie de [vim-coolor](https://github.com/Alexiisgrd/vim-coolor).
`g:coolor_pairs` et `g:coolor_tags` marchent toujours, et `:CoolorToggle` est
`:PairPressure`.

## Lancer les tests

```sh
test/run.sh                 # avec le vim de votre PATH
test/run.sh /path/to/vim    # avec un autre Vim, par exemple un Vim 8.0.0000
```

## Licence

MIT, voir [LICENSE](LICENSE).
