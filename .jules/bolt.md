
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-08-01 - [Optimize grep architecture for repeated searches]
**Learning:** When optimizing bash scripts performing multiple `grep` searches over large directories, use a two-pass architecture. First, use `grep -i -rilZE` to cache a list of matching files. Second, use `xargs -0` to pass only those files to individual `grep` commands to reduce I/O.
**Action:** Apply two-pass grep architecture for directory-wide repeated searches.
