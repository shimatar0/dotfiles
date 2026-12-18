;;; init.el --- Emacs for macOS -*- lexical-binding: t; -*-

(setq custom-file (locate-user-emacs-file "custom.el")
      inhibit-startup-screen t
      initial-scratch-message nil
      ring-bell-function #'ignore
      use-short-answers t
      backup-directory-alist `(("." . ,(locate-user-emacs-file "backups/"))))
(load custom-file 'noerror 'nomessage)
(load (locate-user-emacs-file "packages.el") nil 'nomessage)
(require 'use-package)

;; Finder launches don't inherit the interactive shell's PATH.
(when (eq system-type 'darwin)
  (setq ns-alternate-modifier 'meta
        ns-right-alternate-modifier 'none)
  (dolist (dir '("/opt/homebrew/bin" "/usr/local/bin" "~/.local/bin"
                 "~/.cargo/bin" "~/.volta/bin"))
    (let ((path (expand-file-name dir)))
      (when (and (file-directory-p path) (not (member path exec-path)))
        (push path exec-path)
        (setenv "PATH" (concat path path-separator (getenv "PATH")))))))

(use-package solarized-theme
  :config
  (load-theme 'solarized-light t))

(when (and (display-graphic-p) (find-font (font-spec :family "JetBrains Mono")))
  (set-frame-font "JetBrains Mono-14" nil t))

(setq-default indent-tabs-mode nil
              tab-width 4)
(column-number-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(which-key-mode 1)
(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'electric-pair-local-mode)

;; Minibuffer search and in-buffer completion.
(use-package vertico
  :config (vertico-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion basic)))))

(use-package marginalia
  :config (marginalia-mode 1))

(use-package consult
  :bind (("C-x b" . consult-buffer)
         ("C-c l" . consult-line)
         ("C-c g" . consult-ripgrep)))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.2)
  :hook (prog-mode . corfu-mode))

;; Start a language server only on request.
(use-package eglot
  :bind ("C-c e" . eglot)
  :config
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) . ("pyright-langserver" "--stdio"))))
