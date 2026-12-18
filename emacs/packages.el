;;; packages.el --- Install dependencies only during setup -*- lexical-binding: t; -*-

(require 'package)
(require 'seq)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("melpa-stable" . "https://stable.melpa.org/packages/"))
      package-pinned-packages '((solarized-theme . "melpa-stable"))
      package-selected-packages
      '(solarized-theme vertico orderless marginalia consult corfu))

(defun dotfiles-install-packages ()
  "Install missing packages without upgrading the rest."
  (package-initialize)
  (unless (seq-every-p #'package-installed-p package-selected-packages)
    (package-refresh-contents)
    (dolist (pkg package-selected-packages)
      (unless (package-installed-p pkg)
        (package-install pkg t)))))
