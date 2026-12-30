(require 'package)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (and custom-file
           (file-exists-p custom-file))
  (load custom-file nil :nomessage))

(defun my-ewm-ghostty-clipboard ()
  "Use Ghostty's terminal shortcuts for Super+C and Super+V."
  (when (equal ewm-surface-app "com.mitchellh.ghostty")
    (setq-local ewm-surface-emulate-keys
                '((kill-ring-save . "C-S-c")
                  (yank . "C-S-v")))))

(use-package ewm
  :demand t
  :load-path "~/src/ewm/lisp"
  :custom
  (ewm-output-config '(("DP-1" :width 1920 :height 1080)))
  :config
  (define-keymap :keymap ewm-mode-map
    "s-d" #'consult-buffer)
  (add-hook 'ewm-update-app-hook #'my-ewm-ghostty-clipboard)
  (ewm-start-module))

(load "~/.config/crafted-emacs/modules/crafted-init-config")

(add-to-list 'auto-mode-alist '("\\.org\\(\\|_archive\\(_20[0-9][0-9]\\)?\\)$" . org-mode))
(require 'org)

(global-set-key "\C-cl" 'org-store-link)
(global-set-key "\C-ca" 'org-agenda)
(global-set-key "\C-cb" 'org-iswitchb)
(global-set-key "\C-c " 'org-table-blank-field)

(setq inhibit-startup-screen t
      initial-buffer-choice (lambda () (get-buffer-create "*scratch*")))

(require 'crafted-completion-packages)
(require 'crafted-ui-packages)
(require 'crafted-ide-packages)

(add-to-list 'package-selected-packages 'magit)
(add-to-list 'package-selected-packages 'doric-themes)
(add-to-list 'package-selected-packages 'go-mode)
(add-to-list 'package-selected-packages 'markdown-mode)
(package-install-selected-packages)

(require 'crafted-completion-config)
(require 'crafted-org-config)
(require 'crafted-ide-config)
(crafted-ide-eglot-auto-ensure-all)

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

(use-package markdown-mode
  :ensure t
  :mode ("README\\.md\\'" . gfm-mode)
  :init (setq markdown-command "multimarkdown")
  :bind (:map markdown-mode-map
              ("C-c C-e" . markdown-do)))

(setq font-use-system-font nil)
(add-to-list 'default-frame-alist '(font . "Iosevka-16"))
(add-to-list 'default-frame-alist '(internal-border-width . 0))
(dolist (frame (frame-list))
  (set-frame-parameter frame 'internal-border-width 0))
(when (display-graphic-p)
  (set-frame-font "Iosevka-16" nil t))

(use-package doric-themes
  :ensure
  :demand
  :config
  (setq doric-themes-to-toggle '(doric-light doric-dark)
        doric-themes-to-rotate doric-themes-collection)
  (doric-themes-select 'doric-dark))

(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))
(require 'my-modeline)

(require 'my-tray)
(keymap-set ewm-mode-map "s-i" #'my-tray)
(when (dbus-ignore-errors (dbus-ping :session dbus-service-dbus 500))
  (my-tray-start))

(tool-bar-mode -1)

(provide 'init)
