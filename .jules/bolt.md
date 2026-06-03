
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimizing multiple grep operations in bash]
**Learning:** Running multiple sequential `grep` operations against a large directory structure is extremely slow due to I/O overhead. Additionally, when querying `grep -rn` output from a cache file, subsequent `grep` queries can accidentally match file paths instead of content, causing false positives.
**Action:** Use a single-pass combined regex `grep` to dump all possible matches into a `mktemp` cache file, then query that smaller file. Ensure you prefix the cache query regex with `:[0-9]+:.*` to strict-match only the content portion of the cached line. Use a collection/execution two-pass model to keep the pattern definitions DRY.
