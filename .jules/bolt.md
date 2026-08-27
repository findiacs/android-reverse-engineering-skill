
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Fix argument parsing bug in bash wrapper functions]
**Learning:** When creating wrapper bash functions for commands like `grep`, simply doing `local pattern="$1"` and shifting is fragile if optional flags (like `-i`) are passed, causing flags to be interpreted as the main positional argument.
**Action:** When queuing or wrapping commands, explicitly handle and shift known optional flags (e.g., `-i`) before extracting the main positional argument.
