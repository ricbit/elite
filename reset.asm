; Elite (MSX, Firebird/Mr. Micro, 1987) — RESET.COM (install: write default saves)
; Disassembled by Ricardo Bittencourt (bluepenguin@gmail.com)
; Last update at 2026-07-17
;
	output "reset.bin"
	org 00100h

SAVE_IMAGE_BUF                   equ     0D406h    ; 512-byte buffer assembled per sector (name + default data)
WORK_CMDR_NAME                   equ     0E9D2h    ; RAM copy of the default name
WORK_CMDR_DATA                   equ     0EEA0h    ; RAM copy of the default save block

BDOS                             equ     00005h    ; MSX-DOS function dispatcher in the zero page (CP/M-compatible entry)
SAVE_FIRST_SECTOR                equ     002BCh    ; sector 700, first of the 10 commander save slots (700..709)
BDOS_STROUT                      equ     00009h    ; BDOS 09h _STROUT — output $-terminated string (DE)
BDOS_SETDTA                      equ     0001Ah    ; BDOS 1Ah _SETDTA — set disk transfer address (DE)
BDOS_WRABS                       equ     00030h    ; BDOS 30h _WRABS — absolute sector write (DE=sector, L=drive, H=count)

        ld      de,TXT_BANNER                                  ;#0100: 11 5F 01
        ld      c,BDOS_STROUT                                  ;#0103: 0E 09
        call    BDOS                                           ;#0105: CD 05 00
        call    RESET_LOAD_DEFAULT                             ;#0108: CD 1B 01
        ld      hl,SAVE_FIRST_SECTOR                           ;#010B: 21 BC 02
        ld      b,0Ah                                          ;#010E: 06 0A
RESET_WRITE_SLOT:
        ; Per-slot body: write one save sector, inc HL to the next; djnz x10
        push    bc                                             ;#0110: C5
        push    hl                                             ;#0111: E5
        call    WRITE_SAVE_SECTOR                              ;#0112: CD 32 01
        pop     hl                                             ;#0115: E1
        pop     bc                                             ;#0116: C1
        inc     hl                                             ;#0117: 23
        djnz    RESET_WRITE_SLOT                               ;#0118: 10 F6
        ret                                                    ;#011A: C9

RESET_LOAD_DEFAULT:
        ; Copy the default block+name into WORK_CMDR_DATA/WORK_CMDR_NAME
        ld      hl,DEFAULT_COMMANDER_DATA                      ;#011B: 21 84 03
        ld      de,WORK_CMDR_DATA                              ;#011E: 11 A0 EE
        ld      bc,80h                                         ;#0121: 01 80 00
        ldir                                                   ;#0124: ED B0
        ld      hl,DEFAULT_CMDR_NAME                           ;#0126: 21 57 01
        ld      de,WORK_CMDR_NAME                              ;#0129: 11 D2 E9
        ld      bc,0Bh                                         ;#012C: 01 0B 00
        ldir                                                   ;#012F: ED B0
        ret                                                    ;#0131: C9

WRITE_SAVE_SECTOR:
        ; Assemble the save image at SAVE_IMAGE_BUF and absolute-write it
        ; Build the sector image at SAVE_IMAGE_BUF: WORK_CMDR_NAME (11 bytes) then
        ; WORK_CMDR_DATA (80h), point the DTA there, and write to the sector passed
        ; on the stack.
        push    hl                                             ;#0132: E5
        ld      hl,WORK_CMDR_NAME                              ;#0133: 21 D2 E9
        ld      de,SAVE_IMAGE_BUF                              ;#0136: 11 06 D4
        ld      bc,0Bh                                         ;#0139: 01 0B 00
        ldir                                                   ;#013C: ED B0
        ld      hl,WORK_CMDR_DATA                              ;#013E: 21 A0 EE
        ld      c,80h                                          ;#0141: 0E 80
        ldir                                                   ;#0143: ED B0
        ld      de,SAVE_IMAGE_BUF                              ;#0145: 11 06 D4
        ld      c,BDOS_SETDTA                                  ;#0148: 0E 1A
        call    BDOS                                           ;#014A: CD 05 00
        ; BDOS_WRABS args: H=1 sector, L=drive A:
        ld      hl,pair(1, 0)                                  ;#014D: 21 00 01
        pop     de                                             ;#0150: D1
        ld      c,BDOS_WRABS                                   ;#0151: 0E 30
        call    BDOS                                           ;#0153: CD 05 00
        ret                                                    ;#0156: C9

DEFAULT_CMDR_NAME:
        ; "JAMESON"+NUL; the 11-byte copy spills 'RES' from TXT_BANNER into saves
        db      "JAMESON"                                      ;#0157: 4A 41 4D 45 53 4F 4E
        db      00h                                            ;#015E: 00

TXT_BANNER:
        ; "RESET V1.0 … Creating default game data (1..10)", $-terminated
        db      "RESET V1.0 Copyright (c) 1987 Mr. Micro Ltd." ;#015F: 52 45 53 45 54 20 56 ...
        db      0Ah, 0Dh, 0Ah                                  ;#018B: 0A 0D 0A
        db      "Creating default game data (1..10)$"          ;#018E: 43 72 65 61 74 69 6E ...

RESET_UNUSED:
        ; Region not reached by RESET's control flow (resembles init code)
        dh      "F32240F72100D636001101D601AA19ED"             ;#01B1: F3 22 40 F7 21 00 D6 36 00 11 01 D6 01 AA 19 ED
        dh      "B021040411000006183EC31213EDA0ED"             ;#01C1: B0 21 04 04 11 00 00 06 18 3E C3 12 13 ED A0 ED
        dh      "A07BC6055F10F22100001100E7010800"             ;#01D1: A0 7B C6 05 5F 10 F2 21 00 00 11 00 E7 01 08 00
        dh      "EDB03EFF322BE93232E93E01320CE732"             ;#01E1: ED B0 3E FF 32 2B E9 32 32 E9 3E 01 32 0C E7 32
        dh      "08E7322AE9322EE9322FE93244E93E20"             ;#01F1: 08 E7 32 2A E9 32 2E E9 32 2F E9 32 44 E9 3E 20
        dh      "3296EFCD0000CD5702ED5F3236E93237"             ;#0201: 32 96 EF CD 00 00 CD 57 02 ED 5F 32 36 E9 32 37
        dh      "E93238E921B10122A6EF11A5001922A4"             ;#0211: E9 32 38 E9 21 B1 01 22 A6 EF 11 A5 00 19 22 A4
        dh      "EF21C6EE0664E5CD00006FAFCB25CE00"             ;#0221: EF 21 C6 EE 06 64 E5 CD 00 00 6F AF CB 25 CE 00
        dh      "675E2C56CD0000B7F23E02CBF2E17323"             ;#0231: 67 5E 2C 56 CD 00 00 B7 F2 3E 02 CB F2 E1 73 23
        dh      "722310E23AE0F3E6FCF60232E0F3D399"             ;#0241: 72 23 10 E2 3A E0 F3 E6 FC F6 02 32 E0 F3 D3 99
        dh      "3E81D399FBC92100FF110000192200E6"             ;#0251: 3E 81 D3 99 FB C9 21 00 FF 11 00 00 19 22 00 E6
        dh      "2100000620CD7A02280CC5E5EB0604CD"             ;#0261: 21 00 00 06 20 CD 7A 02 28 0C C5 E5 EB 06 04 CD
        dh      "7A0210FBE1C110EDC95E2356237AB3C8"             ;#0271: 7A 02 10 FB E1 C1 10 ED C9 5E 23 56 23 7A B3 C8
        dh      "E52A00E619EBE12B722B732323C9AF32"             ;#0281: E5 2A 00 E6 19 EB E1 2B 72 2B 73 23 23 C9 AF 32
        dh      "A9EF32A8EF329FEF329DEF3297EF328E"             ;#0291: A9 EF 32 A8 EF 32 9F EF 32 9D EF 32 97 EF 32 8E
        dh      "EF3234E93219E93222E73218E9321BE9"             ;#02A1: EF 32 34 E9 32 19 E9 32 22 E7 32 18 E9 32 1B E9
        dh      "321FE93220E93217E9320AE93210E932"             ;#02B1: 32 1F E9 32 20 E9 32 17 E9 32 0A E9 32 10 E9 32
        dh      "13F83215F83216F83229E9329CEF118F"             ;#02C1: 13 F8 32 15 F8 32 16 F8 32 29 E9 32 9C EF 11 8F
        dh      "EF0603CD0000F680121310F73A62F7C6"             ;#02D1: EF 06 03 CD 00 00 F6 80 12 13 10 F7 3A 62 F7 C6
        dh      "02329BEF3E163214F83E603217F83E18"             ;#02E1: 02 32 9B EF 3E 16 32 14 F8 3E 60 32 17 F8 3E 18
        dh      "320FF83210F8C30000F33AE0F3F5E6BF"             ;#02F1: 32 0F F8 32 10 F8 C3 00 00 F3 3A E0 F3 F5 E6 BF
        dh      "D3993E81D3993EFF329EEF3E00F3D399"             ;#0301: D3 99 3E 81 D3 99 3E FF 32 9E EF 3E 00 F3 D3 99
        dh      "3E40D399FB0E183E00CD0000AF329EEF"             ;#0311: 3E 40 D3 99 FB 0E 18 3E 00 CD 00 00 AF 32 9E EF
        dh      "3EFF329EEF3E00F3D3993E60D399FB0E"             ;#0321: 3E FF 32 9E EF 3E 00 F3 D3 99 3E 60 D3 99 FB 0E
        dh      "183EF1CD0000AF329EEF217303CD0000"             ;#0331: 18 3E F1 CD 00 00 AF 32 9E EF 21 73 03 CD 00 00
        dh      "F1F3D3993E81D399FBC9F33AE0F3F5E6"             ;#0341: F1 F3 D3 99 3E 81 D3 99 FB C9 F3 3A E0 F3 F5 E6
        dh      "BFD3993E81D3992A40F7CD00003AC1EE"             ;#0351: BF D3 99 3E 81 D3 99 2A 40 F7 CD 00 00 3A C1 EE
        dh      "B728053E51CD0000F1F3D3993E81D399"             ;#0361: B7 28 05 3E 51 CD 00 00 F1 F3 D3 99 3E 81 D3 99
        dh      "FBC9031603E9BCE9BC160316FFAB17AB"             ;#0371: FB C9 03 16 03 E9 BC E9 BC 16 03 16 FF AB 17 AB
        dh      "E8FFFF"                                       ;#0381: E8 FF FF

DEFAULT_COMMANDER_DATA:
        ; 80h-byte default Elite save (the new-commander starting state)
        ; 80h-byte commander save block (one per slot). At runtime CODE.COM loads it
        ; to F6C0h and marshals it to/from scattered live vars via its COMMANDER_FIELD_MAP
        ; (CODE.COM also embeds an identical default at 7172h). Field layout:
        ; off len  field                        JAMESON default
        ; +00 1   galaxy number (0-7)          00 (galaxy 1)
        ; +01 6   galaxy seed (3 words)        4A 5A 48 02 53 B7 (= 5A4A 0248 B753)
        ; +07 1   current system index         07
        ; +08 1   sound enable                 03
        ; +09 3   cash (24-bit tenths)         E8 03 00 = 100.0 Cr
        ; +0C 1   market randomiser            00
        ; +0D 4   text/glyph buffer (incidental snapshot, not real state)
        ; +11 20  fuel + equipment flags       46=7.0LY fuel, 03 missiles, then ECM/scoop/
        ; pod/bomb/energy-unit/docking/galactic/mission/cloak flags
        ; +25 72  cargo + market table (~18 goods x 4B)
        ; +6D 1   legal status (0 Clean)
        ; +6E 3   combat score (24-bit)
        ; +71 1   kill count
        ; +72 1   text/glyph buffer (1 incidental byte)
        ; +73 1   hyperspace-arrival countdown
        ; +74 1   combat kill counter (per non-promoting kill)
        ; +75 1   mission-briefing screen step (0-6)
        ; +76 1   view mode
        ; +77 1   displayed/selected system (chart & data screens)
        ; +78 1   mission jump countdown (40h=64 arrivals; fires briefing at 0)
        ; +79 4   game clock (sec/min/hr/day)
        ; +7D 3   pad — no checksum (unlike the BBC original)
        dh      "00"                                           ;#0384: 00

        ; Galaxy seed (3 words 5A4Ah,0248h,B753h = the canonical Elite galaxy-1 seed)
        ; at offset +1 in the default commander block.
        dh      "4A5A480253B70703E80300002D3101FF"             ;#0385: 4A 5A 48 02 53 B7 07 03 E8 03 00 00 2D 31 01 FF
        dh      "46030000818000000000000080800000"             ;#0395: 46 03 00 00 81 80 00 00 00 00 00 00 80 80 00 00
        dh      "00000000000000000000000000000000"             ;#03A5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#03B5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#03C5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#03D5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#03E5: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "000000000100004000000000000000"               ;#03F5: 00 00 00 00 01 00 00 40 00 00 00 00 00 00 00

RESET_TAIL:
        ; Trailing data (not reached; contains out-of-range call bytes)
        dh      "00000000000000000000000000000000"             ;#0404: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "2815CDBC274FCD0C1979B728EDFDE5E1"             ;#0414: 28 15 CD BC 27 4F CD 0C 19 79 B7 28 ED FD E5 E1
        dh      "2B2BCD2A2118E3210E29E53A291387C6"             ;#0424: 2B 2B CD 2A 21 18 E3 21 0E 29 E5 3A 29 13 87 C6
        dh      "406F26293001245E2356EBE98829FB29"             ;#0434: 40 6F 26 29 30 01 24 5E 23 56 EB E9 88 29 FB 29
        dh      "2A2AD5404B418542E94261439743AC43"             ;#0444: 2A 2A D5 40 4B 41 85 42 E9 42 61 43 97 43 AC 43
        dh      "382AD002EE435D2A662AA82A3A7F13B7"             ;#0454: 38 2A D0 02 EE 43 5D 2A 66 2A A8 2A 3A 7F 13 B7
        dh      "C8CD2E2FD8CB7EC0AF327F13C9D9CB14"             ;#0464: C8 CD 2E 2F D8 CB 7E C0 AF 32 7F 13 C9 D9 CB 14
        dh      "100B2DCC4A2BDD6600DD2306"                     ;#0474: 10 0B 2D CC 4A 2B DD 66 00 DD 23 06

END_POINTER:
        end
