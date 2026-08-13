
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimize multi-grep I/O with two-pass architecture]
**Learning:** Running multiple `grep` commands sequentially over a large directory causes massive repetitive I/O, as most files do not contain matching patterns.
**Action:** Use a two-pass `grep` architecture. First, build a combined regex and run a single `grep -rilZE` to scan the directory once and cache matching files. Then, use `xargs -0 grep` to pass only those files to the individual search commands, drastically reducing disk I/O and processing time while maintaining original formats.
