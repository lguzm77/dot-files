# Index

A bullet journal: capture everything as short bullets, then review and
migrate so nothing unfinished gets left behind unnoticed.

## Logs

| Log | Where | Use |
|---|---|---|
| [[Future Log]] | `Future Log.md` | Things for later months |
| Monthly log | `Journal/Monthly/YYYY-MM` | Calendar and tasks for the month |
| Daily log | `Journal/Daily/YYYY-MM-DD` | Rapid logging through the day |
| Collections | `Collections/` | Projects, lists, and topics |

## Key

```
- [ ] task              - [x] done
- [>] migrated          - [<] scheduled to the Future Log
- [-] no longer needed  - [ ] * priority task
- o event               - note (plain bullet)
```

Only `- [ ]` counts as open, so migrating, scheduling, or dropping a task
takes it off the list below.

## Migration

- **Every evening:** mark each open task in today's log `[x]`, `[>]` (carry to
  tomorrow), `[<]` (Future Log), or `[-]`. If it is not worth rewriting, it is
  not worth doing.
- **First of the month:** start the monthly log, carry open tasks into it, and
  pull this month's entries from the [[Future Log]].

## Open tasks

```query
task-todo:/./ -path:Templates
```

## Collections

```query
path:Collections [type:collection]
```
