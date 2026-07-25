
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-07-25 - [Optimize multiple greps in large directories]
**Learning:** Running multiple recursive `grep` commands over large directories creates a severe I/O bottleneck because every file is read repeatedly.
**Action:** Use a two-pass architecture for such scripts: 1) A broad caching pass using `grep -rilZE` with a combined regex to generate a null-delimited list of matching files, and 2) Execution passes using `xargs -0 grep` restricted strictly to those files. Always ensure `/dev/null` is explicitly passed to the final grep so filenames are printed consistently even if only a single match occurs.
