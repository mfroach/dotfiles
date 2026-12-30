;;; my-modeline.el --- Compact built-in mode line  -*- lexical-binding: t; -*-

(defun my-modeline-set-box-padding (&rest _)
  "Match the mode line border to the current theme."
  (dolist (face '(mode-line mode-line-active mode-line-inactive))
    (set-face-attribute face nil
                        :height (if (eq face 'mode-line) 1.0 0.9)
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

(provide 'my-modeline)
;;; my-modeline.el ends here
