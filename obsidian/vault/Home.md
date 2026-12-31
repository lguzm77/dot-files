# Home

One system, four ideas:

- **Bullet journal** is the backbone: every day starts in a daily log, and
  unfinished tasks are migrated forward or dropped, never left to rot.
- **TODO list** is the unit of work: a Markdown checkbox, anywhere in the vault.
- **Scrum** sets the rhythm: one-week sprints with a goal, planned from the
  [[Backlog]] and closed with a review and retro.
- **Agile** sets the attitude: small batches, inspect weekly, change the plan
  when it stops fitting.

## Rhythm

| When | Where | What |
|---|---|---|
| Every morning | `Journal/Daily/YYYY-MM-DD` | Standup, then rapid-log the day |
| Every evening | Same daily note | Migrate: `>` forward, `-` drop |
| Monday | `Journal/Weekly/YYYY-Www` | Sprint planning: pick a goal, pull from [[Backlog]] |
| Sunday | Same weekly note | Review and retro |
| First of month | `Journal/Monthly/YYYY-MM` | Monthly log, migrate the backlog |

## Key

```
- [ ] task          - [x] done
- [>] migrated      - [<] scheduled into the future log
- [-] cancelled     - [!] priority
- o event           - note (plain bullet)
```

Only `- [ ]` counts as open in the search below, so migrating or cancelling a
task takes it off the list.

## Open tasks

```query
task-todo:/./ -path:Templates
```

## Active projects

```query
path:Projects [status:active]
```
