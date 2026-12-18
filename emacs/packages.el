;;; packages.el --- Install dependencies only during setup -*- lexical-binding: t; -*-

(require 'package)
(require 'seq)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("melpa-stable" . "https://stable.melpa.org/packages/"))
      package-pinned-packages '((solarized-theme . "melpa-stable"))
      package-selected-packages
      '(solarized-theme vertico orderless marginalia consult corfu))

;; which-key became built-in with Emacs 30.
(when (< emacs-major-version 30)
  (add-to-list 'package-selected-packages 'which-key))

(defun dotfiles-install-packages ()
  "Install missing packages without upgrading the rest."
  (when (< emacs-major-version 29)
    (error "Emacs 29 or newer is required"))
  (package-initialize)
  (unless (seq-every-p #'package-installed-p package-selected-packages)
    (package-refresh-contents)
    (dolist (pkg package-selected-packages)
      (unless (package-installed-p pkg)
        (package-install pkg t)))))
