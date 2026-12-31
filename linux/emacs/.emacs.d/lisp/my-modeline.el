;;; my-modeline.el --- Compact built-in mode line  -*- lexical-binding: t; -*-

(defun my-modeline-set-box-padding (&rest _)
  "Match the mode line border to the current theme."
  (dolist (face '(mode-line mode-line-active mode-line-inactive))
    (set-face-attribute face nil
                        :height (if (eq face 'mode-line) 1.0 0.8)
                        :box `(:line-width 6
                               :color ,(face-background face nil t))))
  (set-face-attribute 'mode-line-buffer-id nil :weight 'bold))

(my-modeline-set-box-padding)
(add-hook 'enable-theme-functions #'my-modeline-set-box-padding)
(add-hook 'disable-theme-functions #'my-modeline-set-box-padding)

(setq-default mode-line-format
              '("%e "
                (eldoc-mode-line-string (" " eldoc-mode-line-string " "))
                (meow-mode ("" meow-indicator " "))
                (buffer-read-only "▣ ")
                (:eval (when (buffer-modified-p)
                         (propertize "● " 'face 'warning)))
                mode-line-remote
                mode-line-buffer-identification
                "  %l:%c%n"
                (:eval (when (use-region-p)
                         (format "  %d chars" (- (region-end) (region-beginning)))))
                mode-line-format-right-align
                "  %p  " mode-name
                (vc-mode vc-mode)
                (flymake-mode flymake-mode-line-format)
                (mode-line-process ("  " mode-line-process))
                " "))

(require 'face-remap)

(defun my-modeline-small-minibuffer-font ()
  "Use a slightly smaller font for minibuffer prompts and echo messages."
  (face-remap-set-base 'default :height 0.9))

(add-hook 'minibuffer-setup-hook #'my-modeline-small-minibuffer-font)
(dolist (name '(" *Echo Area 0*" " *Echo Area 1*"))
  (with-current-buffer (get-buffer-create name)
    (my-modeline-small-minibuffer-font)))

(provide 'my-modeline)
;;; my-modeline.el ends here
