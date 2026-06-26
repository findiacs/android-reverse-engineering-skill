
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps over large directories]
**Learning:** Running many separate `grep` commands across a large decompiled source tree is heavily I/O bound and creates significant performance bottlenecks when parsing Android reverse engineering output.
**Action:** Use a two-pass architecture: combine all regex patterns into a single `grep -ilZE` command to do a fast filtering pass, and then use `xargs -0` along with `/dev/null` to execute the individual category `grep` searches only on the subset of files that actually contained matches. This reduces I/O while preserving native grep formatting, colorization, and context flags.
