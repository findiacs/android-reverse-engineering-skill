
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps with regex caching]
**Learning:** Running multiple `grep -rn` commands across a large directory structure for different patterns incurs massive disk I/O overhead.
**Action:** Use a two-pass "collection and execution" model to build a combined regex array. Run one case-insensitive `grep -rn` with the combined regex and pipe output to a securely created `mktemp` cache file. Then, run specific pattern `grep`s against this smaller cache file. To prevent false positives on cached filename/line-number prefixes, strictly constrain the execution pass regex (e.g., `:[0-9]+:.*($pattern)`).
