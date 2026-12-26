#!/usr/bin/env bash
# dk-common.sh — shared helpers for the shell hooks in this directory.
# Source it, never execute it:  . "$(dirname "$0")/lib/dk-common.sh"
#
# Contracts this implements live in ../CONTRACTS.md. The five invariants that matter
# here: self-scope on .dk-state, never block, honor kill switches first, stay silent
# by default, and no code derived from external hook packages.

# Every hook runs with errors non-fatal. A hook that dies mid-session is worse than
# one that does nothing, so nothing here uses `set -e`.

DK_STDIN=""

# dk_read_stdin — slurp and validate the hook payload once. Call it first.
#
# Invariant 2, and symmetric with dk-common.js: a payload that is empty or does not
# parse means we cannot know the tool, the path or the cwd, so there is nothing this
# hook could correctly say. Exit 0 immediately rather than continuing with empty
# fields — every hook is always handed a payload, so unparseable is a real fault,
# not a case to muddle through.
dk_read_stdin() {
  dk_slurp_stdin
  dk_check_stdin
}

dk_slurp_stdin() {
  DK_STDIN="$(cat 2>/dev/null || true)"
  [ -n "$DK_STDIN" ] || exit 0
}

dk_check_stdin() {
  printf '%s' "$DK_STDIN" | node -e '
    let d="";
    process.stdin.on("data", c => d += c);
    process.stdin.on("end", () => { try { JSON.parse(d); } catch { process.exit(1); } });
  ' >/dev/null 2>&1 || exit 0
}

# dk_read_search_stdin — dk_read_stdin for the two pre-search hooks. They are matched on Bash
# too, so they run before every shell command: a Bash payload naming no search tool anywhere
# exits here, before node is spawned at all.
dk_read_search_stdin() {
  dk_slurp_stdin
  local bash_tool='"tool_name"[[:space:]]*:[[:space:]]*"Bash"'
  local word='(grep|rg|find|ag|ack|fd|fdfind)([^[:alnum:]_-]|$)'
  if [[ $DK_STDIN =~ $bash_tool ]]; then
    [[ $DK_STDIN =~ $word ]] || exit 0
  fi
  dk_check_stdin
}

# dk_is_search — true when the tool call searches the codebase. Current Claude Code leaves Glob
# and Grep out of the default tool set on macOS, Linux and WSL, so searches arrive as Bash.
# Any non-Bash tool that reaches a pre-search hook is Glob or Grep, so it counts.
#
# For Bash, only a command that STARTS a pipeline counts: `npm test | grep FAIL` filters output,
# it does not search files. The exception is `... | xargs grep`, which does read files.
# Quoted text and heredoc bodies are data, never commands.
dk_is_search() {
  [ "$(dk_json tool_name)" = "Bash" ] || return 0
  dk_json tool_input.command | node -e '
    let src = "";
    process.stdin.on("data", c => src += c);
    process.stdin.on("end", () => {
      const SEARCH = /^(grep|egrep|fgrep|rg|find|ag|ack|fd|fdfind)$/;
      const PREFIX = /^(if|then|elif|else|while|until|do|!|\{|time|sudo|command|env|nice|nohup|stdbuf|timeout)$/;
      let words = [], word = null, piped = false, fromString = false, found = false;
      const heredocs = [];
      let wantDelim = false;

      const endWord = () => {
        if (word === null) return;
        if (wantDelim) { heredocs.push(word); wantDelim = false; }
        else words.push(word);
        word = null;
      };
      const endStage = () => {
        endWord();
        let i = 0, wrapped = false, lookup = false;
        for (; i < words.length; i++) {
          const w = words[i];
          if (/^[A-Za-z_][A-Za-z0-9_]*=/.test(w)) continue;
          if (PREFIX.test(w)) { wrapped = true; continue; }
          if (wrapped && /^(-|\d)/.test(w)) { if (/^-[vV]$/.test(w)) lookup = true; continue; }
          break;
        }
        let name = (words[i] || "").replace(/^.*\//, "");
        let args = words.slice(i + 1);
        let viaXargs = false;
        if (name === "xargs") {
          const j = args.findIndex(a => SEARCH.test(a));
          if (j >= 0) { name = args[j]; args = args.slice(j + 1); viaXargs = true; }
        }
        if (name === "git") {
          let j = 0;
          while (j < args.length && args[j].startsWith("-")) j += /^-[Cc]$/.test(args[j]) ? 2 : 1;
          if (args[j] === "grep") { name = "grep"; args = args.slice(j + 1); }
        }
        if (SEARCH.test(name) && (!piped || viaXargs) && !fromString && !lookup &&
            !args.some(a => a === "--version" || a === "--help" || a === "-delete")) found = true;
        words = [];
        fromString = false;
      };

      for (let i = 0; i < src.length; i++) {
        const ch = src[i], next = src[i + 1];
        if (ch === "\x27") {
          const end = src.indexOf("\x27", i + 1);
          const stop = end < 0 ? src.length : end;
          word = (word || "") + src.slice(i + 1, stop);
          i = stop;
        } else if (ch === "\"") {
          word = word || "";
          for (i++; i < src.length && src[i] !== "\""; i++) {
            if (src[i] === "\\") i++;
            word += src[i] || "";
          }
        } else if (ch === "\\") {
          if (next !== "\n") word = (word || "") + (next || "");
          i++;
        } else if (ch === " " || ch === "\t") {
          endWord();
        } else if (ch === "#" && word === null) {
          while (i + 1 < src.length && src[i + 1] !== "\n") i++;
        } else if (ch === "<" && next === "<") {
          endWord();
          fromString = true;
          if (src[i + 2] === "<") i += 2;
          else { i += src[i + 2] === "-" ? 2 : 1; wantDelim = true; }
        } else if (ch === ">" || ch === "<" || (ch === "&" && next === ">")) {
          endWord();
          if (next === "&" || next === ">") i++;
        } else if (ch === "|" && next !== "|") {
          endStage();
          piped = true;
          if (next === "&") i++;
        } else if (";&|()`\n".includes(ch)) {
          endStage();
          piped = false;
          if ((ch === "&" || ch === "|") && next === ch) i++;
          if (ch === "\n") {
            while (heredocs.length) {
              const delim = heredocs.shift();
              while (i < src.length) {
                const end = src.indexOf("\n", i + 1);
                const line = src.slice(i + 1, end < 0 ? src.length : end);
                i = end < 0 ? src.length : end;
                if (line.trim() === delim) break;
              }
            }
          }
        } else {
          word = (word || "") + ch;
        }
      }
      endStage();
      process.exit(found ? 0 : 1);
    });
  ' >/dev/null 2>&1
}

# dk_json <dotted.path> — read a field from the payload. Prints the value or nothing.
# Uses node because tool_input paths carry escapes that shell parsing gets wrong.
dk_json() {
  [ -n "$DK_STDIN" ] || return 0
  printf '%s' "$DK_STDIN" | node -e '
    let d="";
    process.stdin.on("data", c => d += c);
    process.stdin.on("end", () => {
      try {
        let v = JSON.parse(d);
        for (const k of process.argv[1].split(".")) {
          if (v == null || typeof v !== "object") { v = undefined; break; }
          v = v[k];
        }
        if (v != null && typeof v !== "object") process.stdout.write(String(v));
      } catch { /* malformed payload — invariant 2: stay silent */ }
    });
  ' "$1" 2>/dev/null || true
}

# dk_root — project root for this session. Prefers the payload cwd, falls back to PWD.
dk_root() {
  local c
  c="$(dk_json cwd)"
  [ -n "$c" ] && [ -d "$c" ] && { printf '%s' "$c"; return 0; }
  printf '%s' "$PWD"
}

# dk_guard — invariant 1. Exits the hook silently unless a dk run is active here.
# Call it first in every hook, after dk_read_stdin.
dk_guard() {
  [ -f "$(dk_root)/.dk-state" ] || exit 0
}

# dk_flag_off <name> — invariant 3. True when `<name>: off` is set in .dk-state.
# Usage:  dk_flag_off wiki && exit 0
dk_flag_off() {
  grep -qiE "^[[:space:]]*$1:[[:space:]]*off[[:space:]]*$" "$(dk_root)/.dk-state" 2>/dev/null
}

# dk_state <key> — read a key from .dk-state. Prints the value or nothing.
# Handles both bare and quoted values; `-` (the contract's null) prints nothing.
dk_state() {
  local v
  v="$(grep -iE "^[[:space:]]*$1:" "$(dk_root)/.dk-state" 2>/dev/null | head -1 |
       sed -E "s/^[[:space:]]*[^:]+:[[:space:]]*//; s/^\"(.*)\"$/\1/; s/[[:space:]]*$//")"
  [ "$v" = "-" ] && return 0
  printf '%s' "$v"
}

# dk_emit <event> <text> — invariant 4. Print the context-injection envelope.
# Emit nothing at all when there is nothing to say; do not call this with empty text.
dk_emit() {
  [ -n "$2" ] || return 0
  EVT="$1" TXT="$2" node -e '
    process.stdout.write(JSON.stringify({
      hookSpecificOutput: {
        hookEventName: process.env.EVT,
        additionalContext: process.env.TXT
      }
    }));
  ' 2>/dev/null || true
}

# dk_marker <tag> — path of a per-session marker file, or nothing when the session id is unsafe.
# Keyed on session_id so concurrent sessions do not suppress each other.
dk_marker() {
  local sid
  sid="$(dk_json session_id)"
  case "$sid" in *[/\\]*|*..*) return 0 ;; esac   # never build a path from a dirty id
  printf '%s' "${TMPDIR:-/tmp}/dk-${1}-${sid:-pid$PPID}"
}

# dk_once <tag> — true the first time it is called for this session, false after.
dk_once() {
  local marker
  marker="$(dk_marker "$1")"
  [ -n "$marker" ] && [ ! -f "$marker" ] || return 1
  : > "$marker" 2>/dev/null || return 1
  return 0
}

# dk_queue — path to the wiki work queue for this project.
dk_queue() {
  printf '%s' "$(dk_root)/.claude/dk-wiki-pending"
}

# dk_pending — queued entries as `<iso8601>\t<type>\t<path>`, one per path keeping the newest,
# in the order they were last written. Lines cleared by dk-vault.mjs are blank and are skipped.
dk_pending() {
  awk -F'\t' '
    NF >= 3 && $2 ~ /^[1-6]$/ && $3 != "" { last[$3] = $0; ord[$3] = NR }
    END { for (p in last) print ord[p] "\t" last[p] }
  ' "$(dk_queue)" 2>/dev/null | sort -n | cut -f2-
}

# dk_type_name <n> — the six note types by name (CONTRACTS.md, "The six note types").
dk_type_name() {
  case "$1" in
    1) printf 'decision + rejected alternatives' ;;
    2) printf 'post-mortem' ;;
    3) printf 'constraint + how it was learned' ;;
    4) printf 'domain knowledge' ;;
    5) printf 'milestone retrospect' ;;
    6) printf 'dismissed finding' ;;
  esac
}

# dk_scope_for_path <path> — a note's scope, from its artifact's path (CONTRACTS.md, "Note
# frontmatter"). The phases/ rule comes first because such a path matches the milestone rule too.
dk_scope_for_path() {
  if [[ $1 =~ ^docs/milestones/([^/]+)/phases/([0-9]+(\.[0-9]+)*)-[^/]+/ ]]; then
    printf '%s/phase-%s' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
  elif [[ $1 =~ ^docs/milestones/([^/]+)/ ]]; then
    printf '%s' "${BASH_REMATCH[1]}"
  else
    printf 'project'
  fi
}

# dk_describe_pending — dk_pending lines on stdin, as the list the wiki hooks print.
dk_describe_pending() {
  local _ts type path
  while IFS=$'\t' read -r _ts type path; do
    [ -n "$path" ] || continue
    printf -- '- %s\n    type: %s (%s)\n    scope: %s\n' \
      "$path" "$type" "$(dk_type_name "$type")" "$(dk_scope_for_path "$path")"
  done
}

# dk_vault — the vault directory, or nothing when it holds no note to read. The scaffolded
# wiki/index.md alone does not count.
dk_vault() {
  local w
  w="$(dk_root)/wiki"
  [ -d "$w" ] || return 0
  find "$w" -name '*.md' -type f ! -path "$w/index.md" -print -quit 2>/dev/null | grep -q . || return 0
  printf '%s' "$w"
}
