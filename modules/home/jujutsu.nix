{ pkgs-unstable, ... }:
{

  programs.jujutsu = {
    enable = true;
    package = pkgs-unstable.jujutsu;
    settings = {
      user = {
        email = "olivierbma@protonmail.com";
        name = "Olivier Bachand-Martinez";
      };
      revsets.log = "fork_point(trunk() | bookmarks())::";
      ui = {
        default-command = "log";
        diff-instructions = false;
        diff-editor = "emacs";
        merge-editor = "emacs";

      };
      merge-tools.emacs = {
        program = "emacs";
        edit-args = [
          "--eval"
          ''
            (progn (require 'ztree) (setq jj-diff-frame (selected-frame)) (ztree-diff "$left" "$right") (run-with-timer 0.2 nil (lambda () (switch-to-buffer "*left <--> right*"))) (add-hook 'ztree-view-on-quit-hook (defun jj-ztree-finish () (remove-hook 'ztree-view-on-quit-hook #'jj-ztree-finish) (when (frame-live-p jj-diff-frame) (delete-frame jj-diff-frame)))))
          ''
        ];
        diff-args = [
          "--eval"
          ''(progn (require 'ztree) (setq jj-diff-frame (selected-frame)) (ztree-diff "$left" "$right") (run-with-timer 0.2 nil (lambda () (switch-to-buffer "*left <--> right*"))) (add-hook 'ztree-view-on-quit-hook (defun jj-ztree-finish () (remove-hook 'ztree-view-on-quit-hook #'jj-ztree-finish) (when (frame-live-p jj-diff-frame) (delete-frame jj-diff-frame)))))''
        ];
        merge-args = [
          "--eval"
          ''(progn (require 'ediff) (setq jj-merge-frame (selected-frame)) (add-hook 'ediff-quit-hook (defun jj-ediff-finish () (remove-hook 'ediff-quit-hook #'jj-ediff-finish) (when (frame-live-p jj-merge-frame) (delete-frame jj-merge-frame)))) (ediff-merge-files-with-ancestor "$left" "$right" "$base" nil "$output"))''
        ];

      };
      aliases = {
        jira = [
          "util"
          "exec"
          "--"
          "bash"
          "-c"
          ''
            BOOKMARK=$(jj bookmark list -r @ | head -n 1 | awk '{print $1}')
              
              REGEX='(feature|bugfix|hotfix).*/([A-Z][A-Z0-9]+-[0-9]+)'
              
              if [[ $BOOKMARK =~ $REGEX ]]; then
                TICKET="''${BASH_REMATCH[2]}"
                CURRENT_DESC=$(jj log -r @ -T 'description.first_line()' --no-graph)
                
                if [[ ! "$CURRENT_DESC" =~ ^"$TICKET" ]]; then
                  jj desc -m "$TICKET: $CURRENT_DESC"
                  echo "Prepended $TICKET to description."
                  true
                else
                  echo "Description already has ticket or is a fixup."
                  true
                fi
              else
                echo "No Jira ID found in bookmark name '$BOOKMARK'."
                false
              fi
          ''
        ];
        check = [
          "util"
          "exec"
          "--"
          "bash"
          "-c"
          "pre-commit run --all-files && jj jira"
        ];
      };
    };
  };
}
