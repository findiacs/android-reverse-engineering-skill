
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2025-02-14 - [Optimize multiple greps over large directories]
**Learning:** Running multiple independent `grep -r` commands over a large directory structure is an anti-pattern that multiplies I/O time significantly.
**Action:** Implement a two-pass grep architecture: a collection pass to gather patterns without executing, build a combined regex, cache matching filenames via `grep -ilZE`, and then pass only those matching files to the individual search runs using `xargs -0 grep /dev/null`.
