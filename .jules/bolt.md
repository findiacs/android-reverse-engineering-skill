
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple sequential greps via two-pass cache]
**Learning:** Running multiple sequential `grep -r` calls over large directories causes immense I/O and CPU overhead.
**Action:** When performing multiple regex searches across a codebase, use a two-pass architecture. In pass one, build a combined regex and run `grep -ilZE` to output a null-separated cache of matching files. In pass two, iterate over individual patterns using `xargs -0 grep` exclusively on the cached files.
