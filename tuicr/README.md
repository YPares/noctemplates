# tuicr

Applies Noctalia colors to [tuicr](https://github.com/agavra/tuicr)'s interface and syntax-highlighted diffs.

## Setup

Tested with tuicr 0.31.0.

1. Install tuicr and make sure `$XDG_CONFIG_HOME/tuicr/config.toml` (`~/.config/tuicr/config.toml` by default) exists. An empty file is enough; the hook fails if the file is missing.
2. Enable **tuicr** in **Noctalia Settings -> Templates**.

The template writes:

- `$XDG_CONFIG_HOME/tuicr/themes/noctalia.toml`: the UI palette.
- `$XDG_CONFIG_HOME/tuicr/themes/noctalia.tmTheme`: the syntax-highlighting theme referenced by the palette.

## Setup and hook

The Bash post-hook sets the root `theme = "noctalia"` key in `$XDG_CONFIG_HOME/tuicr/config.toml` so tuicr selects the generated theme. The key is marked with a trailing comment. An existing root `theme` line is replaced in place; when the key is missing it is inserted before the first TOML section, or appended when the file has no sections. `theme_dark` and `theme_light` are left untouched, and `theme` takes precedence over them in tuicr.

The hook writes through config symlinks and only rewrites the file when it changes. No backup is created; the replaced line (or its absence) is saved in `$XDG_STATE_HOME/noctalia/tuicr-original-theme.toml` so disabling the template restores it exactly.

Disabling the template runs `undo.sh`, which restores the original `theme` line, removes the saved state, and deletes the two generated theme files. It is a no-op when there is nothing to revert.

tuicr reads its config and theme at startup, so restart a running tuicr instance to see the new colors.
