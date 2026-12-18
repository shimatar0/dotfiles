;;; early-init.el --- Frame defaults before the first window -*- lexical-binding: t; -*-

;; Match Solarized Light while Emacs loads the theme.
(setq default-frame-alist
      (append '((background-color . "#fdf6e3")
                (foreground-color . "#657b83")
                (tool-bar-lines . 0)
                (vertical-scroll-bars . nil))
              default-frame-alist))
