{
  programs.tmux = {
      enable = true;
      extraConfig = ''
        # Set true color
        set-option -sa terminal-overrides ",xterm*:Tc"
        set -g mouse on

        # Set prefix
        unbind C-b
        set -g prefix C-b

        # Shift Alt vim keys to switch windows
        bind -n M-H previous-window
        bind -n M-L next-window

        # Start windows and panes at 1, not 0
        set -g base-index 1
        set -g pane-base-index 1
        set-window-option -g pane-base-index 1
        set-option -g renumber-windows on

        # List of plugins
        set -g @plugin 'tmux-plugins/tpm'
        set -g @plugin 'tmux-plugins/tmux-sensible'
        set -g @plugin "janoamaral/tokyo-night-tmux"
        # set -g @plugin 'dreamsofcode-io/catppuccin-tmux'
        set -g @plugin 'tmux-plugins/tmux-yank'
        set -g @plugin 'tmux-plugins/tmux-resurrect'
        set -g @plugin 'christoomey/vim-tmux-navigator'


        # set vi-mode
        set-window-option -g mode-keys vi
        # keybindings
        bind-key -T copy-mode-vi v send-keys -X begin-selection
        bind-key -T copy-mode-vi C-v send-keys -X rectangle-toggle
        bind-key -T copy-mode-vi y send-keys -X copy-selection-and-cancel

        # Open panes in current directory
        bind '"' split-window -v -c "#{pane_current_path}"
        bind % split-window -h -c "#{pane_current_path}"

        # Address vim mode switching delay (http://superuser.com/a/252717/65504)
        set -s escape-time 0

        # Increase scrollback buffer size from 2000 to 50000 lines
        set -g history-limit 50000

        # Increase tmux messages display duration from 750ms to 4s
        set -g display-time 4000

        # Refresh 'status-left' and 'status-right' more often, from every 15s to 5s
        set -g status-interval 5

        # # (OS X) Fix pbcopy/pbpaste for old tmux versions (pre 2.6)
        # set -g default-command "reattach-to-user-namespace -l $SHELL"

        # Upgrade $TERM
        set -g default-terminal "screen-256color"

        # Emacs key bindings in tmux command prompt (prefix + :) are better than
        # vi keys, even for vim users
        set -g status-keys emacs

        # Focus events enabled for terminals that support them
        set -g focus-events on

        # Super useful when using "grouped sessions" and multi-monitor setup
        setw -g aggressive-resize on

        # tmux-resurrect

        # turn on capturing text from each pane
        set -g @resurrect-capture-pane-contents 'on'
        # how many lines to grab from each pane’s scrollback (default is 200)
        set -g @resurrect-capture-pane-contents-lines '1000'
        # turn on capturing text from each pane
        set -g @resurrect-capture-pane-contents 'on'
        # how many lines to grab from each pane’s scrollback (default is 200)
        set -g @resurrect-capture-pane-contents-lines '1000'

        # tell resurrect to (attempt to) save & restore vim sessions
        # if you use real Vim8+ with client/server, use 'vim'
        # if you’ve set up neovim-remote (nvr) or --listen, use 'nvim'
        # set ‑g @resurrect-strategy-vim 'nvim'

        # example: save SSH agent socket so ssh-agent survives restore
        set -g @resurrect-save-environment 'SSH_AUTH_SOCK'
        # example: dump your shell history out to a file
        set -g @resurrect-shell-command 'history ‑w ~/.tmux_shell_history'

        bind C-s run-shell '~/.tmux/plugins/tmux-resurrect/scripts/save.sh'
        bind C-r run-shell '~/.tmux/plugins/tmux-resurrect/scripts/restore.sh'

        # Initialize TMUX plugin manager (keep this line at the very bottom of tmux.conf)
        run '~/.tmux/plugins/tpm/tpm'
    '';
  };
}
