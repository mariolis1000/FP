# FP

`fp` launches an installed Flatpak app by its human-readable name — or by its ID — so you do not have to remember `org.something.App`.

The files in this repo are **placeholders**, not runnable scripts. Do not execute `fp.bash` or `fp.fish` directly. Copy the function from the matching file into your shell's config file.

If `fzf` is installed, `fp` also works as a fuzzy picker when a lookup is ambiguous, has no direct match, or when you give it no name at all.

## Bash

1. Copy the entire contents of `fp.bash` into `~/.bashrc`.
2. Reload Bash:

   ```bash
   source ~/.bashrc
   ```

3. Use it:

   ```bash
   fp gimp
   fp "visual studio code"
   fp vlc ~/movie.mp4
   fp org.gimp.GIMP
   ```

## Fish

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

If `fzf` is installed, `fp` uses it only when it needs help:

- An exact or unique name/ID still launches directly, with no picker.
- An ambiguous or no-direct-match lookup opens `fzf`, pre-filled with what you typed.
- Running `fp` with no arguments opens the full picker.
- Enter launches the selected app; Esc or Ctrl-C cancels.

If `fzf` is not installed, behavior is unchanged.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
