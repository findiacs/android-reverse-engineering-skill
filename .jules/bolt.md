
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps with caching]
**Learning:** Running multiple `grep` operations sequentially over large directories causes significant I/O bottleneck and performance issues, as the entire directory structure is traversed multiple times.
**Action:** Use a two-pass architecture. First, collect all patterns and run a single `grep -ilZE "$COMBINED_PATTERN"` to cache a list of matching files into a temporary file. Second, use `xargs -0 grep <pattern> /dev/null` on the cached file list to process individual searches. The `/dev/null` forces `grep` to consistently prefix the filename in output. Always apply original `--include`/`--exclude` filters to the initial cache pass.
