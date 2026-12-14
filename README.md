# FP

`fp` is a Bash and Fish helper that launches an installed Flatpak app by its human-readable name — or by its ID — so you do not have to remember `org.something.App`.

If `fzf` is installed, `fp` also works as a fuzzy picker when a lookup is ambiguous, has no direct match, or when you give it no name at all.

> **Interactive picker (requires `fzf`):** run `fp` with no arguments. If you want fuzzy queries to always ask for confirmation, remove `--select-1` from `_fp_pick_app`.

## Install

From a clone of this repo:

```sh
./install.sh bash   # or: fish / both / auto
```

The script appends a guarded `source ...` line to the matching config file, so running it twice will not duplicate the entry. Reload with `source ~/.bashrc` or `source ~/.config/fish/config.fish`.

## Manual install

The files in this repo are **placeholders**, not runnable scripts. Do not execute `fp.bash` or `fp.fish` directly. Copy the function from the matching file into your shell's config file.

### Bash

1. Copy the entire contents of `fp.bash` into `~/.bashrc`.
2. Reload Bash:

   ```bash
   source ~/.bashrc
   ```

3. Use it:

   ```bash
   fp
   fp gimp
   fp "visual studio code"
   fp vlc ~/movie.mp4
   fp org.gimp.GIMP
   ```

### Fish

1. Copy the entire contents of `fp.fish` into `~/.config/fish/config.fish`.
   Create the directory and file first if they do not exist:

   ```fish
   mkdir -p ~/.config/fish
   touch ~/.config/fish/config.fish
   ```

2. Reload Fish:

   ```fish
   source ~/.config/fish/config.fish
   ```

3. Use it:

   ```fish
   fp
   fp gimp
   fp "visual studio code"
   fp vlc ~/movie.mp4
   fp org.gimp.GIMP
   ```

## Behavior

- Exact name matches beat partial matches.
- The full Flatpak ID can also be used.
- Duplicate rows for the same ID, such as user and system installs, are ignored.
- If several different apps match, `fp` prints the candidates instead of guessing.
- The first argument is the name or ID; everything after it is passed to the app, so `fp gimp ~/pic.png` works.
- Quote multi-word app names: `fp "visual studio code"`.

Note: deduplication is by app ID only. If you intentionally have multiple branches of the same app installed, launching by ID alone may require `flatpak run --branch=...`.

## Optional fzf integration

If `fzf` is installed, `fp` uses it only when an exact or unique substring match has not already settled on one app.

- An exact or unique name/ID still launches directly, with no picker.
- An ambiguous or no-direct-match lookup opens `fzf`, pre-filled with what you typed.
- Running `fp` with no arguments opens the full picker.

Details:

- `fp gimp` is exact, so it launches immediately without invoking `fzf`.
- `fp gmip` has no exact/substring match, so `fzf` fuzzy-filters the deduplicated `Name<TAB>ID` list using `gmip` as the initial query and finds GIMP.
- `fzf` searches the whole line, including the ID, so a short query can also match ID text.
- `fzf` is called with `--select-1`: if the fuzzy query leaves exactly one result, that result launches immediately and you may never see the picker. If several results remain, the interactive picker appears.
- To get the interactive picker every time, run `fp` with no arguments. You can also remove `--select-1` from `_fp_pick_app` if you always want to confirm fuzzy matches.
- Enter launches the selected app; Esc or Ctrl-C cancels.

If `fzf` is not installed, behavior is unchanged.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
