
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-24 - [Optimize find-api-calls.sh with single-pass grep cache]
**Learning:** Performing multiple independent `grep -rn` invocations over a large source directory (like decompiled Java/Kotlin source) results in massive I/O overhead. Previous optimizations showed that generating a combined regex cache dynamically using a two-pass `grep` drastically improves performance without duplicating pattern definitions. However, standard `grep` on cached lines generates false positives by matching file paths.
**Action:** Use a constrained regex (`grep -E ':[0-9]+:.*(pattern)'`) when searching the `mktemp` cache file to safely isolate matches to the content portion only. Always use `trap 'rm -f "$FILE"' EXIT` for safe cleanup.
