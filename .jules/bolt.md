
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-24 - [Optimize multi-pattern grep via two-pass architecture]
**Learning:** Running multiple `grep -r` commands sequentially over a large directory is I/O bound and extremely slow, as the entire directory tree is re-scanned for every pattern.
**Action:** Implement a two-pass architecture. First, use `grep -rilZE` to collect all matching files into a single cached list. Then, use `xargs -0` to execute individual `grep` searches only on the cached files, drastically reducing I/O overhead.
