# Fish placeholder for the `fp` function.
# Do NOT run this file directly: it is not a standalone script.
# Copy the function below into ~/.config/fish/config.fish, then reload with:
#   source ~/.config/fish/config.fish
#
# If fzf is installed, fp uses it as a fuzzy picker when a lookup is
# ambiguous, has no direct match, or no name is given. Unique fuzzy
# results auto-launch via fzf's --select-1.

function _fp_list_apps
    flatpak list --app --columns=name,application |
        awk -F '\t' 'seen[$2]++ { next } { printf "%s\t%s\n", $1, $2 }'
end

function _fp_pick_app
    set -l q "$argv[1]"
    set -l picked (
        _fp_list_apps | fzf --query "$q" --delimiter \t --with-nth '1,2' \
            --select-1 --exit-0 --prompt 'fp> '
    )
    or return $status
    if test -z "$picked"
        return 1
    end

    set -l parts (string split \t -- "$picked")
    printf '%s\n' $parts[-1]
end

function fp --description 'Run a Flatpak app by name or ID'
    set -l have_fzf 0
    if type -q fzf
        set have_fzf 1
    end

    set -l q ""
    if set -q argv[1]
        set q "$argv[1]"
        set -e argv[1]
    end

    if test -z "$q"; and test $have_fzf -eq 0
        echo "usage: fp NAME [ARGS...]" >&2
        return 2
    end

    set -l st 0
    set -l id (
        flatpak list --app --columns=name,application |
            awk -F '\t' -v q="$q" -v quiet="$have_fzf" '
                BEGIN { ql = tolower(q); quiet = (quiet == 1) }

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
                        if (!quiet) {
                            printf "fp: ambiguous: %s\n", q > "/dev/stderr"
                            for (i = 1; i <= ne; i++)
                                printf "  %-36s %s\n", ex[i], exn[i] > "/dev/stderr"
                        }
                        exit 2
                    }
                    if (np == 1) { print pa[1]; exit 0 }
                    if (np > 1) {
                        if (!quiet) {
                            printf "fp: several matches for %s:\n", q > "/dev/stderr"
                            for (i = 1; i <= np; i++)
                                printf "  %-36s %s\n", pa[i], pan[i] > "/dev/stderr"
                        }
                        exit 2
                    }
                    if (!quiet)
                        printf "fp: no match: %s\n", q > "/dev/stderr"
                    exit 3
                }
            '
    )
    set st $status

    if test $st -eq 0
        flatpak run "$id" $argv
        return
    end

    if test $have_fzf -eq 1
        set id (_fp_pick_app "$q")
        or return $status
        flatpak run "$id" $argv
        return
    end

    return $st
end
