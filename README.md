# dotfiles

Deployed with [mise](https://mise.jdx.dev): `mise.toml` declares where every file goes.

Each top-level folder is one application (`nvim/`, `zsh/`, `gaming/`, ...). Where its files go is set in `mise.toml`, not by the folder layout.

- **Home files** are `[dotfiles]` entries, symlinked into `~`.
- **System files** (`gaming/`, `ananicy/`, `razer/`, `scx/`) are `[bootstrap.files]` entries, installed as root-owned copies.

## Quickstart

```shell
git clone https://github.com/Lailanater/dotfiles.git ~/dotfiles
cd ~/dotfiles
mise trust
mise bootstrap --only files,dotfiles
```

The system files need sudo, so mise asks for it when it gets to them.

## Usage

Run these from `~/dotfiles`, or add `-C ~/dotfiles` to run them from anywhere.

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
- **A new app:** put its files in `<app>/` and add a `[dotfiles]` entry to `mise.toml`, e.g.

  ```toml
  "~/.config/<app>" = { source = "<app>" }                          # link the whole folder
  "~/.config/<app>" = { source = "<app>", mode = "symlink-each" }   # link file by file, when the app keeps other files there
  ```

- **A system file:** put it in the folder of the app it belongs to and add a `[bootstrap.files."/path/on/system"]` entry with `source`, `owner`, `group` and `mode`.

## Editing system files

System files are copies, not links, so editing the repo doesn't change them on its own. Rerun `mise bootstrap --only files,dotfiles` after an edit.
