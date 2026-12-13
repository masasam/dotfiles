;;; 09misc.el --- 09misc.el -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:
;;(setq debug-on-error t)

(minions-mode 1)


;; tldr
(with-eval-after-load 'tldr
  (bind-key "." 'help-go-forward tldr-mode-map)
  (bind-key "," 'help-go-back tldr-mode-map)
  (bind-key "n" 'forward-line tldr-mode-map)
  (bind-key "p" 'previous-line tldr-mode-map))


(use-package expreg
  :defer t
  :bind ("C-M-SPC" . expreg-expand))


;; Visualize and navigate branching undo history.
(use-package vundo
  :defer t
  :bind ("C-x u" . vundo)
  :custom
  (vundo-glyph-alist vundo-unicode-symbols))


;; Preserve full branching undo history between Emacs sessions.
(use-package undo-fu-session
  :custom
  (undo-fu-session-directory
   (locate-user-emacs-file "var/undo-fu-session/"))
  (undo-fu-session-compression 'zst)
  (undo-fu-session-file-limit 1000)
  (undo-fu-session-ignore-encrypted-files t)
  (undo-fu-session-incompatible-files
   '("/\\.authinfo\\'"
     "/\\.netrc\\'"
     "/\\.gnupg/"
     "/\\.password-store/"))
  :config
  (undo-fu-session-global-mode 1))


;; begin-end
(beginend-global-mode)


;; restclient-test
(add-hook 'restclient-mode-hook #'restclient-test-mode)


;; editorconfig
(editorconfig-mode 1)
(setq editorconfig-get-properties-function
      'editorconfig-core-get-properties-hash)


(use-package ediff
  :defer t
  :config
  (setopt ediff-split-window-function 'split-window-horizontally))


;; volatile-highlights
(use-package volatile-highlights
  :custom
  ;; Keep static (non-animated) highlights (default)
  (vhl/animation-style 'static)
  ;; Ensure xref integration is on (definitions)
  (vhl/use-xref-extension-p t)
  :config
  (volatile-highlights-mode 1)
  (with-eval-after-load 'xref
    ;; Disable the built-in xref pulse to keep static highlights.
    ;; Use customize-set-variable (or setopt on Emacs 29.1+).
    (customize-set-variable 'xref-pulse-on-jump nil)
    ;; On Emacs 29.1+ you can instead use:
    ;; (setopt xref-pulse-on-jump nil)
    ))


;; quickrun
(bind-key "<f5>" 'quickrun)


;; dumb-jump
(dumb-jump-mode)
(setq dumb-jump-selector 'completing-read)


;; smart-jump
(smart-jump-setup-default-registers)


;; Scratch also runs prog-mode-hook during startup.  Wait for a real file
;; or two seconds of idle time, whichever comes first.
(defun my/load-yasnippet ()
  (require 'yasnippet))

(use-package yasnippet
  :defer 2
  :init (add-hook 'find-file-hook #'my/load-yasnippet)
  :config
  (remove-hook 'find-file-hook #'my/load-yasnippet)
  (yas-global-mode 1))


;; ggtags
;; (add-hook 'c-mode-common-hook 'ggtag-setting)
;; (add-hook 'js2-mode-hook 'ggtag-setting)
;; (add-hook 'js2-jsx-mode-hook 'ggtag-setting)
(defun ggtag-setting ()
  "Setup ggtag."
  (ggtags-mode 1))


;; Fill-Column-Indicator
(setq fci-rule-column 100)

;; Local Variables:
;; byte-compile-warnings: (not free-vars)
;; End:
;;; 09misc.el ends here
