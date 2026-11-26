;;; init.el -*- lexical-binding: t; -*-
;; Doom module selection. After changing this file run `doom sync`.
;; Flags shown as comments are available; see Doom's docs or `SPC h d m`.

(doom! :input
       ;;chinese
       ;;japanese
       ;;layout

       :completion
       (vertico +icons)           ; minibuffer completion (consult/marginalia)
       (corfu +orderless +icons)  ; in-buffer completion

       :ui
       doom                       ; the Doom look
       doom-dashboard             ; a nicer startup screen
       hl-todo                    ; highlight TODO/FIXME/NOTE
       (ligatures +extra)         ; ligatures (your JetBrainsMono NF has them)
       indent-guides
       modeline
       nav-flash
       ophints                    ; highlight the region an operation acts on
       (popup +defaults)          ; tame temporary windows
       treemacs                   ; a file tree sidebar
       (vc-gutter +pretty)        ; git diff in the fringe
       vi-tilde-fringe
       workspaces                 ; tab/workspace management
       (emoji +unicode)

       :editor
       (evil +everywhere)         ; vim keys everywhere (your muscle memory)
       file-templates
       fold
       (format +onsave)           ; auto-format on save
       snippets
       word-wrap

       :emacs
       (dired +icons)
       electric
       (ibuffer +icons)
       undo                       ; persistent, tree-based undo
       vc

       :term
       eshell
       vterm                      ; a real terminal (needs cmake + libvterm, installed)

       :checkers
       syntax                     ; flymake/flycheck
       (spell +flyspell +aspell)  ; spell-check for prose/org (aspell installed)
       grammar

       :tools
       (eval +overlay)
       (lookup +dictionary +docsets)
       (lsp +eglot)               ; eglot = built-in, light LSP client
       magit                      ; the best git UI there is
       tree-sitter

       :os
       (:if (featurep :system 'macos) macos)
       tty

       :lang
       data
       emacs-lisp
       (go +lsp +tree-sitter)
       (javascript +lsp +tree-sitter)
       (json +tree-sitter)
       (lua +lsp)
       (markdown)
       (org +pretty)
       (python +lsp +tree-sitter)
       (sh +lsp +tree-sitter)
       (yaml +tree-sitter)

       :config
       (default +bindings +smartparens))
