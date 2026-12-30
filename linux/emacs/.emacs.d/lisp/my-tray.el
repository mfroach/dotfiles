;;; my-tray.el --- Minibuffer system tray  -*- lexical-binding: t; -*-

(require 'dbus)
(require 'cl-lib)

(defconst my-tray--watcher "org.kde.StatusNotifierWatcher")
(defconst my-tray--path "/StatusNotifierWatcher")
(defconst my-tray--item "org.kde.StatusNotifierItem")
(defconst my-tray--menu "com.canonical.dbusmenu")
(defvar my-tray--items nil "Registered service/path pairs and their unique owners.")
(defvar my-tray--started nil)

(defun my-tray--publish ()
  (dbus-register-property
   :session my-tray--watcher my-tray--path my-tray--watcher
   "RegisteredStatusNotifierItems" :read
   (cons :array (or (mapcar #'car my-tray--items) '(:signature "s"))) nil t))

(defun my-tray--signal (name &rest args)
  (apply #'dbus-send-signal :session nil my-tray--path my-tray--watcher name args))

(defun my-tray--register (address)
  ;; Some clients send an object path, others send a bus name.
  (let* ((path-only (string-prefix-p "/" address))
         (service (if path-only (dbus-event-service-name last-input-event) address))
         (owner (if path-only service (dbus-get-name-owner :session service)))
         (id (if path-only (concat service address) (concat service "/StatusNotifierItem"))))
    (when (and owner (not (assoc id my-tray--items)))
      (push (cons id owner) my-tray--items)
      (my-tray--publish)
      (my-tray--signal "StatusNotifierItemRegistered" id)))
  :ignore)

(defun my-tray--owner-changed (name old new)
  (when (and (string-prefix-p ":" name) (string-empty-p new))
    (dolist (entry my-tray--items)
      (when (equal old (cdr entry))
        (setq my-tray--items (delq entry my-tray--items))
        (my-tray--publish)
        (my-tray--signal "StatusNotifierItemUnregistered" (car entry))))))

(defun my-tray-start ()
  "Provide a StatusNotifierWatcher when the session needs one."
  (unless (or my-tray--started (dbus-get-name-owner :session my-tray--watcher))
    (my-tray--publish)
    (dbus-register-property :session my-tray--watcher my-tray--path my-tray--watcher
                            "ProtocolVersion" :read :int32 0 nil t)
    (dbus-register-property :session my-tray--watcher my-tray--path my-tray--watcher
                            "IsStatusNotifierHostRegistered" :read t nil t)
    (dbus-register-method :session my-tray--watcher my-tray--path my-tray--watcher
                          "RegisterStatusNotifierItem" #'my-tray--register t)
    (dbus-register-method :session my-tray--watcher my-tray--path my-tray--watcher
                          "RegisterStatusNotifierHost" (lambda (_) :ignore) t)
    (when (eq (dbus-register-service :session my-tray--watcher :do-not-queue)
              :primary-owner)
      (setq my-tray--started t)
      (dbus-register-signal :session dbus-service-dbus dbus-path-dbus
                            dbus-interface-dbus "NameOwnerChanged"
                            #'my-tray--owner-changed)
      (my-tray--signal "StatusNotifierHostRegistered"))))

(defun my-tray--choose (prompt choices)
  "Select a value from CHOICES, distinguishing duplicate labels."
  (unless choices (user-error "No available tray actions"))
  (let ((table nil))
    (dolist (entry choices)
      (let ((label (car entry)) (index 1))
        (while (assoc label table)
          (setq label (format "%s (%d)" (car entry) (cl-incf index))))
        (push (cons label (cdr entry)) table)))
    (setq table (nreverse table))
    (cdr (assoc (completing-read prompt table nil t) table))))

(defun my-tray--menu-actions (service path parent)
  "Read one level of a D-Bus menu."
  (dbus-ignore-errors
    (dbus-call-method :session service path my-tray--menu "AboutToShow" :timeout 500 :int32 parent))
  (let* ((layout (cadr (dbus-call-method :session service path my-tray--menu
                                        "GetLayout" :timeout 1500 :int32 parent :int32 1
                                        '(:array "label" "type" "visible" "enabled"
                                                 "children-display"))))
         (actions nil))
    (dolist (child (nth 2 layout) (nreverse actions))
      (pcase-let* ((`(,id ,props ,children) (car child))
                   ;; Emacs can unwrap a variant inside a nested dictionary.
                   (get (lambda (key)
                          (let ((value (cadr (assoc key props))))
                            (if (consp value) (car value) value))))
                   (label (funcall get "label")))
        (when (and label (not (string-empty-p label))
                   (not (equal (funcall get "type") "separator"))
                   (cl-loop for key in '("enabled" "visible")
                            always (or (not (assoc key props)) (funcall get key))))
          (let ((submenu (or children (equal (funcall get "children-display") "submenu"))))
            (push (list (concat (replace-regexp-in-string "_\\(.\\)" "\\1" label)
                                (if submenu " ›" ""))
                        (if submenu 'submenu 'click) id)
                  actions)))))))

(defun my-tray ()
  "Choose a tray application and action in the minibuffer."
  (interactive)
  (let ((items (dbus-get-property :session my-tray--watcher my-tray--path
                                  my-tray--watcher "RegisteredStatusNotifierItems"))
        choices)
    (dolist (item items)
      (let* ((split (string-match "/" item))
             (service (substring item 0 split))
             (path (if split (substring item split) "/StatusNotifierItem"))
             (props (dbus-get-all-properties :session service path my-tray--item))
             (title (cdr (assoc "Title" props))))
        (push (list (if (and title (not (string-empty-p title))) title
                      (or (cdr (assoc "Id" props)) service))
                    service path (cdr (assoc "Menu" props)))
              choices)))
    (unless choices (user-error "No tray applications registered"))
    (pcase-let* ((`(,service ,path ,menu) (my-tray--choose "Tray: " choices))
                 (has-menu (and menu (not (member menu '("/" "/NO_DBUSMENU")))))
                 (actions (when has-menu (my-tray--menu-actions service menu 0)))
                 (methods (dbus-introspect-get-method-names :session service path my-tray--item)))
      ;; Indicators can expose only a menu, with no default activation.
      (when (or (member "Activate" methods) (and (null methods) (not has-menu)))
        (push '("Open" activate) actions))
      (let ((action (if has-menu (my-tray--choose "Action: " actions) (cdar actions))))
        (unless action (user-error "This application has no available tray actions"))
        (while (eq (car action) 'submenu)
          (setq action (my-tray--choose "Submenu: "
                                        (my-tray--menu-actions service menu (cadr action)))))
        (if (eq (car action) 'click)
            (dbus-call-method :session service menu my-tray--menu "Event"
                              :int32 (cadr action) "clicked" '(:variant :int32 0) :uint32 0)
          (dbus-call-method :session service path my-tray--item "Activate"
                            :int32 0 :int32 0))))))

(provide 'my-tray)
;;; my-tray.el ends here
