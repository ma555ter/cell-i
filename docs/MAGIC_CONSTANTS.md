# Magic-number division constants

For divisor d and dividend n, q = (n * M) >> s replaces div d.

## Verified constants (n <= 504)

| d   | M            | s  | Range   |
|-----|--------------|----|---------|
| 168 | 0x30C30C31   | 37 | [0,504] |
| 24  | 0x55555556   | 35 | [0,167] |
| 21  | 0x18618619   | 33 | [0,504] |

Verified by tools/verify_magic.py. Do not change MACROCYCLE without
recomputing constants.
