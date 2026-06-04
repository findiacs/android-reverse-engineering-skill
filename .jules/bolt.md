
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2024-06-04 - [Fixed silent bug in run_grep flags]
**Learning:** In the original `find-api-calls.sh`, the wrapper function `run_grep` assumed only one argument (the pattern) and swallowed optional flags like `-i` when passed. This silently broke the Authentication and Base URLs searches.
**Action:** When writing wrapper functions around command-line tools like `grep`, explicitly handle common flags (e.g., `-i`) using option parsing or shifting to prevent arguments from being silently consumed as patterns.
