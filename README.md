# .dotfiles

## .emacs (GNU Emacs 29+)
![Preview of .emacs setup](preview.png)
![Preview 2 of .emacs setup](preview2.png)

A fast, clean, ready-to-use config. Drop it into your `~/` directory (after following install instructions) and it should work.

### Features
* Short (< 300 LOC including comments)
* Lines of code are clearly commented. Easy to customize.
* Automatically installs all necessary packages on first boot.
* Adds lots of "sane defaults" to Emacs to compete with modern editors such as Sublime and VSCode:
  - automatically (with prompt) install syntax highlighting grammars for new programming languages
  - optional sidebar for navigation (toggle with `C-x C-n`)
  - automatically reflect changes in the buffer when a file gets modified on disk
  - saves your last location in a buffer between sessions
  - typing over a selection deletes and replaces that text block
  - optional file navigation sidebar
  - render and preview Markdown
  - git file support
  - Explicit indentation levels à la Sublime
  - Always shows line numbers on the lefthand side of the screen
* Includes SLIME for Common Lisp support out of the box.
* Additional functional programming support: Haskell, OCaml and Scheme (via Chicken Scheme)
* Clean, default theming:
  - Dracula theme
  - JetBrains Mono font
  - Config split into a separate section ("Color Scheme + Font") to make switching themes/fonts a breeze

### Install
See the "INSTALL" section in the `.emacs` top-level comment.
  
### Keeping Packages Up-to-Date
See "KEEPING PACKAGES UP TO DATE" in `.emacs` top-level comment.

I intentionally avoid doing this automatically to keep the system stable, as well as fast on startup.

### Keyboard Setup
I do not remap keys, as I run a [Happy Hacking Keyboard](https://hhkeyboard.us/) that works perfectly with Emacs. If you don't have such a luxury, I would recommend remapping the useless Caps Lock key to "Ctrl" (`C-`).

### Future Updates
This is subject to change as I find something new I like or want to change, which is likely tomorrow.
![Scientifically-accurate image on a correct Emacs setup](meme.jpg)
