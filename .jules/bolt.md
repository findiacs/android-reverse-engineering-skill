
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple grep passes]
**Learning:** Running multiple `grep -r` searches recursively over a large directory tree incurs significant I/O overhead as the filesystem is re-traversed each time.
**Action:** Use a two-pass architecture for repetitive grep tasks: First, use `grep -rilZE` to cache a null-separated list of matching files into a temporary file. Then, use `xargs -0 grep` with the specific patterns on just those files. Ensure the first pass safely aggregates necessary flags (like `-i` for case insensitivity).
