## 2024-05-18 - Two-Pass Grep Architecture
**Learning:** Running multiple sequential `grep` commands over a large directory tree causes significant I/O overhead as the same files are read repeatedly.
**Action:** Use a two-pass architecture for bash scripts that perform multiple greps over large directories. In Pass 1, collect all patterns and run a combined `grep -ilE` to cache a list of matching files. In Pass 2, use `xargs -0 grep` to run the individual searches only on the subset of files that matched the combined pattern. This preserves native grep formatting and context while massively reducing I/O.

## 2024-05-18 - Two-Pass Grep Architecture
**Learning:** Running multiple sequential `grep` commands over a large directory tree causes significant I/O overhead as the same files are read repeatedly.
**Action:** Use a two-pass architecture for bash scripts that perform multiple greps over large directories. In Pass 1, collect all patterns and run a combined `grep -ilE` to cache a list of matching files. In Pass 2, use `xargs -0 grep` to run the individual searches only on the subset of files that matched the combined pattern. This preserves native grep formatting and context while massively reducing I/O.
