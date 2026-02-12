# Motivation

Needed a todo scratchpad for my niri setup

# Installation

## Niri

### `config.kdl`

`spawn-sh-at-startup "qs -c ~/Projects/personal/dotfiles/.config/quickshell/todo_scratchpad/quickshell/todo_scratchpad"`

### `binds.kdl`

```kdl

binds {
    Mod+D {spawn "kitten" "quick-access-terminal" "--detach";}
    Mod+Z hotkey-overlay-title="Todo Scratchpad" {
      spawn-sh "qs -c ~/Projects/personal/dotfiles/.config/quickshell/todo_scratchpad/quickshell/todo_scratchpad ipc call todo_scratchpad toggle";
    }
}
```

## Others

Others you can just use a special workspace or scratchpad impl
