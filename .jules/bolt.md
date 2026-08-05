
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-05-17 - [Optimize multiple greps with two-pass architecture]
**Learning:** Running multiple `grep -r` commands sequentially over a large directory tree causes significant file system I/O overhead as the tree is re-traversed for every search.
**Action:** Implement a two-pass architecture. First, collect all regex patterns into a single combined regex (e.g. using `IFS="|"`) and use `grep -rilZE` to scan the directory once, saving matching filenames to a temporary file. Second, use `xargs -0 grep` to pass only the pre-filtered files to the individual search commands. This drastically reduces I/O while preserving native formatting and context flags. Always apply original file inclusion/exclusion filters (e.g. `--include=*.java`) to the initial caching pass to avoid performance regressions from scanning large binary directories.
