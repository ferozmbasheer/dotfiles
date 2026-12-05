# Emacs config

Copy `init.el` to `~/.emacs.d/init.el`. Written for Emacs 30.1.
Packages install themselves on first start (MELPA via use-package).

## One-time steps on a new machine
- `M-x package-refresh-contents`, then `M-x package-install RET eglot`
  (Eglot from GNU ELPA is needed for TypeScript 7 pull diagnostics).
- Tree-sitter grammars: `M-x treesit-install-language-grammar` for bash, c,
  cpp, c-sharp, python, json, yaml, cmake, typescript, tsx, javascript.
  Emacs 30.1 needs v0.23.x revisions (pinned in `init.el`).
- `sudo apt install ripgrep fd-find clangd shellcheck python3-pylsp`
- TypeScript (non-TS7 projects): `sudo apt install nodejs npm`, then
  `sudo npm install -g typescript typescript-language-server@5.1.3`
