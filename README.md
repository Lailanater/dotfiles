# dotfiles

Deployed with [mise](https://mise.jdx.dev). `global-mise/` is mise's global config (`~/.config/mise` links to it), and its `conf.d/` declares where every file goes:

- `global-mise/config.toml`: settings, tools and tasks
- `global-mise/conf.d/dotfiles.toml`: home files
- `global-mise/conf.d/system.toml`: system files

Each top-level folder is one application (`nvim/`, `zsh/`, `gaming/`, ...). Where its files go is set in `global-mise/conf.d/`, not by the folder layout.

- **Home files** are `[dotfiles]` entries, symlinked into `~`.
- **System files** (`gaming/`, `ananicy/`, `razer/`, `scx/`) are `[bootstrap.files]` entries, installed as root-owned copies.

## Quickstart

```shell
mise bootstrap --from https://github.com/Lailanater/dotfiles.git --from-dir ~/dotfiles --config-dir global-mise
```

This clones the repo to `~/dotfiles`, links `~/.config/mise` to `~/dotfiles/global-mise`, then runs the full bootstrap. The system files need sudo, so mise asks for it when it gets to them.

To pull and re-apply later:

```shell
mise bootstrap --update
```

#### Home files only, without sudo

On a machine where you only want the home files (e.g. a Steam Deck, where `/usr` is read-only anyway), add `--only dotfiles` to skip everything that needs sudo:

```shell
# first install
mise bootstrap --from https://github.com/Lailanater/dotfiles.git --from-dir ~/dotfiles --config-dir global-mise --only dotfiles

# pull and re-apply later
mise bootstrap --update --only dotfiles
```

Use `--only dotfiles,tools` to also install the mise tools.

## Usage

The config is global, so these work from any directory.

#### Deploying everything

```shell
mise bootstrap --only files,dotfiles
```

#### Home files only

```shell
mise dot apply
```

#### System files only

```shell
mise bootstrap files apply
```

#### Deploying a single app

Name its targets, for example just the zsh config:

```shell
mise dot apply ~/.zshrc ~/.config/zsh ~/.config/starship.toml
```

#### Checking before you deploy

```shell
mise dot status                  # home files: what's applied or out of date
mise dot diff                    # home files: what apply would change
mise bootstrap files status      # system files
mise bootstrap --only files,dotfiles --dry-run
```

## Adding files

- **A file in an app folder that's already deployed** (e.g. a new file in `nvim/`) is live right away when the folder is linked as a whole, or after the next apply for `symlink-each` folders.
- **A new app:** `mise dot add ~/.config/<app>` copies it into `~/dotfiles`, links it back and adds the entry to `global-mise/conf.d/dotfiles.toml`. To write the entry by hand:

  ```toml
  "~/.config/<app>" = { source = "~/dotfiles/<app>" }                          # link the whole folder
  "~/.config/<app>" = { source = "~/dotfiles/<app>", mode = "symlink-each" }   # link file by file, when the app keeps other files there
  ```

  Write sources as `~/dotfiles/...`: a relative source resolves from `conf.d/`, not the repo root.

- **A system file:** put it in the folder of the app it belongs to and add a `[bootstrap.files."/path/on/system"]` entry to `global-mise/conf.d/system.toml` with `source`, `owner`, `group` and `mode`.

## Editing system files

System files are copies, not links, so editing the repo doesn't change them on its own. Rerun `mise bootstrap --only files,dotfiles` after an edit.
