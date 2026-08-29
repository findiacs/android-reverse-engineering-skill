
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2025-01-20 - [Optimize repetitive directory greps with two-pass architecture]
**Learning:** Running multiple individual `grep -r` (recursive directory search) commands for different patterns on a large directory causes massive repetitive I/O overhead.
**Action:** Use a two-pass architecture: a first pass (`grep -rilZE`) with a combined regex to build a cache of matching files, and a second pass that executes the targeted patterns strictly on those cached files (using `xargs -0`). Ensure `xargs` targets `/dev/null` in the second pass to preserve grep's filename output format.
