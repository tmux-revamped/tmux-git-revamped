Source common.tape
Output hero.gif
Hide
Type "tmux -L revamped-screens attach -t demo"
Enter
Sleep 1.5s
Show
Sleep 5s
Screenshot status.png
Sleep 1s
Hide
Type "cd ../clean"
Enter
Sleep 700ms
Show
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "prefix M-v, Enter"
Enter
Show
Ctrl+B
Escape
Type@1ms "v"
Sleep 1500ms
Screenshot menu.png
Sleep 1s
Enter
Sleep 3s
Hide
Type "cd ../app"
Enter
Sleep 700ms
Show
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "prefix M-v"
Enter
Show
Ctrl+B
Escape
Type@1ms "v"
Sleep 2s
Screenshot dirty.png
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Enter
Sleep 300ms
Type "cd ../merge"
Enter
Sleep 700ms
Show
Sleep 3500ms
Screenshot state.png
Sleep 1s
Hide
Type "cd ../app"
Enter
Sleep 700ms
Show
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @git_revamped_icons nerd"
Enter
Show
Sleep 800ms
Type "tmux set -g @git_revamped_icons nerd"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 3500ms
Screenshot icons.png
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @git_revamped_icons ascii"
Enter
Show
Sleep 800ms
Type "tmux set -g @git_revamped_icons ascii"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 2s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g @git_revamped_render options"
Enter
Show
Sleep 800ms
Type "tmux set -g @git_revamped_render options"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1500ms
Hide
Ctrl+]
Sleep 300ms
Type@5ms "tmux set -g status-right #{git}"
Enter
Show
Sleep 800ms
Type "tmux set -g status-right '#{git}'"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 1s
Hide
Ctrl+]
Sleep 300ms
Type@5ms "git-revamped apply"
Enter
Show
Sleep 800ms
Type "git-revamped apply"
Hide
Ctrl+]
Sleep 300ms
Type@5ms "Enter"
Enter
Show
Enter
Sleep 5s
Screenshot options.png
Sleep 1s
