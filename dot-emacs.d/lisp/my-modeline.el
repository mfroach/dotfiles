;;; my-modeline.el --- mood-line customization  -*- lexical-binding: t; -*-

(require 'mood-line)

(setq mood-line-glyph-alist mood-line-glyphs-unicode)

(setq mood-line-format
      (mood-line-defformat
       :left
       (((mood-line-segment-modal)           . " ")
        ((mood-line-segment-buffer-status)   . " ")
        ((mood-line-segment-buffer-name)     . "  ")
        ((mood-line-segment-cursor-position) . "  ")
        ((mood-line-segment-region)          . " "))
       :right
       (((mood-line-segment-scroll)          . "  ")
        ((mood-line-segment-major-mode)      . "  ")
        ((mood-line-segment-vc)              . "  ")
        ((mood-line-segment-checker)         . "  ")
        ((mood-line-segment-process)         . " "))))

(set-face-attribute 'mode-line nil
                    :box '(:line-width 6 :color "#21242b"))
(set-face-attribute 'mode-line-inactive nil
                    :box '(:line-width 6 :color "#1c1f24"))
(set-face-attribute 'mood-line-buffer-name nil :weight 'bold)

(mood-line-mode 1)

(provide 'my-modeline)
;;; my-modeline.el ends here
