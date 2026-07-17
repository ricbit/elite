# Elite

Complete disassembly of the MSX game by Firebird / Mr.Micro, 1987.


Compile using [sjasmplus](https://github.com/z00m128/sjasmplus).

## Files

This version of Elite was distributed as a single-sided 360kb disk. It has a standard MSXDOS.SYS,
but COMMAND.COM was replaced by a renamed DLOADER.COM. The other files are marked as deleted 
in the directory, the game loads them from absolute sectors.


| File (orig name) | State   | Size (B) | disk offset | part |
|------------------|---------|----------|----------|------------|
| (boot sector)    | live    | 512      | 0x0      | `boot`  |
| MSXDOS.SYS       | live    | 2432     | 0x1800   | stock, skipped |
| COMMAND.COM      | live    | 15104    | 0x4400   | `dloader` |
| EWRITE.COM       | deleted | 512      | 0x4000   | `ewrite` |
| RESET.COM        | deleted | 896      | 0x8000   | `reset` |
| MASTER.BAT       | deleted | 77       | 0x8400   | install script |
| CODE.COM         | deleted | 42752    | 0x8800   | `code` — main game |
| MATRIX.DAT       | deleted | 768      | 0x13000  | `matrix` (data) |
| SHAPES.DAT       | deleted | 8960     | 0x13400  | `shapes` (data) — ship blueprints |
| COCKPIT.DAT      | deleted | 2176     | 0x15800  | `cockpit` (data) |
| CLEANUP          | deleted | 143      | 0x16400  | tokenised BASIC |

## What's in here

The source has symbolic names for all routines and data. I tried to add
semantic information using macros, in order to explain most magic numbers.

## Credits

Disassembly and annotations by Ricardo Bittencourt
(<bluepenguin@gmail.com>).

Presented for historic purposes only, if you are the owner of the IP please contact me.