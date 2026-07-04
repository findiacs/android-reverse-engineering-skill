
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple grep searches over large directories]
**Learning:** Iteratively calling `grep` over a large directory structure for multiple different patterns (e.g., in a bash loop or sequential function calls) results in excessive I/O overhead as the same non-matching files are read repeatedly. Furthermore, passing a dynamic `$opts` parameter to a bash wrapper function requires careful shifting (e.g., `if [[ "$1" == "-i" ]]; then opts="-i"; shift; fi`) to avoid the flag being consumed as the search pattern.
**Action:** Implement a two-pass architecture. First, use `grep -ilE` with a combined regex (all patterns joined by `|`) to do a single pass over the codebase, caching matching filenames. Second, use `xargs grep` to pass ONLY those cached files to the individual search commands. When passing explicitly cached files via `xargs` to `grep`, ensure `/dev/null` is included as a static argument (`xargs grep pattern /dev/null`) to force `grep` to consistently prefix the filename in the output even when only one file matches.
