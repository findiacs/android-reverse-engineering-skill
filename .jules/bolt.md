
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-17 - [Optimize multiple greps with two-pass execution model]
**Learning:** Running `grep` over a large directory structure multiple times for different patterns results in significant I/O overhead because the same files are read over and over again.
**Action:** Use a two-pass architecture: First, run `grep -lE` with a combined regex pattern to cache a list of matching filenames in a temporary file. Second, use `xargs` to pass only those matching files to the individual `grep` commands. This drastically reduces I/O while preserving native formatting and context.
