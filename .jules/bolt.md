
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-16 - [Two-pass grep architecture for I/O bound searches]
**Learning:** Running multiple recursive `grep` commands sequentially over a large directory of decompiled source code causes significant redundant disk I/O, leading to severe performance bottlenecks.
**Action:** Use a two-pass architecture: First, build a combined regex and run a single `grep -rilZE` to cache a null-delimited list of potentially matching files. Second, use `xargs -0 grep /dev/null < "$CACHE"` to execute the precise individual searches only against the filtered subset of files.
