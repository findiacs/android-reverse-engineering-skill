
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2026-08-28 - Optimize grep in bash scripts with two-pass architecture
**Learning:** Running multiple separate recursive grep commands over large directories causes massive I/O overhead. Grouping patterns into a single pass and using it to narrow down files for subsequent greps yields significant performance improvements without altering native grep formatting.
**Action:** Implement a two-pass caching architecture where an initial `grep -rilZE` with a combined regex stores matching file paths in a temporary file (cleaned up via trap). Subsequent `grep` commands then use `xargs -0` with this cache file instead of recursively scanning the entire source directory.
