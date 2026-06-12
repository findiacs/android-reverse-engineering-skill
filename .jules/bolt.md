
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-12 - [Combined regex execution cache for I/O bound bash loops]
**Learning:** Repetitive use of `grep` against a large codebase inside a bash script creates significant I/O and process overhead because it rescans the entire directory structure for each pattern.
**Action:** Use a "two-pass" combined regex execution model for repetitive directory-wide grepping:
1. **Collection Pass:** Execute the script logic without running `grep`, but instead collect all target regex patterns into an array.
2. **Execution Cache:** Join the array with `|` to form a single combined regex and run ONE I/O-heavy directory-wide `grep` into a temporary cache file (`mktemp -t`). Use `trap 'rm -f "$FILE"' EXIT` for safe cleanup.
3. **Execution Pass:** Execute the script logic again, but run the specific `grep` queries only against the smaller, fast-access temporary cache file. Adjust subsequent cache-grepping regexes (e.g., `:[0-9]+:.*(pattern)`) to avoid false positive matches on the cached filepath or line number.
