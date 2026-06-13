
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Fix bash wrapper function flag bug]
**Learning:** Wrapper bash functions for external commands (like `grep`) will incorrectly treat optional flags (like `-i`) as positional arguments if they are not explicitly extracted or shifted. This breaks the intended query pattern.
**Action:** When creating wrapper functions, explicitly parse and shift optional flags, separating them from the main positional arguments before invoking the underlying command.
