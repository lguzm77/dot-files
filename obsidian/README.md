# Obsidian vault template

A starter layout for a personal vault. It combines a bullet journal, TODO
lists, and weekly Scrum-style sprints, and uses only core plugins: Daily
notes, Templates, and Search.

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
Home.md               dashboard: rhythm, key, open tasks, active projects
Backlog.md            inbox, next, someday, future log
Journal/Daily/        YYYY-MM-DD      standup + rapid log
Journal/Weekly/       GGGG-[W]WW      sprint goal, planning, review, retro
Journal/Monthly/      YYYY-MM         calendar, goals, migration
Projects/             one note per project (status: idea|active|paused|done)
Notes/                reference notes
Templates/            Daily, Weekly Sprint, Monthly, Project, Note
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

For weekly and monthly notes, create the note with the name from the layout
table above, then run **Templates: Insert template**.
