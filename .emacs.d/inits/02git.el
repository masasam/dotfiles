;;; 02git.el --- 02git.el -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:
;;(setq debug-on-error t)

(use-package magit
  :config
  (require 'magit-extras)
  :bind
  (("C-x g" . magit-status)
   ("C-x G" . magit-blame)))

;; keychain-environment
(keychain-refresh-environment)

(defun my/load-diff-hl ()
  (require 'diff-hl))

(use-package diff-hl
  :defer t
  :init
  (add-hook 'find-file-hook #'my/load-diff-hl)
  (add-hook 'vc-dir-mode-hook #'my/load-diff-hl)
  :config
  (remove-hook 'find-file-hook #'my/load-diff-hl)
  (remove-hook 'vc-dir-mode-hook #'my/load-diff-hl)
  (add-hook 'magit-post-refresh-hook 'diff-hl-magit-post-refresh)
  (global-diff-hl-mode 1)
  (global-diff-hl-show-hunk-mouse-mode 1)
  (diff-hl-margin-mode 1))


;; The bindings mode installs autoloaded commands without loading Magit.
(difftastic-bindings-mode 1)

;; Local Variables:
;; byte-compile-warnings: (not free-vars)
;; End:
;;; 02git.el ends here
