
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple sequential greps via I/O caching]
**Learning:** Running multiple sequential `grep` commands against a large directory tree (like a decompiled Android app) causes significant I/O overhead because every file must be read repeatedly.
**Action:** Use a two-pass "collection and execution" model. Pass 1 dynamically collects all regular expressions into a single combined `grep -E` (e.g. `COMBINED_REGEX=$(IFS="|"; echo "${PATTERNS[*]}")`) and outputs matches to a temporary file (`mktemp`). Pass 2 runs the individual `grep` queries against this smaller cache file. To prevent false positives from filenames or line numbers in the cached results, prefix the Pass 2 regex with `:[0-9]+:.*` to match only the content portion. Securely clean up the cache with `trap 'rm -f "$CACHE_FILE"' EXIT`.
