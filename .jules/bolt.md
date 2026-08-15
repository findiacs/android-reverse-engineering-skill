
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimize multiple grep calls over large directories]
**Learning:** Executing multiple separate recursive grep commands over a large directory structure is extremely I/O intensive, as each invocation re-traverses and re-reads all files.
**Action:** Use a two-pass architecture for such scenarios. First, use a single recursive grep (`grep -rilZE`) with a combined regex pattern to cache a null-separated list of matching filenames. Second, pass only these cached files to the individual grep commands using `xargs -0 grep ... /dev/null`.
