
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-17 - [Optimize multiple greps with two-pass regex caching]
**Learning:** Running multiple directory-wide `grep` searches sequentially in a bash script incurs significant I/O overhead as the entire directory is scanned repeatedly.
**Action:** Use a two-pass caching model. In the first pass, collect all search patterns into a single combined regex and use `grep -ilE` to find matching files, saving them to a temporary file. In the second pass, use `xargs -0 grep ... /dev/null` to execute the individual searches only on the cached matching files. Passing `/dev/null` forces `grep` to prefix filenames in its output even if `xargs` processes only one file.
