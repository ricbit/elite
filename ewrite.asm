; Elite (MSX, Firebird/Mr. Micro, 1987) — EWRITE.COM (install: write sector stream)
; Disassembled by Ricardo Bittencourt (bluepenguin@gmail.com)
; Last update at 2026-07-17
;
	output "ewrite.bin"
	org 00100h

SRC_FILENAMES                    equ     00275h    ; Four 11-byte FCB names: CODE.COM, MATRIX.DAT, SHAPES.DAT, COCKPIT.DAT
FILE_BUF                         equ     004A7h    ; DTA for reading source-file records (RAM beyond the .COM image)

BDOS                             equ     00005h    ; MSX-DOS function dispatcher in the zero page (CP/M-compatible entry)
WBOOT                            equ     00000h    ; warm-boot vector; jp WBOOT aborts back to the system
FCB_DEFAULT                      equ     0005Ch    ; zero-page default FCB (drive byte, then 8.3 name)
FCB_NAME                         equ     0005Dh    ; FCB_DEFAULT+01h: 11-char "NNNNNNNNEEE" name field
FCB_RECSIZE                      equ     0006Ah    ; FCB_DEFAULT+0Eh: record size for block ops (set to the file size)
FCB_SIZE                         equ     0006Ch    ; FCB_DEFAULT+10h: file size in bytes (low word), filled by BDOS_FOPEN
FCB_RANDREC                      equ     0007Dh    ; FCB_DEFAULT+21h: 4-byte random record number, zeroed before BDOS_RDBLK
SECTOR_SIZE                      equ     00200h    ; 512-byte sector: STREAM_BUF capacity and STREAM_LEFT reset value
STREAM_FIRST_SECTOR              equ     001F4h    ; sector 500 — where the stream begins; dloader reads it back here
BDOS_CONOUT                      equ     00002h    ; BDOS 02h _CONOUT — console output (E)
BDOS_STROUT                      equ     00009h    ; BDOS 09h _STROUT — output $-terminated string (DE)
BDOS_FOPEN                       equ     0000Fh    ; BDOS 0Fh _FOPEN — open file by FCB (DE); A=0 found, FFh not found
BDOS_FCLOSE                      equ     00010h    ; BDOS 10h _FCLOSE — close file by FCB (DE)
BDOS_SETDTA                      equ     0001Ah    ; BDOS 1Ah _SETDTA — set disk transfer address (DE)
BDOS_RDBLK                       equ     00027h    ; BDOS 27h _RDBLK — random block read (DE=FCB, HL=record count)
BDOS_WRABS                       equ     00030h    ; BDOS 30h _WRABS — absolute sector write (DE=sector, L=drive, H=count)

        ld      de,TXT_BANNER                                  ;#0100: 11 30 02
        ld      c,BDOS_STROUT                                  ;#0103: 0E 09
        call    BDOS                                           ;#0105: CD 05 00
        xor     a                                              ;#0108: AF
        ld      (FCB_DEFAULT),a                                ;#0109: 32 5C 00
        ld      hl,SRC_FILENAMES                               ;#010C: 21 75 02
        ld      b,4                                            ;#010F: 06 04
EWRITE_FILE_LOOP:
        ; Per source file: open, copy records out, report sectors used
        push    bc                                             ;#0111: C5
        ld      de,FCB_NAME                                    ;#0112: 11 5D 00
        ld      bc,0Bh                                         ;#0115: 01 0B 00
        ldir                                                   ;#0118: ED B0
        push    hl                                             ;#011A: E5
        ld      hl,FCB_NAME                                    ;#011B: 21 5D 00
        ld      b,0Bh                                          ;#011E: 06 0B
PRINT_NAME_LOOP:
        ; Print the 11 FCB name chars via BDOS_CONOUT; B counts, HL walks the name
        ld      e,(hl)                                         ;#0120: 5E
        inc     hl                                             ;#0121: 23
        push    bc                                             ;#0122: C5
        push    hl                                             ;#0123: E5
        ld      c,BDOS_CONOUT                                  ;#0124: 0E 02
        call    BDOS                                           ;#0126: CD 05 00
        pop     hl                                             ;#0129: E1
        pop     bc                                             ;#012A: C1
        djnz    PRINT_NAME_LOOP                                ;#012B: 10 F3
        ld      de,FILE_BUF                                    ;#012D: 11 A7 04
        ld      c,BDOS_SETDTA                                  ;#0130: 0E 1A
        call    BDOS                                           ;#0132: CD 05 00
        ; Open each file (BDOS_FOPEN); on failure print TXT_NOT_FOUND and jp WBOOT.
        ; Otherwise EWRITE_STREAM_FILE reads it whole and streams it out.
        ld      de,FCB_DEFAULT                                 ;#0135: 11 5C 00
        ld      c,BDOS_FOPEN                                   ;#0138: 0E 0F
        call    BDOS                                           ;#013A: CD 05 00
        or      a                                              ;#013D: B7
        jr      z,EWRITE_STREAM_FILE                           ;#013E: 28 0B
        ld      de,TXT_NOT_FOUND                               ;#0140: 11 54 02
        ld      c,BDOS_STROUT                                  ;#0143: 0E 09
        call    BDOS                                           ;#0145: CD 05 00
        jp      WBOOT                                          ;#0148: C3 00 00

EWRITE_STREAM_FILE:
        ; Read the whole file to FILE_BUF, emit its u16 size then the bytes
        ; Zero the FCB random record, set record size := file size, then one BDOS_RDBLK
        ; with HL=1 record reads the whole file to FILE_BUF (any record size 1..FFFFh
        ; is legal; transfers cap at 64K). The u16 size prefix + data bytes emitted
        ; here are exactly the length-prefixed blocks STAGE2_READ_BLK consumes.
        ld      hl,0                                           ;#014B: 21 00 00
        ld      (FCB_RANDREC),hl                               ;#014E: 22 7D 00
        ld      (FCB_RANDREC+2),hl                             ;#0151: 22 7F 00
        ld      hl,(FCB_SIZE)                                  ;#0154: 2A 6C 00
        ld      (FCB_RECSIZE),hl                               ;#0157: 22 6A 00
        ld      hl,1                                           ;#015A: 21 01 00
        ld      de,FCB_DEFAULT                                 ;#015D: 11 5C 00
        ld      c,BDOS_RDBLK                                   ;#0160: 0E 27
        call    BDOS                                           ;#0162: CD 05 00
        ld      de,FCB_DEFAULT                                 ;#0165: 11 5C 00
        ld      c,BDOS_FCLOSE                                  ;#0168: 0E 10
        call    BDOS                                           ;#016A: CD 05 00
        ld      de,STREAM_BUF                                  ;#016D: 11 A7 02
        ld      c,BDOS_SETDTA                                  ;#0170: 0E 1A
        call    BDOS                                           ;#0172: CD 05 00
        ld      hl,(FCB_SIZE)                                  ;#0175: 2A 6C 00
        call    PRINT_SPACE_HEX_WORD                           ;#0178: CD E5 01
        ld      b,h                                            ;#017B: 44
        ld      c,l                                            ;#017C: 4D
        ld      a,c                                            ;#017D: 79
        call    STREAM_PUT_BYTE                                ;#017E: CD F7 01
        ld      a,b                                            ;#0181: 78
        call    STREAM_PUT_BYTE                                ;#0182: CD F7 01
        ld      hl,FILE_BUF                                    ;#0185: 21 A7 04
EWRITE_COPY_LOOP:
        ; Per byte: FILE_BUF -> STREAM_PUT_BYTE; BC counts down the file size
        ld      a,(hl)                                         ;#0188: 7E
        inc     hl                                             ;#0189: 23
        call    STREAM_PUT_BYTE                                ;#018A: CD F7 01
        dec     bc                                             ;#018D: 0B
        ld      a,b                                            ;#018E: 78
        or      c                                              ;#018F: B1
        jr      nz,EWRITE_COPY_LOOP                            ;#0190: 20 F6
        ld      de,TXT_CRLF                                    ;#0192: 11 51 02
        ld      c,BDOS_STROUT                                  ;#0195: 0E 09
        call    BDOS                                           ;#0197: CD 05 00
        pop     hl                                             ;#019A: E1
        pop     bc                                             ;#019B: C1
        dec     b                                              ;#019C: 05
        jp      nz,EWRITE_FILE_LOOP                            ;#019D: C2 11 01
        ld      hl,(STREAM_LEFT)                               ;#01A0: 2A A5 02
        ld      de,SECTOR_SIZE                                 ;#01A3: 11 00 02
        or      a                                              ;#01A6: B7
        sbc     hl,de                                          ;#01A7: ED 52
        call    nz,FLUSH_SECTOR                                ;#01A9: C4 10 02
        ld      de,TXT_SECTORS_USED                            ;#01AC: 11 65 02
        ld      c,BDOS_STROUT                                  ;#01AF: 0E 09
        call    BDOS                                           ;#01B1: CD 05 00
        ; Report the stream extent: STREAM_FIRST_SECTOR, then the last sector
        ; written (STREAM_SECTOR is one past it after the final flush).
        ld      hl,STREAM_FIRST_SECTOR                         ;#01B4: 21 F4 01
        call    PRINT_SPACE_HEX_WORD                           ;#01B7: CD E5 01
        ld      hl,(STREAM_SECTOR)                             ;#01BA: 2A A1 02
        dec     hl                                             ;#01BD: 2B
        call    PRINT_SPACE_HEX_WORD                           ;#01BE: CD E5 01
        ret                                                    ;#01C1: C9

PRINT_HEX_BYTE:
        ; Print A as two hex digits (via PRINT_HEX_DIGIT)
        push    af                                             ;#01C2: F5
        push    bc                                             ;#01C3: C5
        push    de                                             ;#01C4: D5
        push    hl                                             ;#01C5: E5
        push    af                                             ;#01C6: F5
        rra                                                    ;#01C7: 1F
        rra                                                    ;#01C8: 1F
        rra                                                    ;#01C9: 1F
        rra                                                    ;#01CA: 1F
        call    PRINT_HEX_DIGIT                                ;#01CB: CD D7 01
        pop     af                                             ;#01CE: F1
        call    PRINT_HEX_DIGIT                                ;#01CF: CD D7 01
        pop     hl                                             ;#01D2: E1
        pop     de                                             ;#01D3: D1
        pop     bc                                             ;#01D4: C1
        pop     af                                             ;#01D5: F1
        ret                                                    ;#01D6: C9

PRINT_HEX_DIGIT:
        ; Print the low nibble of A as a hex character (BDOS conout)
        and     0Fh                                            ;#01D7: E6 0F
        cp      0Ah                                            ;#01D9: FE 0A
        sbc     a,69h                                          ;#01DB: DE 69
        daa                                                    ;#01DD: 27
        ld      e,a                                            ;#01DE: 5F
        ld      c,BDOS_CONOUT                                  ;#01DF: 0E 02
        call    BDOS                                           ;#01E1: CD 05 00
        ret                                                    ;#01E4: C9

PRINT_SPACE_HEX_WORD:
        ; Print a space then HL as four hex digits
        push    hl                                             ;#01E5: E5
        ld      e,20h                                          ;#01E6: 1E 20
        ld      c,BDOS_CONOUT                                  ;#01E8: 0E 02
        call    BDOS                                           ;#01EA: CD 05 00
        pop     hl                                             ;#01ED: E1
        ld      a,h                                            ;#01EE: 7C
        call    PRINT_HEX_BYTE                                 ;#01EF: CD C2 01
        ld      a,l                                            ;#01F2: 7D
        call    PRINT_HEX_BYTE                                 ;#01F3: CD C2 01
        ret                                                    ;#01F6: C9

STREAM_PUT_BYTE:
        ; Append A to STREAM_BUF; FLUSH_SECTOR when the buffer fills
        push    bc                                             ;#01F7: C5
        push    hl                                             ;#01F8: E5
        ld      hl,(STREAM_PTR)                                ;#01F9: 2A A3 02
        ld      (hl),a                                         ;#01FC: 77
        inc     hl                                             ;#01FD: 23
        ld      (STREAM_PTR),hl                                ;#01FE: 22 A3 02
        ld      hl,(STREAM_LEFT)                               ;#0201: 2A A5 02
        dec     hl                                             ;#0204: 2B
        ld      (STREAM_LEFT),hl                               ;#0205: 22 A5 02
        ld      a,h                                            ;#0208: 7C
        or      l                                              ;#0209: B5
        call    z,FLUSH_SECTOR                                 ;#020A: CC 10 02
        pop     hl                                             ;#020D: E1
        pop     bc                                             ;#020E: C1
        ret                                                    ;#020F: C9

FLUSH_SECTOR:
        ; Write STREAM_BUF to absolute sector STREAM_SECTOR (BDOS 30h), bump it
        ; BDOS_WRABS writes one sector from the DTA (pointed at STREAM_BUF) to sector
        ; DE, then STREAM_SECTOR/STREAM_PTR/STREAM_LEFT reset for the next one.
        ; BDOS_WRABS args: H=1 sector, L=drive A:
        ld      hl,pair(1, 0)                                  ;#0210: 21 00 01
        ld      de,(STREAM_SECTOR)                             ;#0213: ED 5B A1 02
        ld      c,BDOS_WRABS                                   ;#0217: 0E 30
        call    BDOS                                           ;#0219: CD 05 00
        ld      hl,(STREAM_SECTOR)                             ;#021C: 2A A1 02
        inc     hl                                             ;#021F: 23
        ld      (STREAM_SECTOR),hl                             ;#0220: 22 A1 02
        ld      hl,STREAM_BUF                                  ;#0223: 21 A7 02
        ld      (STREAM_PTR),hl                                ;#0226: 22 A3 02
        ld      hl,SECTOR_SIZE                                 ;#0229: 21 00 02
        ld      (STREAM_LEFT),hl                               ;#022C: 22 A5 02
        ret                                                    ;#022F: C9

TXT_BANNER:
        ; "EWRITE V1.0 (c) Mr. Micro Ltd", $-terminated for BDOS 09h
        db      "EWRITE V1.0 (c) Mr. Micro Ltd"                ;#0230: 45 57 52 49 54 45 20 ...
        db      0Ah, 0Dh, 0Ah                                  ;#024D: 0A 0D 0A
        db      "$"                                            ;#0250: 24

TXT_CRLF:
        ; CR/LF, $-terminated
        db      0Ah, 0Dh                                       ;#0251: 0A 0D
        db      "$"                                            ;#0253: 24

TXT_NOT_FOUND:
        ; BEL + "File not found.", $-terminated
        db      07h                                            ;#0254: 07
        db      "File not found.$"                             ;#0255: 46 69 6C 65 20 6E 6F ...

TXT_SECTORS_USED:
        ; CR/LF + "Sectors used:", $-terminated
        db      0Ah, 0Dh                                       ;#0265: 0A 0D
        db      "Sectors used:$CODE    COMMATRIX  DATSHAPES  DATCOCKPIT DAT" ;#0267: 53 65 63 74 6F 72 73 ...

STREAM_SECTOR:
        ; Current output sector; pre-set to STREAM_FIRST_SECTOR — matches the loader
        dw      STREAM_FIRST_SECTOR                            ;#02A1: F4 01

STREAM_PTR:
        ; Write pointer into STREAM_BUF (pre-set to STREAM_BUF)
        dw      STREAM_BUF                                     ;#02A3: A7 02

STREAM_LEFT:
        ; Bytes remaining in STREAM_BUF before a flush (pre-set to SECTOR_SIZE)
        dw      SECTOR_SIZE                                    ;#02A5: 00 02

STREAM_BUF:
        ; 512-byte output sector buffer (only its head lives in the .COM)
        dh      "00000000000000000000000000000000"             ;#02A7: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#02B7: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#02C7: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#02D7: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#02E7: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "000000000000000000"                           ;#02F7: 00 00 00 00 00 00 00 00 00

END_POINTER:
        end
