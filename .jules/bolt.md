
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2026-08-08 - [Optimize find-api-calls with two-pass regex caching]
**Learning:** Running multiple recursive `grep` commands over the same large directory creates significant I/O overhead. Additionally, when wrapping `grep`, failing to handle optional flags like `-i` causes them to be treated as search patterns.
**Action:** Use a two-pass architecture for multiple searches: collect patterns into a combined regex, run a single `grep -rilZE` to cache matching files, then use `xargs -0 grep` against only those files. Ensure wrapper functions like `run_grep` iterate over positional arguments to separate flags from the search pattern.
