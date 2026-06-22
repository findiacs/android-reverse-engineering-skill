
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-06-22 - [Optimize multiple sequential greps in bash scripts]
**Learning:** Running multiple separate `grep` commands across a large directory for different patterns causes massive I/O overhead as the file system is traversed repeatedly.
**Action:** Use a two-pass architecture. First, collect all patterns into a single combined regex and run one case-insensitive `grep -ilE` to find candidates and save their filenames. Then, pipe those filenames into `xargs` to run the individual formatting-preserving `grep` commands only against files known to contain matches.
