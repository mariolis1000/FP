# Fish placeholder for the `fp` function.
# Do NOT run this file directly: it is not a standalone script.
# Copy the function below into ~/.config/fish/config.fish, then reload with:
#   source ~/.config/fish/config.fish

function fp --description 'Run a Flatpak app by name or ID'
    if not set -q argv[1]; or test -z "$argv[1]"
        echo "usage: fp NAME [ARGS...]" >&2
        return 2
    end

    set -l id (
        flatpak list --app --columns=name,application |
            awk -F '\t' -v q="$argv[1]" '
                BEGIN { ql = tolower(q) }

                # Skip duplicate rows for the same app ID.
                seen[$2]++ { next }

                {
                    nl = tolower($1)
                    il = tolower($2)

                    if (nl == ql || il == ql) {
                        ex[++ne] = $2
                        exn[ne] = $1
                    } else if (index(nl, ql) || index(il, ql)) {
                        pa[++np] = $2
                        pan[np] = $1
                    }
                }

                END {
                    if (ne == 1) { print ex[1]; exit 0 }
                    if (ne > 1) {
                        printf "fp: ambiguous: %s\n", q > "/dev/stderr"
                        for (i = 1; i <= ne; i++)
                            printf "  %-36s %s\n", ex[i], exn[i] > "/dev/stderr"
                        exit 2
                    }
                    if (np == 1) { print pa[1]; exit 0 }
                    if (np > 1) {
                        printf "fp: several matches for %s:\n", q > "/dev/stderr"
                        for (i = 1; i <= np; i++)
                            printf "  %-36s %s\n", pa[i], pan[i] > "/dev/stderr"
                        exit 2
                    }
                    printf "fp: no match: %s\n", q > "/dev/stderr"
                    exit 3
                }
            '
    )
    or return

    flatpak run "$id" $argv[2..]
end
