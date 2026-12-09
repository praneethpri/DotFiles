(use-package doom-themes
  :ensure t
  :config
  (load-theme 'doom-miramare t)
  (doom-themes-visual-bell-config))
(setq doom-theme 'doom-miramare)

(rainbow-mode -1)

(setq doom-font (font-spec :family "Google Sans CodE"  :size 16 :weight 'semi-bold)
      doom-variable-pitch-font (font-spec :family "Liga SFMono Nerd Font" :size 13 :weight 'regular))

(when (modulep! :ui tabs)
  (defun my/new-buffer-tab ()
    "Create and switch to a blank buffer for Centaur Tabs."
    (interactive)
    (switch-to-buffer (generate-new-buffer "Untitled")))

  (map! :leader
        (:prefix ("T" . "buffer tabs")
         :desc "New buffer tab" "t" #'my/new-buffer-tab
         :desc "Next buffer tab" "n" #'centaur-tabs-forward
         :desc "Previous buffer tab" "p" #'centaur-tabs-backward
         :desc "Close current buffer tab" "c" #'kill-current-buffer)))

(setq display-line-numbers-type t)

(setq select-enable-clipboard t)

(show-paren-mode 1)

(global-auto-revert-mode 1)

(after! evil
  (evil-ex-define-cmd "q" #'kill-current-buffer))

(after! evil
  (evil-ex-define-cmd "wq" #'kill-buffer--possibly-save))

(after! evil
  (define-key evil-normal-state-map (kbd "ZZ") #'save-buffer))

(map! "<mouse-3>" #'clipboard-kill-ring-save)

(editorconfig-mode 1)

(setq epg-pinentry-mode 'loopback)

(add-to-list 'load-path "~/.config/doom/Scripts/")

(after! eshell
  (load (concat doom-user-dir "Scripts/run.el")))

(add-hook! 'after-change-major-mode-hook #'+word-wrap-mode)

(set-fontset-font t 'sinhala (font-spec :family "Noto Sans Sinhala"))

(set-char-table-range composition-function-table
                      '(#x0D80 . #x0DFF)
                      (list (vector "[\x0D80-\x0DFF]+" 0 'font-shape-gstring)))

(setq org-directory "~/org/")

(after! dirvish
  (setq dirvish-attributes
        '(vc-state-icon file-slots icons file-size)))

(setq dired-dwim-target t)

(with-eval-after-load 'dired
  (require 'dired-x)
  (setq dired-guess-shell-alist-user
        '(("\\.odt\\'" "libreoffice"))))

(setq vterm-shell "/usr/bin/fish")

(add-hook 'vterm-mode-hook (lambda () (display-line-numbers-mode -1)))

(map! :leader
      :desc "Opening VTerm" "v t" #'+vterm/here)

(map! :leader
      :desc "Opening Eshell" "v e" #'eshell)

(after! org
  (org-babel-do-load-languages
   'org-babel-do-load-languages
   '((js . t))))

(after! eglot
  (add-to-list 'eglot-server-programs
               '((typescript-tsx-mode typescript-mode js-mode js-ts-mode tsx-ts-mode)
                 . ("/home/priyankara/.config/nvm/versions/node/v26.2.0/bin/tsc" "--lsp" "--stdio"))))

(add-to-list 'auto-mode-alist '("\\.mjml\\'" . web-mode))
(setq web-mode-content-types-alist '(("xml" . "\\.mjml\\'")))

(org-babel-do-load-languages
 'org-babel-load-languages
 '((yaml . t)
   (shell . t)))

(use-package! jira
  :config
  (setq jira-base-url "https://simplyxity.atlassian.net"
        jira-api-version 3))

(use-package! codex
  :commands codex
  :init
  (setq codex-terminal-backend 'vterm))

(map! :leader
      :desc "Open Codex" "v c" #'codex)

(defvar my/keepassxc-default-database nil
  "Local KeePass database to open when invoked without a prefix argument.")

(load (expand-file-name "local.el" doom-user-dir) 'noerror 'nomessage)

(defun my/keepass-mode-cli (command path &rest options)
  "Run KeePassXC COMMAND on PATH with OPTIONS, passing the password on stdin."
  (let ((database keepass-mode-db)
        (password (read-passwd "KeePass master password: "))
        (cli (expand-file-name "~/.local/bin/keepassxc-cli")))
    (unwind-protect
      (with-temp-buffer
        (insert password "\n")
        (let ((status (apply #'call-process-region
                             (point-min) (point-max) cli t '(t nil) nil
                             command "--quiet"
                             (append options (list database)
                                     (unless (equal path "") (list path))))))
          (unless (eq status 0)
            (user-error "KeePassXC could not %s the database or entry" command))
          (buffer-string)))
      (clear-string password))))

(defun my/keepass-mode-entries (group)
  (split-string (my/keepass-mode-cli "ls" group) "\n" t))

(defun my/keepass-mode-entry (entry)
  (my/keepass-mode-cli "show" entry))

(defun my/keepass-mode-field (field entry)
  (string-remove-suffix "\n"
                        (my/keepass-mode-cli "show" entry "--attributes" field)))

(defun my/keepass-mode-refresh ()
  "Reload the current group from the database file."
  (interactive)
  (keepass-mode-open))

(defun my/keepass-mode-copy (field)
  "Copy FIELD to the clipboard without adding it to the kill ring."
  (let ((entry (aref (tabulated-list-get-entry) 0)))
    (when (keepass-mode-is-group-p entry)
      (user-error "Select an entry to copy"))
    (gui-set-selection 'CLIPBOARD (keepass-mode-get field entry))
    (message "Copied to clipboard")))

(after! keepass-mode
  (add-to-list 'doom-real-buffer-modes 'keepass-mode)
  (after! evil
    (evil-define-key* 'emacs keepass-mode-map
      (kbd doom-leader-key) #'doom/leader
      (kbd "C-w") #'evil-window-map))
  (advice-add 'keepass-mode-ask-password :override (lambda () ""))
  (advice-add 'keepass-mode-copy :override #'my/keepass-mode-copy)
  (define-key keepass-mode-map (kbd "g") #'my/keepass-mode-refresh)
  (advice-add 'keepass-mode-get-entries :override #'my/keepass-mode-entries)
  (advice-add 'keepass-mode-get-entry :override #'my/keepass-mode-entry)
  (advice-add 'keepass-mode-get :override #'my/keepass-mode-field))

(after! evil
  (evil-set-initial-state 'keepass-mode 'emacs))

(defun my/keepassxc-open (database)
  "Browse a local KeePass DATABASE.  With a prefix argument, prompt for it."
  (interactive
   (list (if (and (not current-prefix-arg)
                  my/keepassxc-default-database
                  (file-regular-p my/keepassxc-default-database))
             my/keepassxc-default-database
           (read-file-name "KeePass database: " nil nil t))))
  (when (or (file-remote-p database) (not (file-regular-p database)))
    (user-error "Select a local KeePass database file"))
  (require 'keepass-mode)
  (let* ((database (file-truename database))
         (name (format "*KeePass: %s*" database))
         (buffer (or (get-buffer name) (get-buffer-create name))))
    (condition-case err
        (with-current-buffer buffer
          (if (eq major-mode 'keepass-mode)
              (my/keepass-mode-refresh)
            (setq-local buffer-file-truename database)
            (keepass-mode)))
      ((error quit)
       (kill-buffer buffer)
       (signal (car err) (cdr err))))
    (switch-to-buffer buffer)))

(map! :leader
      :desc "Browse KeePass database" "k k" #'my/keepassxc-open)
