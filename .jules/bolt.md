## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Optimize multiple greps in bash scripts]
**Learning:** Running `grep` repeatedly over large directories causes massive I/O overhead. Additionally, passing flags like `-i` to wrapper functions without proper parsing causes them to be treated as patterns.
**Action:** Use a single-pass combined regex `grep` to extract potentially matching lines into a temporary file (`mktemp`), then run subsequent specific `grep` queries against this cache file. Always use `shift` in bash wrappers to handle optional flags.
