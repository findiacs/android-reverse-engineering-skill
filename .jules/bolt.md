
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-07-02 - [Two-pass regex caching for grep]
**Learning:** Running `grep` recursively across a large directory multiple times for different patterns incurs massive I/O overhead.
**Action:** Use a two-pass architecture. First, do a single `grep -ilE` with a combined regex pattern of all searches to cache the list of matching filenames in a temporary file. Second, use `xargs -0` to pass only those specific files to individual `grep` commands. This drastically reduces I/O while preserving native grep formatting.
