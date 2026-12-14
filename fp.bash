# Bash placeholder for the `fp` function.
# Do NOT run this file directly: it is not a standalone script.
# Copy the function below into your ~/.bashrc, then reload with:
#   source ~/.bashrc
#
# If fzf is installed, fp uses it as a fuzzy picker when a lookup is
# ambiguous, has no direct match, or no name is given. Unique fuzzy
# results auto-launch via fzf's --select-1.

_fp_list_apps() {
  flatpak list --app --columns=name,application |
    awk -F '\t' 'seen[$2]++ { next } { printf "%s\t%s\n", $1, $2 }'
}

_fp_pick_app() {
  local q="${1-}" picked
  picked=$(
    _fp_list_apps | fzf --query "$q" --delimiter $'\t' --with-nth '1,2' \
      --select-1 --exit-0 --prompt 'fp> '
  ) || return $?
  [[ -n $picked ]] || return 1
  printf '%s\n' "${picked##*$'\t'}"
}

fp() {
  local q="${1-}" id st=0 have_fzf=0
  command -v fzf >/dev/null 2>&1 && have_fzf=1

  if (( $# )); then
    shift
  fi

  if [[ -z $q ]] && (( ! have_fzf )); then
    echo "usage: fp NAME [ARGS...]" >&2
    return 2
  fi

  id=$(
    flatpak list --app --columns=name,application |
      awk -F '\t' -v q="$q" -v quiet="$have_fzf" '
        BEGIN { ql = tolower(q); quiet = (quiet == 1) }

        # Skip duplicate rows for the same app ID (user + system installs).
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
          if (ne == 1) {
            print ex[1]
            exit 0
          }

          if (ne > 1) {
            if (!quiet) {
              printf "fp: ambiguous: %s\n", q > "/dev/stderr"
              for (i = 1; i <= ne; i++)
                printf "  %-36s %s\n", ex[i], exn[i] > "/dev/stderr"
            }
            exit 2
          }

          if (np == 1) {
            print pa[1]
            exit 0
          }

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
  ) || st=$?

  if (( st == 0 )); then
    flatpak run "$id" "$@"
    return
  fi

  if (( have_fzf )); then
    id=$(_fp_pick_app "$q") || return $?
    flatpak run "$id" "$@"
    return
  fi

  return "$st"
}
