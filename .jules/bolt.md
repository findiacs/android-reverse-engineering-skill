
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - Two-pass grep architecture for find-api-calls.sh
**Learning:** `find-api-calls.sh` was running multiple recursive `grep` commands across potentially large decompiled Android source trees. Because each pattern triggered a full recursive search, the script scaled poorly on larger repositories.
**Action:** Implemented a two-pass architecture. First, it collects all patterns into a combined regex and runs one `grep -rilZE` pass over the directory to generate a null-separated cache of matching files. Then, it uses `xargs -0 grep` on this cache file for the individual patterns, preserving native output formatting and significantly reducing I/O overhead. Passed `/dev/null` to `xargs grep` to ensure the filename is consistently printed even if the cache contains only a single file.
