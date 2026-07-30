
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.
## 2023-10-27 - [Optimize bash script multi-grep on large directories]
**Learning:** Running multiple `grep -r` commands on a large directory (e.g. searching through decompiled sources for API endpoints) scales terribly as it repeats full directory I/O each time.
**Action:** Use a two-pass architecture. First pass runs `grep -rilZE` with a combined regex (all search patterns OR'd together) to dump matching filenames into a null-terminated temp file. Second pass uses `xargs -0` to feed those known-good files into the individual `grep` searches, keeping original formatting while drastically reducing I/O.
