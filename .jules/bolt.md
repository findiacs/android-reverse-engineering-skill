
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2026-08-06 - [Optimize grep architecture for bash scripts]
**Learning:** Running multiple recursive directory-wide `grep` searches consecutively causes significant unnecessary I/O overhead.
**Action:** Use a two-pass architecture for grep. First, run a single `grep -rilZE` with a combined regex to find all matching files and store them in a cache. Then, use `xargs -0 grep` against only the matched files to perform the specific individual searches. This reduces repetitive I/O, scaling significantly better with directory size while preserving individual formatting/context options.
