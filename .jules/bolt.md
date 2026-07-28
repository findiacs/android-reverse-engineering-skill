
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-07-28 - [Two-pass grep architecture for faster searches]
**Learning:** Performing multiple independent `grep` searches over large source directories is extremely slow because it requires scanning the entire directory hierarchy for every pattern.
**Action:** Use a two-pass architecture for such scripts. First, use `grep -iE -rilZE` with a dynamically constructed combined regex to find all matching files in one pass and store them in a temporary cache file. Then, use `xargs -0` in the execution pass to run the individual `grep` commands only on those specifically cached files, which significantly improves I/O performance.
