# dotfiles

Deployed with [mise](https://mise.jdx.dev). `global-mise/` is mise's global config (`~/.config/mise` links to it). It declares where every file goes, which tools to install, and which of those each machine gets.

Each top-level folder is one application (`nvim/`, `zsh/`, `gaming/`, ...). Where its files go is set in `global-mise/`, not by the folder layout.

- **Home files** are `[dotfiles]` entries, symlinked into `~`.
- **System files** (`gaming/`, `ananicy/`, `razer/`, `scx/`) are `[bootstrap.files]` entries, installed as root-owned copies. They need sudo.

## Layout

```
global-mise/
├── config.toml                      # settings and tools for every machine
├── miserc.toml                      # env sets: which envs each machine loads
├── miserc.local.toml                # this machine's set (git-ignored, written by --save-env)
└── conf.d/
    ├── dotfiles.toml                # home files for every machine
    ├── mise.agents.toml             # env agents
    ├── mise.desktop-gaming.toml     # env desktop-gaming
    ├── mise.flatpak-gaming.toml     # env flatpak-gaming
    └── mise.linux-desktop.toml      # env linux-desktop
```

A file in `conf.d/` named `<name>.<env>.toml` loads only on machines whose set includes `<env>`. Files without an env in the name (`dotfiles.toml`) and `config.toml` load everywhere.

| Env | What it adds |
| --- | --- |
| `agents` | opencode config; claude-code and opencode tools |
| `desktop-gaming` | MangoHud and Vencord/Vesktop themes; system files for Razer, `lail-gaming`, `record-game`, ananicy and scx (needs sudo) |
| `flatpak-gaming` | Vesktop (Flatpak) theme; `proton-latest` task |
| `linux-desktop` | autostart, easyeffects, solaar and systemd user units |

## Machines

Each machine picks one env set, defined in `global-mise/miserc.toml`:

```toml
[env_sets]
desktop = ["desktop-gaming", "agents", "flatpak-gaming", "linux-desktop"]
deck = ["flatpak-gaming"]
server = ["agents"]
```

To change what a machine gets, edit its set here. Machines pick it up on their next run, with no change on the machine itself.

A set name is not an env itself: `dotfiles.desktop.toml` would never load. To have a file for one machine only, add the machine's name to its own set (e.g. `desktop = ["desktop", ...]`).

## Bootstrapping a machine

The first run clones the repo to `~/dotfiles`, links `~/.config/mise` to `~/dotfiles/global-mise`, then applies everything for the chosen set. `--save-env` records the set in `global-mise/miserc.local.toml`, so later commands don't need `-E`.

#### Desktop

```shell
mise bootstrap --from https://github.com/Lailanater/dotfiles.git --from-dir ~/dotfiles --config-dir global-mise -E desktop --save-env
```

The `desktop-gaming` system files need sudo, so mise asks for it when it gets to them.

#### Steam Deck

```shell
mise bootstrap --from https://github.com/Lailanater/dotfiles.git --from-dir ~/dotfiles --config-dir global-mise -E deck --save-env
```

No sudo needed: the `deck` set has no system files.

#### Server

```shell
mise bootstrap --from https://github.com/Lailanater/dotfiles.git --from-dir ~/dotfiles --config-dir global-mise -E server --save-env
```

No sudo needed: the `server` set has no system files.

### Updating

On any machine, pull the repo and re-apply its saved set:

```shell
mise bootstrap --update
```

To skip everything that needs sudo, apply only the home files (add `,tools` to also install tools):

```shell
mise bootstrap --update --only dotfiles
```

### Checking which env is loaded

```shell
mise settings get env    # the saved set, e.g. ["desktop"]
mise config ls           # the files actually loaded; should include each env file of the set
mise -E deck config ls   # what another set would load, without saving it
```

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
- **A new app for every machine:** `mise dot add ~/.config/<app>` copies it into `~/dotfiles`, links it back and adds the entry to `global-mise/conf.d/dotfiles.toml`.
- **A new app for some machines:** pass the env's file with `-p`. `-E` doesn't change where the entry goes.

  ```shell
  mise dot add -p ~/.config/mise/conf.d/mise.linux-desktop.toml ~/.config/<app>
  ```

- **By hand:** add a line to the `[dotfiles]` table of the right file:

  ```toml
  "~/.config/<app>" = { source = "~/dotfiles/<app>" }                          # link the whole folder
  "~/.config/<app>" = { source = "~/dotfiles/<app>", mode = "symlink-each" }   # link file by file, when the app keeps other files there
  ```

  Write sources as `~/dotfiles/...`: a relative source resolves from `conf.d/`, not the repo root.

- **A system file:** put it in the folder of the app it belongs to and add a `[bootstrap.files."/path/on/system"]` entry with `source`, `owner`, `group` and `mode` to the env file of the machines that need it (`mise.desktop-gaming.toml` today).
- **A new group of config:** create `conf.d/mise.<env>.toml` and add `<env>` to the sets in `miserc.toml` that should get it.

## Editing system files

System files are copies, not links, so editing the repo doesn't change them on its own. Rerun `mise bootstrap --only files,dotfiles` after an edit.
