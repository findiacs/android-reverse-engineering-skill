
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple sequential greps]
**Learning:** Running multiple sequential `grep` commands over a large directory tree incurs significant file system I/O overhead as each command rescans all files.
**Action:** Use a two-pass architecture. First, collect all search patterns and run a single combined `grep -ilZE` to cache a list of matching files in a temporary file. Second, use `xargs -0` to pass only those pre-filtered files to the individual `grep` commands, reducing I/O and execution time.
