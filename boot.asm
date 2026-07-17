; Elite (MSX, Firebird/Mr. Micro, 1987) — boot sector
; Disassembled by Ricardo Bittencourt (bluepenguin@gmail.com)
; Last update at 2026-07-17
;
	output "boot.bin"
	org 0C000h

BDOS                             equ     0F37Dh    ; MSX-DOS BDOS dispatcher, disk BASIC environment entry (CALL 0F37Dh)
BIOS_BASENT                      equ     04022h    ; Disk BASIC entry in the BASIC ROM; boot jumps here when no MSXDOS.SYS
MSXDOS_LOAD                      equ     00100h    ; CP/M TPA load+exec address; MSXDOS.SYS is read here then jumped to
BDOS_DIRIN                       equ     00007h    ; BDOS 07h _DIRIN — direct console input, wait for a key, no echo
BDOS_STROUT                      equ     00009h    ; BDOS 09h _STROUT — output $-terminated string (DE)
BDOS_FOPEN                       equ     0000Fh    ; BDOS 0Fh _FOPEN — open file by FCB (DE); A=0 found, FFh not found
BDOS_SETDTA                      equ     0001Ah    ; BDOS 1Ah _SETDTA — set disk transfer address (DE)
BDOS_RDBLK                       equ     00027h    ; BDOS 27h _RDBLK — random block read (DE=FCB, HL=record count)

BOOT_BPB:
        ; FAT-12 BIOS Parameter Block; disk BIOS loads sector 0 to C000h
        db      0EBh,0FEh,90h ; +00 x86 JMP field (vestigial on MSX; entry is BOOT_ENTRY) ;#C000: EB FE 90
        db      "SNYJX101" ; +03 OEM name                      ;#C003: 53 4E 59 4A 58 31 30 ...
        dw      200h ; +0B bytes per sector (512)              ;#C00B: 00 02
        db      2 ; +0D sectors per cluster                    ;#C00D: 02
        dw      1 ; +0E reserved sectors (the boot sector itself) ;#C00E: 01 00
        db      2 ; +10 number of FAT copies                   ;#C010: 02
        dw      70h ; +11 root directory entries (112)         ;#C011: 70 00
        dw      2D0h ; +13 total logical sectors (720 = 360KB, single-sided 80-track) ;#C013: D0 02
        db      0F8h ; +15 media descriptor byte               ;#C015: F8
        dw      2 ; +16 sectors per FAT                        ;#C016: 02 00
        dw      9 ; +18 sectors per track                      ;#C018: 09 00
        dw      1 ; +1A number of heads (sides)                ;#C01A: 01 00
        dw      0 ; +1C hidden sectors                         ;#C01C: 00 00

BOOT_ENTRY:
        ; Disk BIOS calls here; ret nc on the CY=0 pass, runs on the CY=1 pass
        ; Disk BIOS calls C01E twice. First with CY=0 (this ret nc returns at once —
        ; a "take over early?" hook); then, after its RAM checks, with CY=1, where the
        ; ret nc falls through into BOOT_INIT. See DISK_GAMES.md.
        ret     nc                                             ;#C01E: D0
BOOT_INIT:
        ; Chainload MSXDOS.SYS to 0100h then jp 100h
        ; DE = the kernel continuation (F368h), patched into the CALL operand inside
        ; BOOT_DISK_READ. HL = DISKVE (F323h, the MSX-DOS disk-error vector); the
        ; inc-hl pair below stores BOOT_DISK_READ_PTR there, installing the handler.
        ; A = boot drive, saved to BOOT_DRIVE. Values measured live (#1041).
        ld      (BOOT_DISK_READ+1),de                          ;#C01F: ED 53 59 C0
        ld      (BOOT_DRIVE),a                                 ;#C023: 32 C4 C0
        ld      (hl),low BOOT_DISK_READ_PTR                    ;#C026: 36 56
        inc     hl                                             ;#C028: 23
        ld      (hl),high BOOT_DISK_READ_PTR                   ;#C029: 36 C0
BOOT_LOAD_ATTEMPT:
        ; Load attempt: reset SP, then open+block-read MSXDOS.SYS; retry loops here
        ld      sp,0F51Fh                                      ;#C02B: 31 1F F5
        ; BDOS via the Disk BASIC entry F37D (CALL 0F37Dh per msxdos2_function_calls.md).
        ; c=0Fh = open file (FCB). inc a maps the FFh "not found" result to zero.
        ld      de,FCB_MSXDOS_SYS                              ;#C02E: 11 9F C0
        ld      c,BDOS_FOPEN                                   ;#C031: 0E 0F
        call    BDOS                                           ;#C033: CD 7D F3
        inc     a                                              ;#C036: 3C
        jp      z,BOOT_NO_SYSTEM                               ;#C037: CA 63 C0
        ; c=1Ah = set disk transfer address; DTA = 0100h (CP/M load address).
        ld      de,MSXDOS_LOAD                                 ;#C03A: 11 00 01
        ld      c,BDOS_SETDTA                                  ;#C03D: 0E 1A
        call    BDOS                                           ;#C03F: CD 7D F3
        ; Set FCB_RECSIZE = 1 (record size 1 byte) ahead of the block read.
        ld      hl,1                                           ;#C042: 21 01 00
        ld      (FCB_RECSIZE),hl                               ;#C045: 22 AD C0
        ; c=27h = random block read; HL = record count (3F00h, capped by EOF),
        ; DE = FCB. Loads MSXDOS.SYS at 0100h, then jp 100h runs it.
        ld      hl,3F00h                                       ;#C048: 21 00 3F
        ld      de,FCB_MSXDOS_SYS                              ;#C04B: 11 9F C0
        ld      c,BDOS_RDBLK                                   ;#C04E: 0E 27
        call    BDOS                                           ;#C050: CD 7D F3
        jp      MSXDOS_LOAD                                    ;#C053: C3 00 01

BOOT_DISK_READ_PTR:
        ; dw BOOT_DISK_READ; published into DISKVE (F323h, passed in HL)
        dw      BOOT_DISK_READ                                 ;#C056: 58 C0

BOOT_DISK_READ:
        ; Disk-error handler (via DISKVE); CALL operand patched from DE=F368h
        ; The installed DISK-ERROR handler: MSX-DOS jumps here through DISKVE on
        ; any disk error; the patched CALL resumes the kernel at F368h and C returns
        ; the MSX-DOS error code — (C AND 0FEh)==2 (not-ready) continues, anything
        ; else prints the retry prompt.
        call    0                                              ;#C058: CD 00 00
        ld      a,c                                            ;#C05B: 79
        and     0FEh                                           ;#C05C: E6 FE
        cp      2                                              ;#C05E: FE 02
        jp      nz,BOOT_RETRY                                  ;#C060: C2 6A C0
BOOT_NO_SYSTEM:
        ; MSXDOS.SYS not found; enter Disk BASIC (BIOS_BASENT) or fall to retry
        ; If BOOT_DRIVE is zero, hand off to Disk BASIC at BIOS_BASENT; else retry.
        ld      a,(BOOT_DRIVE)                                 ;#C063: 3A C4 C0
        and     a                                              ;#C066: A7
        jp      z,BIOS_BASENT                                  ;#C067: CA 22 40
BOOT_RETRY:
        ; Print error message, wait for a key, retry the load
        ld      de,TXT_BOOT_ERROR                              ;#C06A: 11 79 C0
        ld      c,BDOS_STROUT                                  ;#C06D: 0E 09
        call    BDOS                                           ;#C06F: CD 7D F3
        ld      c,BDOS_DIRIN                                   ;#C072: 0E 07
        call    BDOS                                           ;#C074: CD 7D F3
        jr      BOOT_LOAD_ATTEMPT                              ;#C077: 18 B2

TXT_BOOT_ERROR:
        ; "Boot error / Press any key for retry", $-terminated for BDOS 09h
        db      "Boot error"                                   ;#C079: 42 6F 6F 74 20 65 72 ...
        db      0Dh, 0Ah                                       ;#C083: 0D 0A
        db      "Press any key for retry"                      ;#C085: 50 72 65 73 73 20 61 ...
        db      0Dh, 0Ah                                       ;#C09C: 0D 0A
        db      "$"                                            ;#C09E: 24

FCB_MSXDOS_SYS:
        ; FCB pre-filled with "MSXDOS  SYS" (drive byte + 8.3 name)
        db      00h                                            ;#C09F: 00
        db      "MSXDOS  SYS"                                  ;#C0A0: 4D 53 58 44 4F 53 20 ...
        db      00h, 00h                                       ;#C0AB: 00 00

FCB_RECSIZE:
        ; FCB record-size field (+0Eh); BOOT_INIT sets it to 1
        dh      "0000"                                         ;#C0AD: 00 00

FCB_TAIL:
        ; FCB current-block / random-record fields (zero at load)
        dh      "00000000000000000000000000000000"             ;#C0AF: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "0000000000"                                   ;#C0BF: 00 00 00 00 00

BOOT_DRIVE:
        ; Boot drive/flag byte saved from A at entry
        dh      "00"                                           ;#C0C4: 00

BOOT_SCRATCH:
        ; Unused tail of the boot sector (zero-filled)
        dh      "00000000000000000000000000000000"             ;#C0C5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C0D5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C0E5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C0F5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C105: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C115: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C125: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C135: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C145: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C155: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C165: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C175: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C185: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C195: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C1A5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C1B5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C1C5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C1D5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#C1E5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "0000000000000000000000"                       ;#C1F5: 00 00 00 00 00 00 00 00 00 00 00

END_POINTER:
        end
