
## 2024-05-16 - [Optimize basename in bash loops]
**Learning:** Calling the external command `basename` inside loops in shell scripts creates significant subshell process-forking overhead.
**Action:** Use native bash parameter expansion (e.g., `${var##*/}` for basename, and `${var%.ext}` to remove extensions) to achieve the same result orders of magnitude faster.

## 2024-05-18 - [Fix argument parsing for grep wrapper functions]
**Learning:** When passing arguments to a wrapper bash function around `grep`, an argument like `-i` might accidentally be interpreted as the regex pattern if the script doesn't explicitly parse or shift arguments before the mandatory pattern argument.
**Action:** When implementing wrapper functions that accept optional flags (like `-i`), loop through and extract arguments starting with `-` into an `opts` string, then apply `shift`, before accessing the actual positional argument (the pattern).
