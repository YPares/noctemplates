#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/tuicr"
config_file="$config_dir/config.toml"
theme_file="$config_dir/themes/noctalia.toml"
syntax_file="$config_dir/themes/noctalia.tmTheme"
# Keep both in sync with undo.sh.
marker="# managed by noctalia - do not touch"
state_file="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/tuicr-original-theme.toml"

if [ ! -f "$config_file" ]; then
    echo "Error: tuicr config not found at $config_file" >&2
    echo "Create it (or run tuicr once), then reapply the theme." >&2
    exit 1
fi

if [ ! -f "$theme_file" ] || [ ! -f "$syntax_file" ]; then
    echo "Error: rendered tuicr theme files not found in $config_dir/themes" >&2
    exit 1
fi

mkdir -p "$(dirname "$state_file")"
tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT

# Set the root `theme` key to "noctalia", which wins over any theme_dark /
# theme_light pair. A line carrying the marker is left alone; the line it
# replaced is saved for undo.sh.
awk -v marker="$marker" -v state_file="$state_file" '
    BEGIN {
        in_root = 1
        found = 0
        inserted = 0
        managed = 0
        original = ""
        pending_blanks = ""
    }

    function emit_theme() {
        print "theme = \"noctalia\" " marker
        inserted = 1
    }

    function flush_blanks() {
        if (pending_blanks != "") {
            printf "%s", pending_blanks
            pending_blanks = ""
        }
    }

    {
        if (!in_root) {
            print
            next
        }

        if ($0 ~ /^[[:space:]]*\[/) {
            in_root = 0
            if (!found && !inserted) {
                emit_theme()
            }
            flush_blanks()
            print
            next
        }

        if ($0 ~ /^[[:space:]]*$/) {
            pending_blanks = pending_blanks $0 "\n"
            next
        }

        if ($0 ~ /^[[:space:]]*theme[[:space:]]*=/) {
            flush_blanks()
            found = 1
            if (index($0, marker) > 0) {
                managed = 1
                print
            } else {
                original = original $0 "\n"
                emit_theme()
            }
            next
        }

        flush_blanks()
        print
    }

    END {
        if (in_root && !found && !inserted) {
            emit_theme()
        }
        flush_blanks()

        if (!managed) {
            printf "%s", original > state_file
            close(state_file)
        }
    }
' "$config_file" > "$tmp_file"

# Write through a symlink instead of replacing it via mv.
if ! cmp -s "$config_file" "$tmp_file"; then
    cat "$tmp_file" > "$config_file"
fi
