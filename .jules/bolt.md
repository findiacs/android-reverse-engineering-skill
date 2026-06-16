
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-16 - [Optimize multi-pass grep searches]
**Learning:** Executing multiple `grep` commands over large directory structures sequentially introduces massive I/O overhead due to reading the same files multiple times. A previous attempt to parse output lines with hardcoded colons (e.g., `:[0-9]+:`) proved fragile, breaking when users customized grep flags (e.g., adding `-C` for context lines).
**Action:** When performing multiple regex searches in shell scripts across many files, use a two-pass architecture combined with `xargs`. First pass: combine all search patterns into a single extended regex and perform one `grep -rl` pass saving the *filenames* to a temporary file (`mktemp`). Second pass: run the individual specific `grep` queries using `xargs -a "$CACHE_FILE" -d '\n' grep ...` against only the matched files. This dramatically reduces file reads while preserving native grep formatting, colors, and context line support. Use `trap 'rm -f "$CACHE_FILE"' EXIT` for safe cleanup.
