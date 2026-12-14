# FP

`fp` launches an installed Flatpak app by its human-readable name — or by its ID — so you do not have to remember `org.something.App`.

The files in this repo are **placeholders**, not runnable scripts. Do not execute `fp.bash` or `fp.fish` directly. Copy the function from the matching file into your shell's config file.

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
- Extra words are passed to the app when the full phrase is not a match, so `fp gimp ~/pic.png` works.
- Quote multi-word app names: `fp "visual studio code"`.

Note: deduplication is by app ID only. If you intentionally have multiple branches of the same app installed, launching by ID alone may require `flatpak run --branch=...`.

## License

BSD 3-Clause. See [LICENSE](LICENSE).
