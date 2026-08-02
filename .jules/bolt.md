
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-12 - [Two-pass grep architecture for faster searches]
**Learning:** Running multiple `grep` commands sequentially over a large directory tree involves significant repetitive I/O overhead.
**Action:** Use a two-pass architecture: combine all search patterns to generate a single cached list of matching files using `grep -rilZE`, and then use `xargs -0` to perform the individual targeted `grep` searches only on those cached files.
