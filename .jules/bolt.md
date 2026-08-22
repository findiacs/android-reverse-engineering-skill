
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2025-02-14 - [Two-pass grep optimization & flag extraction bug]
**Learning:** Performing multiple independent `grep -r` searches over large directories is extremely slow due to repeated I/O. Additionally, wrapper bash functions (like `run_grep -i 'pattern'`) that assign `$1` directly to the `pattern` variable will incorrectly consume the `-i` flag as the pattern, silently breaking case-insensitive searches.
**Action:** Use a two-pass architecture for multiple `grep`s: first collect patterns and use `grep -rilZE` to cache a list of files containing any match, then use `xargs -0 grep` to run individual searches only on those matched files. Always iterate and extract optional flags explicitly (using `while` and `shift`) in bash wrapper functions before handling the pattern.
