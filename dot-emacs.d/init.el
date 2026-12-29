(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (and custom-file
           (file-exists-p custom-file))
  (load custom-file nil :nomessage))

(load "~/.config/crafted-emacs/modules/crafted-init-config")

;;; Org Mode
(add-to-list 'auto-mode-alist '("\\.org\\(\\|_archive\\(_20[0-9][0-9]\\)?\\)$" . org-mode))
(require 'org)

;; Standard org key bindings
(global-set-key "\C-cl" 'org-store-link)
(global-set-key "\C-ca" 'org-agenda)
(global-set-key "\C-cb" 'org-iswitchb)
(global-set-key "\C-c " 'org-table-blank-field)

;; disable startup, pick scratch buffer
(setq inhibit-startup-screen t
      initial-buffer-choice (lambda () (get-buffer-create "*scratch*")))

;; Add package definitions for completion packages
;; to `package-selected-packages'.
(require 'crafted-completion-packages)
(require 'crafted-ui-packages)
(require 'crafted-ide-packages)

;(add-to-list 'package-selected-packages 'ef-themes)
(add-to-list 'package-selected-packages 'magit)
(add-to-list 'package-selected-packages 'mood-line)
;(add-to-list 'package-selected-packages 'doric-themes)
(add-to-list 'package-selected-packages 'sublime-themes)
(add-to-list 'package-selected-packages 'elpy)
(add-to-list 'package-selected-packages 'dired-sidebar)
(add-to-list 'package-selected-packages 'yascroll)
(add-to-list 'package-selected-packages 'go-mode)
(add-to-list 'package-selected-packages 'markdown-mode)
(add-to-list 'package-selected-packages 'meow)
;; Install the packages
(package-install-selected-packages)

;; configs
(require 'crafted-completion-config)
(require 'crafted-org-config)
(require 'crafted-ide-config)
(crafted-ide-eglot-auto-ensure-all)

;; Some configurations that don't require packages to be installed
(require 'crafted-defaults-config)
(require 'crafted-startup-config)

(add-to-list 'display-buffer-alist
             '("\\*Warnings\\*"
               (display-buffer-no-window)
               (allow-no-window . t)))
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq display-buffer-alist
                  (delete '("\\*Warnings\\*"
                            (display-buffer-no-window)
                            (allow-no-window . t))
                          display-buffer-alist))))

(use-package dired-sidebar
  :custom
  (dired-sidebar-display-alist '((side . right) (slot . -1)))
  :bind (("C-c d" . dired-sidebar-toggle-sidebar)))

(use-package yascroll
  :custom
  (yascroll:scroll-bar '(right-fringe))
  :config
  (scroll-bar-mode -1)
  (global-yascroll-bar-mode 1))

(defun my-yascroll-match-modeline-background ()
  (let ((background (face-background 'mode-line nil t)))
    (set-face-attribute 'yascroll:thumb-fringe nil
                        :background background
                        :foreground background)))

(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "multimarkdown")
  :bind (:map markdown-mode-map
              ("C-c C-e" . markdown-do)))

(require 'meow)
(defun meow-setup ()
  (setq meow-cheatsheet-layout meow-cheatsheet-layout-qwerty)
  (meow-motion-overwrite-define-key
   '("j" . meow-next)
   '("k" . meow-prev)
   '("<escape>" . ignore))
  (meow-leader-define-key
   ;; Use SPC (0-9) for digit arguments.
   '("1" . meow-digit-argument)
   '("2" . meow-digit-argument)
   '("3" . meow-digit-argument)
   '("4" . meow-digit-argument)
   '("5" . meow-digit-argument)
   '("6" . meow-digit-argument)
   '("7" . meow-digit-argument)
   '("8" . meow-digit-argument)
   '("9" . meow-digit-argument)
   '("0" . meow-digit-argument)
   '("/" . meow-keypad-describe-key)
   '("?" . meow-cheatsheet))
  (meow-normal-define-key
   '("0" . meow-expand-0)
   '("9" . meow-expand-9)
   '("8" . meow-expand-8)
   '("7" . meow-expand-7)
   '("6" . meow-expand-6)
   '("5" . meow-expand-5)
   '("4" . meow-expand-4)
   '("3" . meow-expand-3)
   '("2" . meow-expand-2)
   '("1" . meow-expand-1)
   '("-" . negative-argument)
   '(";" . meow-reverse)
   '("," . meow-inner-of-thing)
   '("." . meow-bounds-of-thing)
   '("[" . meow-beginning-of-thing)
   '("]" . meow-end-of-thing)
   '("a" . meow-append)
   '("A" . meow-open-below)
   '("b" . meow-back-word)
   '("B" . meow-back-symbol)
   '("c" . meow-change)
   '("d" . meow-delete)
   '("D" . meow-backward-delete)
   '("e" . meow-next-word)
   '("E" . meow-next-symbol)
   '("f" . meow-find)
   '("g" . meow-cancel-selection)
   '("G" . meow-grab)
   '("h" . meow-left)
   '("H" . meow-left-expand)
   '("i" . meow-insert)
   '("I" . meow-open-above)
   '("j" . meow-next)
   '("J" . meow-next-expand)
   '("k" . meow-prev)
   '("K" . meow-prev-expand)
   '("l" . meow-right)
   '("L" . meow-right-expand)
   '("m" . meow-join)
   '("n" . meow-search)
   '("o" . meow-block)
   '("O" . meow-to-block)
   '("p" . meow-yank)
   '("q" . meow-quit)
   '("Q" . meow-goto-line)
   '("r" . meow-replace)
   '("R" . meow-swap-grab)
   '("s" . meow-kill)
   '("t" . meow-till)
   '("u" . meow-undo)
   '("U" . meow-undo-in-selection)
   '("v" . meow-visit)
   '("w" . meow-mark-word)
   '("W" . meow-mark-symbol)
   '("x" . meow-line)
   '("X" . meow-goto-line)
   '("y" . meow-save)
   '("Y" . meow-sync-grab)
   '("z" . meow-pop-selection)
   '("'" . repeat)
   '("<escape>" . ignore)))
(meow-setup)
(meow-global-mode 1)

(load-theme 'junio t)
(setq font-use-system-font nil)
(add-to-list 'default-frame-alist '(font . "Iosevka-20"))
(add-to-list 'default-frame-alist '(internal-border-width . 40))
(dolist (frame (frame-list))
  (set-frame-parameter frame 'internal-border-width 40))
(when (display-graphic-p)
  (set-frame-font "Iosevka-20" nil t))

;;(use-package doric-themes
;;  :ensure
  ;; :demand
  ;; :config
  ;; (setq doric-themes-to-toggle '(doric-light doric-dark)
        ;; doric-themes-to-rotate doric-themes-collection)

  ;; (doric-themes-select 'doric-dark))

(my-yascroll-match-modeline-background)
(add-hook 'after-load-theme-hook #'my-yascroll-match-modeline-background)

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(require 'my-modeline)

;; (use-package ef-themes
;;   :ensure t
;;   :init
;;   ;; This makes the Modus commands listed below consider only the Ef
;;   ;; themes.  For an alternative that includes Modus and all
;;   ;; derivative themes (like Ef), enable the
;;   ;; `modus-themes-include-derivatives-mode' instead.  The manual of
;;   ;; the Ef themes has a section that explains all the possibilities:
;;   ;;
;;   ;; - Evaluate `(info "(ef-themes) Working with other Modus themes or taking over Modus")'
;;   ;; - Visit <https://protesilaos.com/emacs/ef-themes#h:6585235a-5219-4f78-9dd5-6a64d87d1b6e>
;;   (ef-themes-take-over-modus-themes-mode 1)
;;   :bind
;;   (("<f5>" . modus-themes-rotate)
;;    ("C-<f5>" . modus-themes-select)
;;    ("M-<f5>" . modus-themes-load-random))
;;   :config
;;   ;; All customisations here.
;;   (setq modus-themes-mixed-fonts t)
;;   (setq modus-themes-italic-constructs t)

;;   ;; Finally, load your theme of choice (or a random one with
;;   ;; `modus-themes-load-random', `modus-themes-load-random-dark',
;;   ;; `modus-themes-load-random-light').
;;   (modus-themes-load-theme 'ef-dark))

;;; disable weird file control toolbar icons
(tool-bar-mode -1)

;;; _
(provide 'init)
;;; init.el ends here
