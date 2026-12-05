;;; init.el --- minimal config with Magit  -*- lexical-binding: t; -*-

;; Package archives
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)   ; activate installed packages before use-package runs

;; use-package is built in since Emacs 29; auto-install missing packages
(require 'use-package)
(setq use-package-always-ensure t)

;; Magit
(use-package magit
  :bind (("C-x g" . magit-status)          ; open status buffer
         ("C-c g" . magit-file-dispatch))  ; blame/log for current file
  :custom
  ;; Show word-level diff highlights in the focused hunk
  (magit-diff-refine-hunk t)
  ;; Open status in the current window instead of splitting
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))

;; ---------------------------------------------------------------
;; Appearance
;; ---------------------------------------------------------------
(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (load-theme 'doom-one t)           ; dark theme
  (doom-themes-org-config))          ; nicer Org mode faces

;; Font size: :height is in 1/10 pt, so 140 = 14pt. Adjust to taste.
;; Temporary zoom while running: C-x C-+ / C-x C-- / C-x C-0
(set-face-attribute 'default nil :height 120)

(setq inhibit-startup-screen t)      ; skip the splash screen
(tool-bar-mode -1)                   ; hide the icon toolbar (menu bar stays)
(scroll-bar-mode -1)
(column-number-mode 1)               ; show line:column in the mode line
(global-display-line-numbers-mode 1) ; line numbers everywhere
(global-hl-line-mode 1)              ; highlight the current line

;; ---------------------------------------------------------------
;; Sensible defaults
;; ---------------------------------------------------------------
(setq ring-bell-function 'ignore     ; no beeping
      use-short-answers t            ; y/n instead of yes/no
      sentence-end-double-space nil)

;; Keep backups and auto-saves out of your project folders
(let ((dir (expand-file-name "backups/" user-emacs-directory)))
  (make-directory dir t)
  (setq backup-directory-alist `(("." . ,dir))
        auto-save-file-name-transforms `((".*" ,dir t))))

;; Put Customize-generated settings in their own file, not here
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file) (load custom-file))

(delete-selection-mode 1)            ; typing replaces the selection
(electric-pair-mode 1)               ; auto-close brackets and quotes
(show-paren-mode 1)                  ; highlight matching parens
(global-auto-revert-mode 1)          ; reload files changed on disk
(recentf-mode 1)                     ; remember recent files (C-x C-r below)
(savehist-mode 1)                    ; remember minibuffer history
(save-place-mode 1)                  ; reopen files at the last cursor spot
(global-set-key (kbd "C-x C-r") #'recentf-open)

;; Built in since Emacs 30: shows available keys after a prefix like C-x
(which-key-mode 1)

;; ---------------------------------------------------------------
;; Minibuffer completion: vertico + orderless + marginalia
;; ---------------------------------------------------------------
;; Vertico: shows candidates as a vertical list in the minibuffer.
(use-package vertico
  :init (vertico-mode 1)
  :custom
  (vertico-cycle t))                 ; wrap around at the top/bottom of the list

;; vertico-directory: RET on a directory candidate enters it instead of
;; opening dired; DEL deletes a whole path component.
(use-package vertico-directory
  :ensure nil                        ; ships with vertico
  :after vertico
  :bind (:map vertico-map
              ("RET"   . vertico-directory-enter)
              ("DEL"   . vertico-directory-delete-char)
              ("M-DEL" . vertico-directory-delete-word))
  :hook (rfn-eshadow-update-overlay . vertico-directory-tidy))

;; Orderless: type space-separated pieces in any order, e.g. "buf kill"
;; matches `kill-buffer'.
(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;; Marginalia: adds descriptions beside each candidate (docstrings,
;; file sizes/dates, buffer modes...).
(use-package marginalia
  :init (marginalia-mode 1))

;; ---------------------------------------------------------------
;; Search and navigation: consult
;; ---------------------------------------------------------------
(use-package consult
  :bind (("C-x b"   . consult-buffer)       ; buffers + recent files + bookmarks
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-s"     . consult-line)         ; search the current buffer as a list
         ("M-s r"   . consult-ripgrep)      ; search all files in the project
         ("M-s g"   . consult-grep)         ; same, using plain grep
         ("M-s f"   . consult-fd)           ; find files by name (needs fd)
         ("M-g g"   . consult-goto-line)    ; replaces goto-line, with preview
         ("M-g i"   . consult-imenu)        ; jump to a function/heading
         ("M-y"     . consult-yank-pop))    ; browse the kill ring
  :custom
  (consult-preview-key 'any))               ; preview the match as you move

;; ---------------------------------------------------------------
;; In-buffer completion pop-up: corfu
;; ---------------------------------------------------------------
(use-package corfu
  :init (global-corfu-mode 1)
  :custom
  (corfu-auto t)                     ; pop up automatically while typing
  (corfu-auto-delay 0.2)             ; seconds to wait before the pop-up
  (corfu-auto-prefix 2)              ; characters typed before it appears
  (corfu-cycle t)                    ; wrap around at the ends of the list
  (corfu-preselect 'prompt)          ; RET inserts a newline unless you chose an entry
  :config
  (corfu-popupinfo-mode 1))          ; show docs beside the selected candidate

;; Let TAB complete (and indent) when the pop-up is not showing
(setq tab-always-indent 'complete)

;; ---------------------------------------------------------------
;; Better help pages: helpful
;; ---------------------------------------------------------------
(use-package helpful
  :bind (("C-h f" . helpful-callable)    ; functions and macros
         ("C-h v" . helpful-variable)
         ("C-h k" . helpful-key)         ; press a key to see what it does
         ("C-h x" . helpful-command)     ; interactive commands only
         ("C-c C-d" . helpful-at-point)  ; help for the symbol under the cursor
         ("C-h F" . helpful-function)))  ; replaces the FAQ binding

;; ---------------------------------------------------------------
;; Diagnostics and language servers: flymake + eglot (both built in)
;; ---------------------------------------------------------------
(use-package flymake
  :ensure nil                        ; built in, don't install from MELPA
  :hook ((prog-mode . flymake-mode))
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error)
              ("C-c ! l" . flymake-show-buffer-diagnostics)
              ("C-c ! p" . flymake-show-project-diagnostics)))

;; Use the newer Eglot from GNU ELPA instead of the one built into Emacs 30.1.
;; Reason: the TypeScript 7 server only sends diagnostics on request ("pull"
;; diagnostics), which Eglot 1.17 (built in) does not support.
(setq package-install-upgrade-built-in t)

(use-package eglot
  :ensure t
  :hook ((python-mode python-ts-mode
          sh-mode bash-ts-mode
          c-mode c-ts-mode c++-mode c++-ts-mode
          csharp-mode csharp-ts-mode
          typescript-ts-mode tsx-ts-mode
          js-mode js-ts-mode) . eglot-ensure)  ; start server on first file
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c a" . eglot-code-actions)
              ("C-c f" . eglot-format))
  :custom
  (eglot-autoshutdown t)             ; stop the server when its last buffer closes
  :config
  ;; TypeScript 7+ (the native rewrite) has no tsserver.js, so
  ;; typescript-language-server cannot use it. It has its own LSP built into
  ;; `tsc --lsp --stdio' instead. Use that when the project has TS 7,
  ;; otherwise fall back to typescript-language-server (needs Node + npm).
  (defun my/typescript-eglot-server (&optional _interactive _project)
    (let* ((root (locate-dominating-file default-directory "node_modules/typescript"))
           (tsc  (and root (expand-file-name "node_modules/.bin/tsc" root)))
           (js-server (and root (expand-file-name
                                 "node_modules/typescript/lib/tsserver.js" root))))
      (if (and tsc (file-executable-p tsc) (not (file-exists-p js-server)))
          (list tsc "--lsp" "--stdio")
        (list "typescript-language-server" "--stdio"))))
  (add-to-list 'eglot-server-programs
               '(((js-mode :language-id "javascript")
                  (js-ts-mode :language-id "javascript")
                  (tsx-ts-mode :language-id "typescriptreact")
                  (typescript-ts-mode :language-id "typescript"))
                 . my/typescript-eglot-server)))

;; ---------------------------------------------------------------
;; Tree-sitter syntax highlighting (built in)
;; ---------------------------------------------------------------
;; Where to download each grammar from. The revisions are pinned (v0.23.x)
;; because newer ones need a newer libtree-sitter than Emacs 30.1 here has.
(setq treesit-language-source-alist
      '((bash     "https://github.com/tree-sitter/tree-sitter-bash" "v0.23.3")
        (c        "https://github.com/tree-sitter/tree-sitter-c" "v0.23.6")
        (cpp      "https://github.com/tree-sitter/tree-sitter-cpp" "v0.23.4")
        (c-sharp  "https://github.com/tree-sitter/tree-sitter-c-sharp" "v0.23.1")
        (python   "https://github.com/tree-sitter/tree-sitter-python" "v0.23.6")
        (json     "https://github.com/tree-sitter/tree-sitter-json")
        (yaml     "https://github.com/ikatyang/tree-sitter-yaml")
        (cmake    "https://github.com/uyha/tree-sitter-cmake")
        ;; TypeScript lives in subdirectories of one repo
        (typescript "https://github.com/tree-sitter/tree-sitter-typescript"
                    "v0.23.2" "typescript/src")
        (tsx        "https://github.com/tree-sitter/tree-sitter-typescript"
                    "v0.23.2" "tsx/src")
        (javascript "https://github.com/tree-sitter/tree-sitter-javascript"
                    "v0.23.1" "src")))

;; Use the tree-sitter version of a mode whenever its grammar is installed.
;; (Modes without a grammar keep using the classic mode.)
(dolist (m '((sh-mode     . bash-ts-mode)
             (c-mode      . c-ts-mode)
             (c++-mode    . c++-ts-mode)
             (csharp-mode . csharp-ts-mode)
             (python-mode . python-ts-mode)
             (js-json-mode . json-ts-mode)
             (yaml-mode   . yaml-ts-mode)
             (cmake-mode  . cmake-ts-mode)
             (js-mode     . js-ts-mode)))
  (let ((lang (pcase (cdr m)
                ('bash-ts-mode 'bash) ('c-ts-mode 'c) ('c++-ts-mode 'cpp)
                ('csharp-ts-mode 'c-sharp) ('python-ts-mode 'python)
                ('json-ts-mode 'json) ('yaml-ts-mode 'yaml)
                ('cmake-ts-mode 'cmake) ('js-ts-mode 'javascript))))
    (when (treesit-language-available-p lang)
      (add-to-list 'major-mode-remap-alist m))))

;; JavaScript's file association uses the alias javascript-mode, so remap it too.
(when (treesit-language-available-p 'javascript)
  (add-to-list 'major-mode-remap-alist '(javascript-mode . js-ts-mode)))

;; Emacs 30.1 has no default file association for TypeScript.
(when (treesit-language-available-p 'typescript)
  (add-to-list 'auto-mode-alist '("\\.[cm]?ts\\'" . typescript-ts-mode)))
(when (treesit-language-available-p 'tsx)
  (add-to-list 'auto-mode-alist '("\\.tsx\\'" . tsx-ts-mode)))

;; 4 = maximum highlighting detail (default 3)
(setq treesit-font-lock-level 4)

;; ---------------------------------------------------------------
;; Projects: project.el (built in)
;; ---------------------------------------------------------------
(use-package project
  :ensure nil
  :custom
  ;; Git repos are detected automatically. These files also mark a
  ;; project root, for folders that are not under git.
  (project-vc-extra-root-markers '(".project" "CMakeLists.txt" "*.sln"))
  ;; What C-x p p offers after you pick a project (letter = key to press)
  (project-switch-commands '((project-find-file "Find file" ?f)
                             (consult-ripgrep "Ripgrep" ?r)
                             (project-find-dir "Find dir" ?d)
                             (magit-project-status "Magit" ?m)
                             (project-eshell "Eshell" ?e))))

;; Project-only buffer switcher with consult's live preview
(keymap-set project-prefix-map "b" #'consult-project-buffer)

;;; init.el ends here
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(package-selected-packages '(doom-themes magit)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
