;;; config.el -*- lexical-binding: t; -*-
;; Personal Doom config. After changing, most things apply on restart;
;; some need `doom sync` (packages) or `doom/reload` (SPC h r r).

;;; Identity ----------------------------------------------------------------
(setq user-full-name "Eoin Lane")

;;; Appearance --------------------------------------------------------------
;; Catppuccin Mocha, matching Ghostty/tmux/Neovim/Zed across the estate.
(setq catppuccin-flavor 'mocha)
(setq doom-theme 'catppuccin)

;; JetBrainsMono Nerd Font (installed, used everywhere else here).
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 15)
      doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font" :size 15)
      doom-big-font (font-spec :family "JetBrainsMono Nerd Font" :size 22))

;; Relative line numbers, like Neovim.
(setq display-line-numbers-type 'relative)

;; Softer defaults.
(setq-default tab-width 4)
(setq confirm-kill-emacs nil)          ; don't nag the daemon on C-x C-c
(setq scroll-margin 3)

;;; Org ---------------------------------------------------------------------
(setq org-directory "~/org/")
(after! org
  (setq org-agenda-files (list org-directory)
        org-log-done 'time
        org-hide-emphasis-markers t))

;;; Writing / Markdown ------------------------------------------------------
;; Visual line wrapping + spell-check on in prose buffers.
(add-hook! '(org-mode-hook markdown-mode-hook text-mode-hook)
           #'visual-line-mode
           #'flyspell-mode)

;;; GUI frame polish (when a graphical client connects over RDP) ------------
(setq-default frame-title-format '("%b — Emacs"))
(add-to-list 'default-frame-alist '(inhibit-double-buffering . t)) ; smoother over RDP

;;; LSP (eglot) -------------------------------------------------------------
;; Keep eglot quiet and snappy.
(after! eglot
  (setq eglot-autoshutdown t
        eglot-sync-connect 1))
