
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-05-17 - [Optimize multiple grep searches over large source trees]
**Learning:** Running multiple independent `grep -r` commands over a large directory tree incurs significant redundant I/O overhead.
**Action:** Implement a two-pass architecture for such bash scripts: use `grep -rilZE` with a combined regex of all target patterns to generate a cache file of matching filenames, and then use `xargs -0 grep` to pass only the relevant files to the specific searches. This minimizes disk I/O while retaining correct match context.
