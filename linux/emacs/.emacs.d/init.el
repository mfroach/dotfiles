(require 'package)

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (and custom-file
           (file-exists-p custom-file))
  (load custom-file nil :nomessage))

(defun my-ewm-paste ()
  "Insert Wayland clipboard text without adding it to the kill ring."
  (interactive "*")
  (insert
   (with-temp-buffer
     (let ((coding-system-for-read 'utf-8-unix))
       (unless (eq 0 (call-process "wl-paste" nil '(t nil) nil
                                   "--no-newline" "--type" "text"))
         (user-error "No clipboard text available")))
     (buffer-string))))

(defun my-ewm-clipboard-keys ()
  "Translate Super+C and Super+V directly in the focused Wayland client."
  (setq-local ewm-surface-emulate-keys
              (if (equal ewm-surface-app "com.mitchellh.ghostty")
                  '(("s-c" . "C-S-c") ("s-v" . "C-S-v")
                    (kill-ring-save . "C-S-c") (yank . "C-S-v"))
                '(("s-c" . "C-c") ("s-v" . "C-v")))))

(defun my-ewm-brightness (direction)
  "Adjust the focused monitor by ten percentage points in DIRECTION."
  (let* ((output (ewm--frame-output (ewm--focused-frame)))
         (model (pcase output
                  ("HDMI-A-1" "ASUS VG27V")
                  ("DP-1" "S200HQL")
                  (_ (user-error "Unknown monitor %s" output))))
         (name (concat "brightness-" output)))
    ;; Holding the key can repeat faster than a monitor responds.
    (unless (get-process name)
      (make-process
       :name name
       :command (list "ddcutil" "--model" model "setvcp" "10" direction "10")
       :noquery t
       :sentinel (lambda (process _event)
                   (unless (zerop (process-exit-status process))
                     (message "Brightness adjustment failed for %s"
                              (process-name process))))))))

(defun my-ewm-brightness-up ()
  (interactive)
  (my-ewm-brightness "+"))

(defun my-ewm-brightness-down ()
  (interactive)
  (my-ewm-brightness "-"))

(use-package ewm
  :demand t
  :load-path "~/src/ewm/lisp"
  :custom
  (ewm-output-config '(("DP-1" :width 1920 :height 1080)))
  :config
  ;; EWM receives text without source metadata, including password manager copies.
  (advice-add 'ewm--handle-selection-changed :override #'ignore)
  (keymap-set ewm-mode-map "s-v" #'my-ewm-paste)
  (keymap-set ewm-mode-map "s-d" #'consult-buffer)
  (keymap-set ewm-mode-map "s-x" #'ewm-launch-app)
  (keymap-set ewm-mode-map "<MonBrightnessUp>"
              (ewm-key #'my-ewm-brightness-up :fullscreen :repeat))
  (keymap-set ewm-mode-map "<MonBrightnessDown>"
              (ewm-key #'my-ewm-brightness-down :fullscreen :repeat))
  (keymap-set ewm-mode-map "s-<f5>"
              (ewm-key #'my-ewm-brightness-down :fullscreen :repeat))
  (keymap-set ewm-mode-map "s-<f6>"
              (ewm-key #'my-ewm-brightness-up :fullscreen :repeat))
  (add-hook 'ewm-update-app-hook #'my-ewm-clipboard-keys)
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
(add-to-list 'default-frame-alist '(font . "Iosevka-15"))
(add-to-list 'default-frame-alist '(internal-border-width . 0))
(dolist (frame (frame-list))
  (set-frame-parameter frame 'internal-border-width 0))
(when (display-graphic-p)
  (set-frame-font "Iosevka-15" nil t))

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
