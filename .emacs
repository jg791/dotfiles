;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;    .emacs - Jeff Griffin
;;;;
;;;;    Batteries-included modern editor setup. Requires Emacs 29+.
;;;;
;;;;    INSTALL:
;;;;      1. Install programming languages:
;;;;         i.   SBCL
;;;;         ii.  Chicken Scheme
;;;;         iii. Glasgow Haskell Compiler (GHC) via GHCup
;;;;      2. Install external tools:
;;;;         i.   Pandoc (for Markdown)
;;;;         ii.  ispell (for spelling correction)
;;;;      3. Install fonts:
;;;;         i.   JetBrains Mono (https://www.jetbrains.com/lp/mono/)
;;;;         ii.  Nerd Icon Fonts (https://www.nerdfonts.com/)
;;;;              - Alternatively, run M-x nerd-icons-install-fonts
;;;;      4. Place this file in your homedir (~/ on *nix and macOS)
;;;;      5. Set up "External Program Dependencies" below for your system
;;;;         i.   Contains default setup for macOS + Homebrew
;;;;      6. Clean up and prepare your home directory:
;;;;         i.   [!] WARNING: ERASES EXISTING EMACS CONFIG.
;;;;         ii.  $ rm ~/.emacs
;;;;         iii. $ rm -rf ~/.emacs.d/
;;;;         iv.  $ touch ~/.emacs.custom.el
;;;;
;;;;    NOTES ON FIRST RUN:
;;;;    - You may be prompted to "trust" the theme (hit 'y')
;;;;    - It will take a moment to install all the packages for the first time
;;;;    - You may see first-time compile warnings. They can be ignored.
;;;;
;;;;    NOTES ON LANGUAGE GRAMMARS:
;;;;      - This setup uses tree-sitter (Emacs' built-in variant)
;;;;      - tree-sitter requires a new grammar for each programming language
;;;;      - You will be prompted to download a grammar the first time you use
;;;;        a language. Simply hit 'y'. You won't be prompted again.
;;;;
;;;;    KEEPING PACKAGES UP TO DATE:
;;;;      M-x package-refresh-contents
;;;;      M-x list-packages, then "U"
;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Core Editor Settings (necessary for startup)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; don't dump custom-set-variables stuff into our .emacs file - store it separately
(setq custom-file "~/.emacs.custom.el") ; note: you may need to touch this file if it does not exist
(load custom-file)

;; turn off irritating lexical binding cookie warning in Emacs 31
(setq warning-suppress-log-types '((files missing-lexbind-cookie)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; External Program Dependencies
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; macOS
(when (string= system-type "darwin")
  (setq inferior-lisp-program "/opt/homebrew/bin/sbcl")
  (setq scheme-program-name  "/opt/homebrew/bin/csi")
  (setq ispell-program-name "/opt/homebrew/bin/ispell")
  (setq markdown-command "/opt/homebrew/bin/pandoc"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Package Management Setup
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

(require 'package)

;; set our package sources to use MELPA's repo - https://melpa.org/
(add-to-list 'package-archives '("melpa" . "http://melpa.org/packages/"))

;; don't show package compilation warnings/errors in third party packages
(setq native-comp-async-report-warnings-errors 'silent)

;; initialize packages
(package-initialize)

;; build package archives for install - further updates done manually
(unless package-archive-contents
  (package-refresh-contents))

;; make sure use-package is installed, then require it
(unless (package-installed-p 'use-package)
  (package-install 'use-package))
(require 'use-package)

;; check package installations at every startup
(setq use-package-always-ensure t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Package Dependencies + Configuration
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; add a Sublime/neovim/VS Code/etc. style sidebar for file navigation
(use-package dired-sidebar
  :bind (("C-x C-n" . dired-sidebar-toggle-sidebar)) ; toggle sidebar with C-x C-n
  :ensure t
  :commands (dired-sidebar-toggle-sidebar)
  :init
  (add-hook 'dired-sidebar-mode-hook
            (lambda ()
              (unless (file-remote-p default-directory)
                (auto-revert-mode))))
  :config
  (push 'toggle-window-split dired-sidebar-toggle-hidden-commands)
  (push 'rotate-windows dired-sidebar-toggle-hidden-commands)
  (setq dired-sidebar-subtree-line-prefix "__")
  (setq dired-sidebar-theme 'icons)
  (setq dired-sidebar-use-term-integration t)
  (setq dired-sidebar-use-custom-font t)
  ; macOS does not support the --dired option for ls, so disable it
  (when (string= system-type "darwin")       
    (setq dired-use-ls-dired nil)))

;; adds icon set for dired-sidebar
(use-package nerd-icons-dired
  :hook
  (dired-mode . nerd-icons-dired-mode))

;; adds intuitive tree-like behavior for dired-sidebar
(use-package dired-subtree)

;; handle Emacs' built-in tree-sitter for more sophisticated language parsing
(use-package treesit-auto
  :custom
  (treesit-auto-install 'prompt) ; if a new language grammar is needed, prompt user for install
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

;; add tree-sitter mode for Lisp
  (use-package lisp-ts-mode
    :ensure t
    :init
    (setf (alist-get 'lisp-mode major-mode-remap-alist) 'lisp-ts-mode) ; active lisp-ts-mode when lisp-mode is used
    :config
    (setf (alist-get 'lisp-ts-mode font-lock-ignore)
          lisp-ts-mode-font-lock-ignore-keywords) ; disable font-lock keywords for Lisp
    (add-hook 'lisp-ts-mode-hook #'slime-lisp-mode-hook) ; enable SLIME for lisp-ts-mode
    (with-eval-after-load 'slime-cl-indent
      (add-hook 'lisp-ts-mode-hook #'common-lisp-lisp-mode-hook)) ; enable indentation in SLIME
    (add-hook 'lisp-ts-mode-hook #'lisp-ts-format-support-mode)) ; handle CL format statements

;; Add indentation guides (similar to Sublime Text) as a minor mode
(use-package highlight-indent-guides
  :config
  (add-hook 'prog-mode-hook 'highlight-indent-guides-mode) ; add to all programming modes
  (setq highlight-indent-guides-method 'bitmap) ; use dots, similar to Sublime
  (setq highlight-indent-guides-responsive 'top) ; light up the current highlighted block's indent guide brighter than the rest
  (setq highlight-indent-guides-delay 0)) ; update guides instantly - remove default "delay"

;; Add better modeline (from Spacemacs/Doom Emacs)
(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1))

(use-package nerd-icons) ; install Nerd icons for dired and doom-modeline
(use-package slime) ; Superior Lisp Interaction Mode for Emacs (Common Lisp)
(use-package neocaml) ; modern OCaml mode, replaces tuareg-mode
(use-package haskell-mode) ; Haskell language mode
(use-package git-modes) ; syntax highlight git files such as .gitignore, .gitconfig, etc.
(use-package markdown-mode) ; interactive mode for working with .md (Markdown) files

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Editor Behavior
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; automatically update a buffer when the file on disk changes
(global-auto-revert-mode t)
(setq auto-revert-use-notify nil)

;; save the last place we were at in the buffer between sessions
(setopt save-place-mode t)

;; typing while having a selection highlighted replaces the selection
(setopt delete-selection-mode t)

;; use "true" filenames when visiting a symbolic link
(setq find-file-visit-truename t)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Color Scheme + Font (split out for easier configuration)
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; load and install custom theme library
(use-package dracula-theme)

;; set editor theme after install
(load-theme 'dracula t)

;; set the font
(add-to-list 'default-frame-alist '(font . "JetBrains Mono-12"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Additional UI Setup
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; turn off unnecessary Emacs splash screen
(setq inhibit-startup-screen t)

;; remove ugly GUI toolbar
(tool-bar-mode -1)

;; remove the scroll bar
(customize-set-variable 'scroll-bar-mode nil)

;; enable smoother scrolling
(setq pixel-scroll-mode t)

;; prevent automatic resizing
(setopt frame-inhibit-implied-resize t)

;; allow arbitrary window and frame resizing (instead of by character)
(setopt frame-resize-pixelwise t)
(setopt window-resize-pixelwise t)

;; set linespacing
(add-to-list 'default-frame-alist '(line-spacing . 0.2))

;; display line numbers on lefthand side of the screen
(global-display-line-numbers-mode)

;; use maximum syntax highlighting for tree-sitter
(setq treesit-font-lock-level 4)

;; make sure maximum syntax highlighting is applied when not using tree-sitter
(setq font-lock-maximum-decoration t)

;; modeline config
(setq doom-modeline-vcs-max-length 15) ; set max version control length
(setq doom-modeline-vcs-display-function #'doom-modeline-vcs-name) ; display version control branch
(setq column-number-indicator-zero-based nil) ; start columns from 1
(setq doom-modeline-column-zero-based nil) ; start columns from 1
(setq column-number-mode t) ; show column numbers in modeline
(setq doom-modeline-position-column-line-format '("%l:%c")) ; set line/column number format
(setq doom-modeline-buffer-file-name-style 'truncate-nil) ; display full filename

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;; Language/Tool Specific Setup
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;; setup cmuscheme mode
(autoload 'run-scheme "cmuscheme" "Run an inferior Scheme" t)

;; add GHCup bin/ directory to the path, so it can find our Haskell tooling
(let ((ghcup-path (expand-file-name "~/.ghcup/bin")))
  (setenv "PATH" (concat ghcup-path ":" (getenv "PATH")))
  (add-to-list 'exec-path ghcup-path))
