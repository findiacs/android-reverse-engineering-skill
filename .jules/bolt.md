
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Two-pass grep execution for multi-pattern searches]
**Learning:** Performing multiple independent `grep` searches over a large directory is highly inefficient due to redundant I/O operations.
**Action:** Implement a two-pass architecture. First, dynamically build a combined regex pattern and use `grep -ilE` to cache a list of matching files. Then, use `xargs` to execute the individual `grep` searches only on those matched files.
