
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## $(date +%Y-%m-%d) - [Optimize grep loops with two-pass xargs cache]
**Learning:** Running many independent `grep` commands across a large directory (e.g. searching decompiled files) incurs massive disk I/O overhead. Also, when passing arguments via a bash function, options like `-i` can be wrongly parsed as the search pattern if not shifted properly.
**Action:** Use a two-pass strategy: first construct a single combined regex and run `grep -ilE` to output matching filenames to a temporary file, then use `xargs` to run the individual `grep` searches only on those matched files. When using `xargs` with `grep`, append `/dev/null` as a final argument to ensure filenames are always printed, even if only one file is passed. For bash function wrappers, handle optional arguments explicitly using `shift`.
