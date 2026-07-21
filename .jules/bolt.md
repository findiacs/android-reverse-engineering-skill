
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-05-16 - [Two-pass grep architecture for directory searching]
**Learning:** Running multiple `grep` commands sequentially over a large directory tree causes significant redundant file I/O, leading to poor performance (e.g., O(N * M) where N is the number of files and M is the number of patterns).
**Action:** Implement a two-pass `grep` architecture. First, run a single `grep -rilZE` pass with a combined regex pattern to cache the list of matching files. Then, use `xargs -0` to pass only these cached files to the individual, specific `grep` commands. This drastically reduces redundant disk I/O while preserving original formatting and context flags.
