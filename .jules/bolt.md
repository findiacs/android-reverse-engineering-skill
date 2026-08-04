
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimize multiple sequential grep scans in bash]
**Learning:** Running multiple independent `grep` commands sequentially over a large directory causes extreme I/O overhead due to repeatedly scanning the same files, especially for Android decompiled source trees.
**Action:** Implement a two-pass architecture. First, dynamically construct a single combined regex and use `grep -rilZE` to scan the directory once and cache the matching files in a temporary file. Second, execute the individual `grep` searches using `xargs -0` to target only the cached files.
