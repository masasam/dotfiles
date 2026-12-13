;;; early-init.el --- Startup settings -*- lexical-binding: t; -*-

;; Avoid repeatedly collecting short-lived objects while loading packages.
(let ((normal-threshold gc-cons-threshold))
  (setq gc-cons-threshold (max normal-threshold (* 64 1024 1024)))
  (add-hook 'emacs-startup-hook
            (lambda () (setq gc-cons-threshold normal-threshold)) 90))

;;; early-init.el ends here
