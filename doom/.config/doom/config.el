(use-package doom-themes
  :ensure t
  :config
  (load-theme 'doom-miramare t)
  (doom-themes-visual-bell-config))
(setq doom-theme 'doom-miramare)

(rainbow-mode -1)

(setq doom-font (font-spec :family "Google Sans CodE"  :size 16 :weight 'semi-bold)
      doom-variable-pitch-font (font-spec :family "Liga SFMono Nerd Font" :size 13 :weight 'regular))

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

(defun my/keepass-mode-cli (command path &rest options)
  "Run KeePassXC COMMAND on PATH with OPTIONS, passing the password on stdin."
  (let ((database keepass-mode-db)
        (password keepass-mode-password)
        (cli (expand-file-name "~/.local/bin/keepassxc-cli")))
    (with-temp-buffer
      (insert password "\n")
      (let ((status (apply #'call-process-region
                           (point-min) (point-max) cli t '(t nil) nil
                           command "--quiet"
                           (append options (list database)
                                   (unless (equal path "") (list path))))))
        (unless (eq status 0)
          (user-error "KeePassXC could not %s the database or entry" command))
        (buffer-string)))))

(defun my/keepass-mode-entries (group)
  (split-string (my/keepass-mode-cli "ls" group) "\n" t))

(defun my/keepass-mode-entry (entry)
  (my/keepass-mode-cli "show" entry))

(defun my/keepass-mode-field (field entry)
  (string-remove-suffix "\n"
                        (my/keepass-mode-cli "show" entry "--attributes" field)))

(after! keepass-mode
  (advice-add 'keepass-mode-get-entries :override #'my/keepass-mode-entries)
  (advice-add 'keepass-mode-get-entry :override #'my/keepass-mode-entry)
  (advice-add 'keepass-mode-get :override #'my/keepass-mode-field))

(after! evil
  (evil-set-initial-state 'keepass-mode 'emacs))

(defun my/keepassxc-open (database)
  "Browse a local KeePass DATABASE with keepass-mode."
  (interactive (list (read-file-name "KeePass database: " nil nil t)))
  (when (or (file-remote-p database) (not (file-regular-p database)))
    (user-error "Select a local KeePass database file"))
  (require 'keepass-mode)
  (let* ((database (file-truename database))
         (name (format "*KeePass: %s*" database))
         (buffer (or (get-buffer name) (get-buffer-create name))))
    (condition-case err
        (with-current-buffer buffer
          (unless (eq major-mode 'keepass-mode)
            (setq-local buffer-file-truename database)
            (keepass-mode)))
      ((error quit)
       (kill-buffer buffer)
       (signal (car err) (cdr err))))
    (pop-to-buffer buffer)))

(map! :leader
      :desc "Browse KeePass database" "k k" #'my/keepassxc-open)
