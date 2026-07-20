
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimizing grep execution with a two-pass cache and fixing wrapper function args]
**Learning:** When using wrapper bash functions for commands like `grep`, optional flags (e.g. `-i`) can be erroneously passed and interpreted as the search pattern itself if not explicitly parsed out before capturing positional arguments. Additionally, running multiple sequential `grep` searches over large file directories is extremely I/O heavy and slow.
**Action:** When implementing wrapper functions for `grep`, use argument parsing (e.g., `while [[ "$1" == -* ]]`) to separate optional flags from positional arguments. To optimize multiple `grep` searches, implement a two-pass architecture: build an array of patterns during a 'collection' pass, use them to build a combined regex, run `grep -rilZE` to cache matching files, and then use `xargs -0` to pass only those matching files to the individual `grep` commands during the 'execution' pass.
