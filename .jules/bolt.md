
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-30 - [Optimize grep over large directories]
**Learning:** Running multiple separate `grep` commands over large directories with many files introduces significant I/O and process overhead.
**Action:** Use a two-pass architecture. First, collect all patterns and use `grep -ilE` with a combined regex to cache a list of matching filenames in a temporary file. Second, use `xargs` to pass only those matched files to individual `grep` commands. This reduces I/O while preserving native grep formatting, colorization, and context flags.
