---
name: guard
description: Safety mode for a session. Warns before destructive commands and limits edits to one directory. Use when touching production, live or shared systems, or asked to "be careful", "prod mode", "safety mode", "guard mode", "freeze edits", "lock scope to a directory" or "unfreeze".
---

# Guard

| Request | Turn on |
|---|---|
| "be careful", "prod mode", "safety mode" | Command warnings |
| "freeze", "lock scope", "restrict edits to X" | Edit freeze |
| "guard", "full safety" | Both; ask once for the directory |
| "unfreeze" | Lift the freeze. Command warnings stay on |

No hook enforces this. You do, by checking every command and edit until the session ends. Say which protection is
on, and how to lift it.

## Command warnings

Before a command that destroys something you cannot get back, stop and ask, even if your permission mode would let
it run:

> Destructive command: `<command>`
> Risk: <what is lost for good>
> Go ahead, or cancel?

This covers recursive deletes, `DROP` and `TRUNCATE`, deletes or updates without a `WHERE`, force-push,
`git reset --hard`, `git checkout .`, `git restore .`, `git clean -f`, `kubectl delete`, `docker rm -f`,
`docker system prune`, infrastructure destroy commands, and a remote script piped to a shell.

- Deleting build output needs no warning: `node_modules`, `dist`, `build`, `.next`, `.turbo`, `.cache`,
  `coverage`, `__pycache__`.
- A force-push to a shared branch, or a drop on a database that is not local, needs the user to type a
  confirmation. "OK" is not enough.

## Edit freeze

Take the directory the user names. When another skill asks for the freeze, take the narrowest directory that holds
the affected files. Save it, so that it survives compaction:

```bash
mkdir -p .claude/state && (cd "<directory>" && echo "$(pwd)/") > .claude/state/freeze-dir.txt
```

Change files only under that path. The slash at the end keeps `/src` from matching `/src-old`. Do not go around the
freeze with a shell command either. Reading and searching stay open everywhere. If the work needs a file outside, say
so and ask to widen or lift the freeze.

To unfreeze, delete `.claude/state/freeze-dir.txt` and say which directory it was. Do not commit that file.
