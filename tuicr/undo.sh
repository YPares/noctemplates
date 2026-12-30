#!/usr/bin/env bash
set -euo pipefail

config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/tuicr"
config_file="$config_dir/config.toml"
themes_dir="$config_dir/themes"
# Keep both in sync with apply.sh.
marker="# managed by noctalia - do not touch"
state_file="${XDG_STATE_HOME:-$HOME/.local/state}/noctalia/tuicr-original-theme.toml"

if [ -f "$config_file" ]; then
    tmp_file="$(mktemp "${config_file}.tmp.XXXXXX")"
    trap 'rm -f "$tmp_file"' EXIT

    # Restore the line apply.sh replaced (or remove the line when there was
    # none). Only a marked root theme key is touched.
    awk -v marker="$marker" -v state_file="$state_file" '
        BEGIN {
            while ((getline line < state_file) > 0) {
                original[++original_n] = line
            }
            close(state_file)
            restored = 0
        }

        index($0, marker) > 0 && $0 ~ /^[[:space:]]*theme[[:space:]]*=/ {
            if (!restored) {
                for (i = 1; i <= original_n; i++) {
                    print original[i]
                }
                restored = 1
            }
            next
        }

        { print }
    ' "$config_file" > "$tmp_file"

    if ! cmp -s "$config_file" "$tmp_file"; then
        cat "$tmp_file" > "$config_file"
    fi
fi

# Last, so a failed run above is retried with the saved line still available.
rm -f -- "$state_file"
rm -f -- "$themes_dir/noctalia.toml" "$themes_dir/noctalia.tmTheme"
