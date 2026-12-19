;;; won-mode.el --- Major mode for the WON Programming Language (v4.6.0 / 4.6.A) -*- lexical-binding: t; -*-

;; Author: KitiLab
;; Version: 4.6.0
;; Keywords: languages, won, lsp
;; URL: https://github.com/KitiLab/WON

;;; Commentary:
;; Provides syntax highlighting, indentation, build/run/seal commands, and
;; automatic Eglot / lsp-mode wiring to the native `won lsp` server.

;;; Code:

(defgroup won nil
  "Major mode for editing WON source files."
  :group 'languages)

(defcustom won-binary "won"
  "Path to the native `won` CLI binary."
  :type 'string
  :group 'won)

(defcustom wonc-binary "wonc"
  "Path to the native `wonc` compiler binary."
  :type 'string
  :group 'won)

(defconst won-font-lock-keywords
  (list
   '("//.*$" . font-lock-comment-face)
   '("#import\\b\\|@[A-Za-z_][A-Za-z0-9_]*" . font-lock-preprocessor-face)
   '("\\b\\(fn\\|pub\\|struct\\|enum\\|trait\\|impl\\|type\\|let\\|var\\|mut\\|const\\|import\\|from\\|as\\|if\\|elif\\|else\\|while\\|for\\|in\\|match\\|return\\|break\\|continue\\|spawn\\|scope\\|and\\|or\\|not\\)\\b" . font-lock-keyword-face)
   '("\\bunsafe\\b" . font-lock-warning-face)
   '("\\b\\(i8\\|i16\\|i32\\|i64\\|u8\\|u16\\|u32\\|u64\\|isize\\|usize\\|f32\\|f64\\|bool\\|str\\|unit\\|String\\|Vec\\|ByteBuf\\|I64Buf\\|HashMap\\|HashMapI64\\|HashSetI64\\|DequeI64\\|MinHeapI64\\|BitSet\\|BufWriter\\|SecretVault\\|Option\\|Result\\|Arena\\|Mutex\\|Scope\\|AtomicI64\\|SpscI64\\)\\b" . font-lock-type-face)
   '("\\b\\(true\\|false\\|None\\)\\b" . font-lock-constant-face)
   '("\\b\\([A-Za-z_][A-Za-z0-9_]*\\)\\s-*(" 1 font-lock-function-name-face)))

(defun won-build-current-file ()
  "Compile the current .won buffer with `wonc build`."
  (interactive)
  (when buffer-file-name
    (let ((out (file-name-sans-extension buffer-file-name)))
      (compile (format "%s build -o %s %s"
                       (shell-quote-argument wonc-binary)
                       (shell-quote-argument out)
                       (shell-quote-argument buffer-file-name))))))

(defun won-run-current-file ()
  "Compile and run the current .won buffer."
  (interactive)
  (when buffer-file-name
    (let ((out (concat "/tmp/" (file-name-base buffer-file-name))))
      (compile (format "%s build -o %s %s && %s"
                       (shell-quote-argument wonc-binary)
                       (shell-quote-argument out)
                       (shell-quote-argument buffer-file-name)
                       (shell-quote-argument out))))))

;;;###autoload
(define-derived-mode won-mode prog-mode "WON"
  "Major mode for editing WON Programming Language source files."
  (setq-local comment-start "// ")
  (setq-local comment-end "")
  (setq-local tab-width 4)
  (setq-local indent-tabs-mode nil)
  (setq-local font-lock-defaults '(won-font-lock-keywords)))

;;;###autoload
(add-to-list 'auto-mode-alist '("\\.won\\'" . won-mode))

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs `(won-mode . (,won-binary "lsp"))))

(provide 'won-mode)
;;; won-mode.el ends here
