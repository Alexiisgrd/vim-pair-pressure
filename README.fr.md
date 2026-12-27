# vim-pair-pressure

[English](README.md) | Français

**Parenthèses, guillemets et balises fermés pendant la saisie**, en JSON, YAML,
TOML, XML, HTML, dans les modèles de pages, ou partout. Pour tous les Vim
depuis 8.0.

![parenthèses et balises](assets/demo.gif)

- **Parenthèses et guillemets** : `(` `[` `{` `"` `'` insèrent la paire, on
  passe par-dessus le caractère fermant, et `<CR>` entre `{}` ouvre une ligne
  indentée. Une apostrophe reste une apostrophe.
- **Balises** en XML, HTML, SVG et dans les modèles HTML (Vue, Jinja,
  Handlebars...) : `<item>` ajoute `</item>`, et `</` complète la balise
  fermante de l'élément ouvert. Pas après `<br>`, dans un commentaire ou en
  JavaScript.
- **L'annulation et `.` marchent** comme d'habitude.
- **Vos raccourcis restent** : une touche que vous avez vous-même réglée est
  laissée telle quelle.
- **Marche avec [vim-tuner](https://github.com/Alexiisgrd/vim-tuner)** pour les
  options. Il n'est pas nécessaire.
- Testé sur Vim 8.0.0000 et sur Vim 9.

## Captures d'écran

Sur Vim 8.0.0000, sans aucun autre plugin :

![Vim 8.0](assets/vim80.png)

Les options dans vim-tuner :

![tuner](assets/tuner.png)

## Installation

Le dépôt suit l'organisation habituelle des plugins : toutes les méthodes
conviennent.

### [Pathogen](https://github.com/tpope/vim-pathogen)

```sh
cd ~/.vim/bundle
git clone https://github.com/Alexiisgrd/vim-pair-pressure.git
```

Lancez ensuite `:Helptags` une fois pour créer les index de l'aide.

### Paquets natifs de Vim 8

Aucun gestionnaire de plugins n'est nécessaire (voir `:help packages`) :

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

### À la main

Copiez `plugin/`, `autoload/` et `doc/` dans `~/.vim/` (ou `vimfiles\` sous
Windows), puis lancez `:helptags ~/.vim/doc`.

Votre vimrc a besoin de `filetype plugin on` (la plupart l'ont déjà).

## Utilisation

Tapez : il est en marche tout de suite.

| Touche, en mode insertion | Action |
| --- | --- |
| `(` `[` `{` | insère la paire (pas devant un mot) |
| `)` `]` `}` | passe par-dessus le caractère fermant |
| `"` `'` | insère la paire, ou passe par-dessus le guillemet fermant |
| `<BS>` | dans une paire vide, efface les deux |
| `<CR>` | entre `{}` `[]` `()` ou `<a></a>`, ouvre une ligne entre les deux |
| `>` | XML, HTML, modèles : ferme la balise, `<a>` devient `<a></a>` |
| `</` | XML, HTML, modèles : complète la balise fermante de l'élément ouvert |

`:PairPressure` l'arrête, ou le remet en marche, dans le tampon courant. La
commande marche dans tous les types de fichiers.

## Configuration

Les valeurs par défaut :

```vim
let g:pairpressure_enabled = 1
let g:pairpressure_brackets = 1      " parenthèses et guillemets
let g:pairpressure_tags = 1          " balises de XML, HTML et des modèles
```

Les types de fichiers où il marche sont ceux de données, XML, HTML et les
modèles. Pour en ajouter, ou pour l'avoir partout :

```vim
let g:pairpressure_filetypes = pairpressure#filetypes() + ['lua', 'c']
let g:pairpressure_filetypes = ['*']
```

Tout le reste est dans `:help pairpressure@fr`.

## Venir de vim-coolor

C'était une partie de [vim-coolor](https://github.com/Alexiisgrd/vim-coolor).
`g:coolor_pairs` et `g:coolor_tags` marchent toujours, et `:CoolorToggle` est
`:PairPressure`.

## Lancer les tests

```sh
test/run.sh                 # avec le vim de votre PATH
test/run.sh /path/to/vim    # avec un autre Vim, par exemple un Vim 8.0.0000
```

## Licence

MIT, voir [LICENSE](LICENSE).
