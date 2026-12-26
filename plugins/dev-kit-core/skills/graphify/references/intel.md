# Intel files (`--intel` only)

Five small files that answer "what is the stack, the API surface, the dependency map?" without exploring. Write them to `docs/state/graphs/intel/` after the build, using the graph's clusters and hubs as a starting point.

Each JSON file is `{"_meta": {"updated_at": "<ISO-8601>", "version": 1}, ...}`.

| File | Content | Token cap |
|---|---|---|
| `stack.json` | `languages`, `frameworks`, `tools`, `build_system`, `test_framework`, `package_manager`, `content_formats` | 500 |
| `files.json` | `entries`: path to `{exports, imports, type}` for the 50-100 most important files. `exports` are real symbol names, so one containing a space is wrong. `type`: `entry-point`, `module`, `config`, `test`, `script`, `type-def`, `style`, `template`, `data` | 2000 |
| `apis.json` | `entries`: "GET /api/users" to `{method, path, params, file, description}`, or CLI commands; empty if none | 1500 |
| `deps.json` | `entries`: package to `{version, type, used_by, invocation}`, from the manifests checked against real imports | 1000 |
| `arch.md` | pattern, component table (component, path, responsibility), data flow, conventions | 1500 |

Every claim comes from a file you read, never from its name, and describes the current state only. Do not read `.env*` (except `.env.example`), keys, keystores or anything named `credential` or `secret`. Leave out `node_modules/`, `.git/`, `dist/`, `build/` and `docs/state/graphs/`.

With `--update`, refresh only the entries for changed files and raise `_meta.version`.
