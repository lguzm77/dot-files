# Obsidian vault template

A starter layout for a personal vault, organized as a bullet journal. It uses
only core plugins: Daily notes, Templates, and Search.

This is a scaffold, not a stow package. Notes are personal data and do not
belong in this repo, so `./setup.sh obsidian` copies the files into the vault
once and never overwrites a file that is already there.

```zsh
./setup.sh --dry-run obsidian                      # preview
./setup.sh obsidian                                # ~/vaults/personal
OBSIDIAN_VAULT=~/vaults/work ./setup.sh obsidian   # another vault
```

`~/vaults/personal` matches the workspace in obsidian.nvim
(`corporate-nvim/.../plugins/notes.lua`).

## Layout

```
Index.md              key, migration routine, open tasks, collections
Future Log.md         tasks and events for later months
Journal/Daily/        YYYY-MM-DD      rapid log + evening migration
Journal/Monthly/      YYYY-MM         calendar, tasks, monthly migration
Collections/          projects, lists, topics (one note each)
Templates/            Daily, Monthly, Collection
```

## One-time Obsidian settings

The template does not ship `.obsidian/` settings files, because Obsidian does
not document their format. Set these once in **Settings**:

| Setting | Value |
|---|---|
| Core plugins → Templates → Template folder location | `Templates` |
| Core plugins → Daily notes → New file location | `Journal/Daily` |
| Core plugins → Daily notes → Date format | `YYYY-MM-DD` |
| Core plugins → Daily notes → Template file location | `Templates/Daily` |

For monthly logs and collections, create the note (monthly logs are named
`YYYY-MM`), then run **Templates: Insert template**.
