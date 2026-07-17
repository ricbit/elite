; Elite (MSX, Firebird/Mr. Micro, 1987) — SHAPES.DAT (ship blueprints)
; Disassembled by Ricardo Bittencourt (bluepenguin@gmail.com)
; Last update at 2026-07-17
;
	output "shapes.bin"
	org 00100h


; ---------------------------------------------------------------------------
; File org 0100h is the on-disk pointer base: every stored pointer (the 32
; SHIP_POINTER_TABLE words and each blueprint's verts/edges/faces/name words)
; is 0100h-relative, so labels resolve natively. At load, stage-2 places the
; file at A857h and CODE.COM's RELOCATE_SHAPES adds the A757h bias to every
; pointer in RAM: runtime address = label + 0A757h.
; (scripts/verify_shapes_relocation.py gates the bias arithmetic.)
; ---------------------------------------------------------------------------

        ; --- ship blueprint header  ---
        macro GEOMETRY vertices, edges, faces   ; +8..+0Ah geometry counts
                db      faces, edges, vertices
        endm

        ; +0Bh..+0Ch: dead pad byte + SHIP_ENERGY (hull/shield, seeds SHIP_HEALTH)
        macro SHIP_HULL pad, energy             ; +0Bh..+0Ch
                db      pad, energy
        endm

        ; +0Dh..+0Fh: max draw scale, visibility distance, face-normal/cull flag
        macro SHIP_DRAW scale, vdist, norm      ; +0Dh..+0Fh
                db      scale, vdist, norm
        endm

        ; +10h..+12h: bounding radius, target/collision radius, AI behaviour flags
        macro SHIP_COMBAT radius, hit, behav    ; +10h..+12h
                db      radius, hit, behav
        endm

        ; +13h..+15h: missile flags, loot dropped on kill, aggression RNG threshold
        macro SHIP_AI missile, loot, aggro      ; +13h..+15h
                db      missile, loot, aggro
        endm

        ; +16h..+19h: bounty word (cash on kill) + kill-score word
        macro SHIP_REWARD bounty, score         ; +16h..+19h (two words)
                dw      bounty, score
        endm

        ; VLOG[n] = round(1024*log2(n)): inverse of the vertex antilog so
        ; VERTEX takes decoded signed coords and re-encodes the stored words.
        DEFARRAY VLOG 0, 0, 1024, 1623, 2048, 2378, 2647, 2875, 3072, 3246, 3402, 3542
        DEFARRAY+ VLOG 3671, 3789, 3899, 4001, 4096, 4186, 4270, 4350, 4426, 4498, 4566
        DEFARRAY+ VLOG 4632, 4695, 4755, 4813, 4869, 4923, 4975, 5025, 5073, 5120, 5165
        DEFARRAY+ VLOG 5210, 5252, 5294, 5334, 5374, 5412, 5450, 5486, 5522, 5556, 5590
        DEFARRAY+ VLOG 5624, 5656, 5688, 5719, 5749, 5779, 5809, 5837, 5865, 5893, 5920
        DEFARRAY+ VLOG 5947, 5973, 5999, 6024, 6049, 6073, 6097, 6121, 6144, 6167, 6189
        DEFARRAY+ VLOG 6212, 6234, 6255, 6276, 6297, 6318, 6338, 6358, 6378, 6398, 6417
        DEFARRAY+ VLOG 6436, 6455, 6474, 6492, 6510, 6528, 6546, 6563, 6580, 6598, 6614
        DEFARRAY+ VLOG 6631, 6648, 6664, 6680, 6696, 6712, 6728, 6743, 6758, 6773, 6788
        DEFARRAY+ VLOG 6803, 6818, 6833, 6847, 6861, 6875, 6889, 6903, 6917, 6931, 6944
        DEFARRAY+ VLOG 6957, 6971, 6984, 6997, 7010, 7023, 7035, 7048, 7060, 7073, 7085
        DEFARRAY+ VLOG 7097, 7109, 7121, 7133, 7145, 7156, 7168, 7179, 7191, 7202, 7213
        DEFARRAY+ VLOG 7225, 7236, 7247, 7258, 7268, 7279, 7290, 7300, 7311, 7321, 7332
        DEFARRAY+ VLOG 7342, 7352, 7362, 7372, 7382, 7392, 7402, 7412, 7422, 7432, 7441
        DEFARRAY+ VLOG 7451, 7460, 7470, 7479, 7488, 7498, 7507, 7516, 7525, 7534, 7543
        DEFARRAY+ VLOG 7552, 7561, 7570, 7579, 7587, 7596, 7604, 7613, 7622, 7630, 7638
        DEFARRAY+ VLOG 7647, 7655, 7663, 7672, 7680, 7688, 7696, 7704, 7712, 7720, 7728
        DEFARRAY+ VLOG 7736, 7744, 7752, 7759, 7767, 7775, 7782, 7790, 7797, 7805, 7812
        DEFARRAY+ VLOG 7820, 7827, 7835, 7842, 7849, 7857, 7864, 7871, 7878, 7885, 7892
        DEFARRAY+ VLOG 7899, 7906, 7913, 7920, 7927, 7934, 7941, 7948, 7955, 7961, 7968
        DEFARRAY+ VLOG 7975, 7981, 7988, 7995, 8001, 8008, 8014, 8021, 8027, 8034, 8040
        DEFARRAY+ VLOG 8047, 8053, 8059, 8066, 8072, 8078, 8084, 8090, 8097, 8103, 8109
        DEFARRAY+ VLOG 8115, 8121, 8127, 8133, 8139, 8145, 8151, 8157, 8163, 8169, 8175
        DEFARRAY+ VLOG 8180
        ; encode one signed coord as a sign-magnitude VLOG word (0->FFFFh, bit14=sign)
        macro VWORD v                           ; one coord -> sign-mag log word
                if (v)=0
                        dw      0FFFFh           ; 0 encodes as FFFFh
                elseif (v)<0
                        dw      VLOG[-(v)] | 4000h ; bit14 = sign
                else
                        dw      VLOG[v]
                endif
        endm

        ; one vertex = three signed coords, each VWORD-encoded (6 bytes)
        macro VERTEX x, y, z                     ; decoded coords (see VLOG)
                VWORD x
                VWORD y
                VWORD z
        endm

        ; edge record: the two vertex indices it connects
        macro EDGE v1, v2
                db      v1, v2
        endm

        ; face normal: magnitude byte + 3 antilog component words (x,y,z)
        macro FACE_NORM magnitude, x, y, z      ; normal: scale factor + 3 antilog words
                db      magnitude
                dw      x, y, z
        endm

        ; face's edge-index list, auto-prefixed with the edge-count byte
        macro FACE_EDGES edges                  ; face's edge-index list (group with <>)
                db      .fe_end-.fe_list        ; leading byte = edge count (auto)
.fe_list        db      edges                   ; the edge indices forming the face
.fe_end
        endm


SHIP_POINTER_TABLE:
        ; Blueprint pointers; 32 entries indexed by ship type (0 = unused)
        dw      0                                              ;#0100 00 00
        dw      SHIP_SPACE_STATION                             ;#0102 4F 08
        dw      SHIP_MISSILE                                   ;#0104 81 0B
        dw      SHIP_CARGO_CANISTER                            ;#0106 B2 09
        dw      SHIP_ASTEROID                                  ;#0108 92 11
        dw      SHIP_ESCAPE_CAPSULE                            ;#010A 68 0F
        dw      SHIP_THARGON                                   ;#010C EA 1E
        dw      SHIP_PLATLET                                   ;#010E B4 0C
        dw      SHIP_LETTER_E                                  ;#0110 C9 21
        dw      SHIP_LETTER_L                                  ;#0112 50 22
        dw      SHIP_LETTER_I                                  ;#0114 A1 22
        dw      SHIP_LETTER_T                                  ;#0116 28 23
        dw      SHIP_VIPER                                     ;#0118 EF 1D
        dw      SHIP_FER_DE_LANCE                              ;#011A EC 14
        dw      SHIP_COBRA_MK3                                 ;#011C A5 03
        dw      SHIP_PYTHON                                    ;#011E 7C 18
        dw      SHIP_ANACONDA                                  ;#0120 52 10
        dw      SHIP_COBRA_MK1                                 ;#0122 EF 13
        dw      SHIP_KRAIT                                     ;#0124 69 0E
        dw      SHIP_THARGOID                                  ;#0126 80 1A
        dw      SHIP_BOA                                       ;#0128 AE 12
        dw      SHIP_GECKO                                     ;#012A 8A 0A
        dw      SHIP_MORAY                                     ;#012C 70 17
        dw      SHIP_ADDER                                     ;#012E EC 06
        dw      SHIP_MAMBA                                     ;#0130 37 16
        dw      SHIP_ASP_MK2                                   ;#0132 74 05
        dw      SHIP_SIDEWINDER                                ;#0134 AA 19
        dw      SHIP_WOLF_MK2                                  ;#0136 BB 1F
        dw      SHIP_ORBIT_SHUTTLE                             ;#0138 FA 0C
        dw      SHIP_TRANSPORTER                               ;#013A D0 1B
        dw      SHIP_COUGAR                                    ;#013C 40 01
        dw      SHIP_CONSTRICTOR                               ;#013E 6A 02

SHIP_COUGAR:
        ; Blueprint t30: ptrs, info, name, verts, edges, faces
        dw      SHIP_COUGAR_VERTICES                           ;#0140 60 01
        dw      SHIP_COUGAR_EDGES                              ;#0142 D2 01
        dw      SHIP_COUGAR_FACES                              ;#0144 06 02
        dw      SHIP_COUGAR_NAME                               ;#0146 5A 01
        GEOMETRY vertices=19, edges=26, faces=7                ;#0148: 07 1A 13
        SHIP_HULL pad=31h, energy=0FFh                         ;#014B: 31 FF
        SHIP_DRAW scale=28h, vdist=00h, norm=01h               ;#014D: 28 00 01
        SHIP_COMBAT radius=43h, hit=24h, behav=26h             ;#0150: 43 24 26
        SHIP_AI missile=87h, loot=0FFh, aggro=96h              ;#0153: 87 FF 96
        SHIP_REWARD bounty=1388h, score=03E8h                  ;#0156: 88 13 E8 03

SHIP_COUGAR_NAME:
        ; Ship name (bit7-terminated)
        db      "Cougar"C                                      ;#015A: 43 6F 75 67 61 F2

SHIP_COUGAR_VERTICES:
        ; 19 vertices (6B: 3 antilog words)
        VERTEX x=0, y=5, z=67                                  ;#0160: FF FF 4A 09 44 18
        VERTEX x=-20, y=0, z=40                                ;#0166: 4A 51 FF FF 4A 15
        VERTEX x=-40, y=0, z=-40                               ;#016C: 4A 55 FF FF 4A 55
        VERTEX x=0, y=14, z=-40                                ;#0172: FF FF 3B 0F 4A 55
        VERTEX x=0, y=-14, z=-40                               ;#0178: FF FF 3B 4F 4A 55
        VERTEX x=20, y=0, z=40                                 ;#017E: 4A 11 FF FF 4A 15
        VERTEX x=40, y=0, z=-40                                ;#0184: 4A 15 FF FF 4A 55
        VERTEX x=-36, y=0, z=56                                ;#018A: AE 54 FF FF 3B 17
        VERTEX x=-60, y=0, z=-20                               ;#0190: A1 57 FF FF 4A 51
        VERTEX x=36, y=0, z=56                                 ;#0196: AE 14 FF FF 3B 17
        VERTEX x=60, y=0, z=-20                                ;#019C: A1 17 FF FF 4A 51
        VERTEX x=0, y=7, z=35                                  ;#01A2: FF FF 3B 0B 84 14
        VERTEX x=0, y=8, z=25                                  ;#01A8: FF FF 00 0C 93 12
        VERTEX x=-12, y=2, z=45                                ;#01AE: 57 4E 00 04 F8 15
        VERTEX x=12, y=2, z=45                                 ;#01B4: 57 0E 00 04 F8 15
        VERTEX x=-10, y=6, z=-40                               ;#01BA: 4A 4D 57 0A 4A 55
        VERTEX x=-10, y=-6, z=-40                              ;#01C0: 4A 4D 57 4A 4A 55
        VERTEX x=10, y=-6, z=-40                               ;#01C6: 4A 0D 57 4A 4A 55
        VERTEX x=10, y=6, z=-40                                ;#01CC: 4A 0D 57 0A 4A 55
SHIP_COUGAR_EDGES:
        ; 26 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#01D2: 00 01
        EDGE    1, 7                                           ;#01D4: 01 07
        EDGE    7, 8                                           ;#01D6: 07 08
        EDGE    8, 2                                           ;#01D8: 08 02
        EDGE    2, 3                                           ;#01DA: 02 03
        EDGE    3, 6                                           ;#01DC: 03 06
        EDGE    2, 4                                           ;#01DE: 02 04
        EDGE    4, 6                                           ;#01E0: 04 06
        EDGE    6, 10                                          ;#01E2: 06 0A
        EDGE    10, 9                                          ;#01E4: 0A 09
        EDGE    9, 5                                           ;#01E6: 09 05
        EDGE    5, 0                                           ;#01E8: 05 00
        EDGE    0, 3                                           ;#01EA: 00 03
        EDGE    1, 4                                           ;#01EC: 01 04
        EDGE    5, 4                                           ;#01EE: 05 04
        EDGE    1, 2                                           ;#01F0: 01 02
        EDGE    5, 6                                           ;#01F2: 05 06
        EDGE    12, 13                                         ;#01F4: 0C 0D
        EDGE    13, 11                                         ;#01F6: 0D 0B
        EDGE    11, 14                                         ;#01F8: 0B 0E
        EDGE    14, 12                                         ;#01FA: 0E 0C
        EDGE    15, 16                                         ;#01FC: 0F 10
        EDGE    16, 18                                         ;#01FE: 10 12
        EDGE    18, 17                                         ;#0200: 12 11
        EDGE    17, 15                                         ;#0202: 11 0F
        EDGE    251, 1                                         ;#0204: FB 01

SHIP_COUGAR_FACES:
        ; 7 faces (FACE_NORM + edge-index list)
        ; face normal x=-80.18, y=240.54, z=26.73
        FACE_NORM magnitude=0Ah, x=594Dh, y=1FA4h, z=12F6h     ;#0206: 0A 4D 59 A4 1F F6 12
        FACE_EDGES <0,15,4,12,1,2,3,17,18>                     ;#020D: 09 00 0F 04 0C 01 02 ...

        ; face normal x=80.18, y=240.54, z=26.73
        FACE_NORM magnitude=0Ah, x=194Dh, y=1FA4h, z=12F6h     ;#0217: 0A 4D 19 A4 1F F6 12
        FACE_EDGES <11,12,5,16,8,9,10,20,19>                   ;#021E: 09 0B 0C 05 10 08 09 ...

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=28h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0228: 28 FF FF FF FF FA 5F
        FACE_EDGES <5,4,6,7,21,22,23,24>                       ;#022F: 08 05 04 06 07 15 16 ...

        ; face normal x=-80.18, y=-240.54, z=26.73
        FACE_NORM magnitude=0Ah, x=594Dh, y=5FA4h, z=12F6h     ;#0238: 0A 4D 59 A4 5F F6 12
        FACE_EDGES <13,15,6,1,2,3>                             ;#023F: 06 0D 0F 06 01 02 03

        ; face normal x=80.18, y=-240.54, z=26.73
        FACE_NORM magnitude=0Ah, x=194Dh, y=5FA4h, z=12F6h     ;#0246: 0A 4D 19 A4 5F F6 12
        FACE_EDGES <14,16,7,8,9,10>                            ;#024D: 06 0E 10 07 08 09 0A

        ; face normal x=0, y=-252.39, z=36.07
        FACE_NORM magnitude=07h, x=0FFFFh, y=5FEBh, z=14B1h    ;#0254: 07 FF FF EB 5F B1 14
        FACE_EDGES <14,13,25>                                  ;#025B: 03 0E 0D 19

        ; face normal x=0, y=-252.39, z=36.07
        FACE_NORM magnitude=07h, x=0FFFFh, y=5FEBh, z=14B1h    ;#025F: 07 FF FF EB 5F B1 14
        FACE_EDGES <11,0,25>                                   ;#0266: 03 0B 00 19

SHIP_CONSTRICTOR:
        ; Blueprint t31: ptrs, info, name, verts, edges, faces
        dw      SHIP_CONSTRICTOR_VERTICES                      ;#026A 8F 02
        dw      SHIP_CONSTRICTOR_EDGES                         ;#026C FB 02
        dw      SHIP_CONSTRICTOR_FACES                         ;#026E 2B 03
        dw      SHIP_CONSTRICTOR_NAME                          ;#0270 84 02
        GEOMETRY vertices=18, edges=24, faces=10               ;#0272: 0A 18 12
        SHIP_HULL pad=32h, energy=0FFh                         ;#0275: 32 FF
        SHIP_DRAW scale=28h, vdist=11h, norm=01h               ;#0277: 28 11 01
        SHIP_COMBAT radius=4Bh, hit=24h, behav=3Eh             ;#027A: 4B 24 3E
        SHIP_AI missile=0FFh, loot=72h, aggro=96h              ;#027D: FF 72 96
        SHIP_REWARD bounty=0FA0h, score=1388h                  ;#0280: A0 0F 88 13

SHIP_CONSTRICTOR_NAME:
        ; Ship name (bit7-terminated)
        db      "Constrictor"C                                 ;#0284: 43 6F 6E 73 74 72 69 ...

SHIP_CONSTRICTOR_VERTICES:
        ; 18 vertices (6B: 3 antilog words)
        VERTEX x=20, y=-7, z=80                                ;#028F: 4A 11 3B 4B 4A 19
        VERTEX x=-20, y=-7, z=80                               ;#0295: 4A 51 3B 4B 4A 19
        VERTEX x=-54, y=-7, z=40                               ;#029B: 05 57 3B 4B 4A 15
        VERTEX x=-54, y=-7, z=-40                              ;#02A1: 05 57 3B 4B 4A 55
        VERTEX x=-20, y=13, z=-40                              ;#02A7: 4A 51 CD 0E 4A 55
        VERTEX x=20, y=13, z=-40                               ;#02AD: 4A 11 CD 0E 4A 55
        VERTEX x=54, y=-7, z=-40                               ;#02B3: 05 17 3B 4B 4A 55
        VERTEX x=54, y=-7, z=40                                ;#02B9: 05 17 3B 4B 4A 15
        VERTEX x=20, y=13, z=5                                 ;#02BF: 4A 11 CD 0E 4A 09
        VERTEX x=-20, y=13, z=5                                ;#02C5: 4A 51 CD 0E 4A 09
        VERTEX x=20, y=-7, z=62                                ;#02CB: 4A 11 3B 4B D1 17
        VERTEX x=-20, y=-7, z=62                               ;#02D1: 4A 51 3B 4B D1 17
        VERTEX x=25, y=-7, z=-25                               ;#02D7: 93 12 3B 4B 93 52
        VERTEX x=-25, y=-7, z=-25                              ;#02DD: 93 52 3B 4B 93 52
        VERTEX x=15, y=-7, z=-15                               ;#02E3: A1 0F 3B 4B A1 4F
        VERTEX x=-15, y=-7, z=-15                              ;#02E9: A1 4F 3B 4B A1 4F
        VERTEX x=0, y=-7, z=0                                  ;#02EF: FF FF 3B 4B FF FF
        VERTEX x=0, y=-7, z=80                                 ;#02F5: FF FF 3B 4B 4A 19
SHIP_CONSTRICTOR_EDGES:
        ; 24 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#02FB: 00 01
        EDGE    1, 2                                           ;#02FD: 01 02
        EDGE    1, 9                                           ;#02FF: 01 09
        EDGE    0, 8                                           ;#0301: 00 08
        EDGE    0, 7                                           ;#0303: 00 07
        EDGE    7, 8                                           ;#0305: 07 08
        EDGE    2, 9                                           ;#0307: 02 09
        EDGE    2, 3                                           ;#0309: 02 03
        EDGE    6, 7                                           ;#030B: 06 07
        EDGE    6, 8                                           ;#030D: 06 08
        EDGE    5, 8                                           ;#030F: 05 08
        EDGE    4, 9                                           ;#0311: 04 09
        EDGE    3, 9                                           ;#0313: 03 09
        EDGE    3, 4                                           ;#0315: 03 04
        EDGE    4, 5                                           ;#0317: 04 05
        EDGE    5, 6                                           ;#0319: 05 06
        EDGE    3, 6                                           ;#031B: 03 06
        EDGE    8, 9                                           ;#031D: 08 09
        EDGE    10, 12                                         ;#031F: 0A 0C
        EDGE    12, 14                                         ;#0321: 0C 0E
        EDGE    14, 10                                         ;#0323: 0E 0A
        EDGE    11, 15                                         ;#0325: 0B 0F
        EDGE    13, 15                                         ;#0327: 0D 0F
        EDGE    11, 13                                         ;#0329: 0B 0D

SHIP_CONSTRICTOR_FACES:
        ; 10 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=243.66, z=74.98
        FACE_NORM magnitude=0Eh, x=0FFFFh, y=1FB7h, z=18EAh    ;#032B: 0E FF FF B7 1F EA 18
        FACE_EDGES <0,2,3,17>                                  ;#0332: 04 00 02 03 11

        ; face normal x=-77.99, y=233.96, z=64.96
        FACE_NORM magnitude=14h, x=5924h, y=1F7Bh, z=1816h     ;#0337: 14 24 59 7B 1F 16 18
        FACE_EDGES <1,2,6>                                     ;#033E: 03 01 02 06

        ; face normal x=77.99, y=233.96, z=64.96
        FACE_NORM magnitude=14h, x=1924h, y=1F7Bh, z=1816h     ;#0342: 14 24 19 7B 1F 16 18
        FACE_EDGES <3,4,5>                                     ;#0349: 03 03 04 05

        ; face normal x=132.95, y=217.61, z=0
        FACE_NORM magnitude=15h, x=1C38h, y=1F10h, z=0FFFFh    ;#034D: 15 38 1C 10 1F FF FF
        FACE_EDGES <5,8,9>                                     ;#0354: 03 05 08 09

        ; face normal x=-132.95, y=217.61, z=0
        FACE_NORM magnitude=15h, x=5C38h, y=1F10h, z=0FFFFh    ;#0358: 15 38 5C 10 1F FF FF
        FACE_EDGES <6,7,12>                                    ;#035F: 03 06 07 0C

        ; face normal x=-132.95, y=217.61, z=0
        FACE_NORM magnitude=15h, x=5C38h, y=1F10h, z=0FFFFh    ;#0363: 15 38 5C 10 1F FF FF
        FACE_EDGES <11,12,13>                                  ;#036A: 03 0B 0C 0D

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=0Dh, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#036E: 0D FF FF FA 1F FF FF
        FACE_EDGES <10,11,14,17>                               ;#0375: 04 0A 0B 0E 11

        ; face normal x=132.95, y=217.61, z=0
        FACE_NORM magnitude=15h, x=1C38h, y=1F10h, z=0FFFFh    ;#037A: 15 38 1C 10 1F FF FF
        FACE_EDGES <9,10,15>                                   ;#0381: 03 09 0A 0F

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=28h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0385: 28 FF FF FF FF FA 5F
        FACE_EDGES <13,14,15,16>                               ;#038C: 04 0D 0E 0F 10

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=07h, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#0391: 07 FF FF FA 5F FF FF
        FACE_EDGES <0,1,4,7,8,16,18,19,20,21,22,23>            ;#0398: 0C 00 01 04 07 08 10 ...

SHIP_COBRA_MK3:
        ; Blueprint t14: ptrs, info, name, verts, edges, faces
        dw      SHIP_COBRA_MK3_VERTICES                        ;#03A5 CA 03
        dw      SHIP_COBRA_MK3_EDGES                           ;#03A7 72 04
        dw      SHIP_COBRA_MK3_FACES                           ;#03A9 BE 04
        dw      SHIP_COBRA_MK3_NAME                            ;#03AB BF 03
        GEOMETRY vertices=28, edges=38, faces=15               ;#03AD: 0F 26 1C
        SHIP_HULL pad=4Dh, energy=48h                          ;#03B0: 4D 48
        SHIP_DRAW scale=1Eh, vdist=15h, norm=01h               ;#03B2: 1E 15 01
        SHIP_COMBAT radius=86h, hit=20h, behav=02h             ;#03B5: 86 20 02
        SHIP_AI missile=83h, loot=73h, aggro=64h               ;#03B8: 83 73 64
        SHIP_REWARD bounty=0032h, score=0050h                  ;#03BB: 32 00 50 00

SHIP_COBRA_MK3_NAME:
        ; Ship name (bit7-terminated)
        db      "Cobra MkIII"C                                 ;#03BF: 43 6F 62 72 61 20 4D ...

SHIP_COBRA_MK3_VERTICES:
        ; 28 vertices (6B: 3 antilog words)
        VERTEX x=32, y=0, z=76                                 ;#03CA: 00 14 FF FF FE 18
        VERTEX x=-32, y=0, z=76                                ;#03D0: 00 54 FF FF FE 18
        VERTEX x=0, y=26, z=24                                 ;#03D6: FF FF CD 12 57 12
        VERTEX x=-120, y=-3, z=-8                              ;#03DC: A1 5B 57 46 00 4C
        VERTEX x=120, y=-3, z=-8                               ;#03E2: A1 1B 57 46 00 4C
        VERTEX x=-88, y=16, z=-40                              ;#03E8: D6 59 00 10 4A 55
        VERTEX x=88, y=16, z=-40                               ;#03EE: D6 19 00 10 4A 55
        VERTEX x=128, y=-8, z=-40                              ;#03F4: 00 1C 00 4C 4A 55
        VERTEX x=-128, y=-8, z=-40                             ;#03FA: 00 5C 00 4C 4A 55
        VERTEX x=0, y=26, z=-40                                ;#0400: FF FF CD 12 4A 55
        VERTEX x=-32, y=-24, z=-40                             ;#0406: 00 54 57 52 4A 55
        VERTEX x=32, y=-24, z=-40                              ;#040C: 00 14 57 52 4A 55
        VERTEX x=-36, y=8, z=-40                               ;#0412: AE 54 00 0C 4A 55
        VERTEX x=-8, y=12, z=-40                               ;#0418: 00 4C 57 0E 4A 55
        VERTEX x=8, y=12, z=-40                                ;#041E: 00 0C 57 0E 4A 55
        VERTEX x=36, y=8, z=-40                                ;#0424: AE 14 00 0C 4A 55
        VERTEX x=36, y=-12, z=-40                              ;#042A: AE 14 57 4E 4A 55
        VERTEX x=8, y=-16, z=-40                               ;#0430: 00 0C 00 50 4A 55
        VERTEX x=-8, y=-16, z=-40                              ;#0436: 00 4C 00 50 4A 55
        VERTEX x=-36, y=-12, z=-40                             ;#043C: AE 54 57 4E 4A 55
        VERTEX x=0, y=0, z=76                                  ;#0442: FF FF FF FF FE 18
        VERTEX x=0, y=0, z=90                                  ;#0448: FF FF FF FF F8 19
        VERTEX x=-80, y=-6, z=-40                              ;#044E: 4A 59 57 4A 4A 55
        VERTEX x=-80, y=6, z=-40                               ;#0454: 4A 59 57 0A 4A 55
        VERTEX x=-88, y=0, z=-40                               ;#045A: D6 59 FF FF 4A 55
        VERTEX x=80, y=6, z=-40                                ;#0460: 4A 19 57 0A 4A 55
        VERTEX x=88, y=0, z=-40                                ;#0466: D6 19 FF FF 4A 55
        VERTEX x=80, y=-6, z=-40                               ;#046C: 4A 19 57 4A 4A 55
SHIP_COBRA_MK3_EDGES:
        ; 38 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0472: 00 01
        EDGE    0, 4                                           ;#0474: 00 04
        EDGE    1, 3                                           ;#0476: 01 03
        EDGE    3, 8                                           ;#0478: 03 08
        EDGE    4, 7                                           ;#047A: 04 07
        EDGE    6, 7                                           ;#047C: 06 07
        EDGE    6, 9                                           ;#047E: 06 09
        EDGE    5, 9                                           ;#0480: 05 09
        EDGE    5, 8                                           ;#0482: 05 08
        EDGE    2, 5                                           ;#0484: 02 05
        EDGE    2, 6                                           ;#0486: 02 06
        EDGE    3, 5                                           ;#0488: 03 05
        EDGE    4, 6                                           ;#048A: 04 06
        EDGE    1, 2                                           ;#048C: 01 02
        EDGE    0, 2                                           ;#048E: 00 02
        EDGE    8, 10                                          ;#0490: 08 0A
        EDGE    10, 11                                         ;#0492: 0A 0B
        EDGE    7, 11                                          ;#0494: 07 0B
        EDGE    1, 10                                          ;#0496: 01 0A
        EDGE    0, 11                                          ;#0498: 00 0B
        EDGE    1, 5                                           ;#049A: 01 05
        EDGE    0, 6                                           ;#049C: 00 06
        EDGE    20, 21                                         ;#049E: 14 15
        EDGE    12, 13                                         ;#04A0: 0C 0D
        EDGE    18, 19                                         ;#04A2: 12 13
        EDGE    14, 15                                         ;#04A4: 0E 0F
        EDGE    16, 17                                         ;#04A6: 10 11
        EDGE    15, 16                                         ;#04A8: 0F 10
        EDGE    14, 17                                         ;#04AA: 0E 11
        EDGE    13, 18                                         ;#04AC: 0D 12
        EDGE    12, 19                                         ;#04AE: 0C 13
        EDGE    2, 9                                           ;#04B0: 02 09
        EDGE    22, 24                                         ;#04B2: 16 18
        EDGE    23, 24                                         ;#04B4: 17 18
        EDGE    22, 23                                         ;#04B6: 16 17
        EDGE    25, 26                                         ;#04B8: 19 1A
        EDGE    26, 27                                         ;#04BA: 1A 1B
        EDGE    25, 27                                         ;#04BC: 19 1B

SHIP_COBRA_MK3_FACES:
        ; 15 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=228.02, z=114.01
        FACE_NORM magnitude=22h, x=0FFFFh, y=1F55h, z=1B55h    ;#04BE: 22 FF FF 55 1F 55 1B
        FACE_EDGES <0,13,14,22>                                ;#04C5: 04 00 0D 0E 16

        ; face normal x=-75.29, y=234.28, z=66.92
        FACE_NORM magnitude=1Eh, x=58F0h, y=1F7Dh, z=1842h     ;#04CA: 1E F0 58 7D 1F 42 18
        FACE_EDGES <9,13,20>                                   ;#04D1: 03 09 0D 14

        ; face normal x=75.29, y=234.28, z=66.92
        FACE_NORM magnitude=1Eh, x=18F0h, y=1F7Dh, z=1842h     ;#04D5: 1E F0 18 7D 1F 42 18
        FACE_EDGES <10,14,21>                                  ;#04DC: 03 0A 0E 15

        ; face normal x=-69.70, y=235.23, z=69.70
        FACE_NORM magnitude=1Dh, x=587Eh, y=1F83h, z=187Eh     ;#04E0: 1D 7E 58 83 1F 7E 18
        FACE_EDGES <2,11,20>                                   ;#04E7: 03 02 0B 14

        ; face normal x=69.70, y=235.23, z=69.70
        FACE_NORM magnitude=1Dh, x=187Eh, y=1F83h, z=187Eh     ;#04EB: 1D 7E 18 83 1F 7E 18
        FACE_EDGES <1,12,21>                                   ;#04F2: 03 01 0C 15

        ; face normal x=-29.23, y=253.24, z=0
        FACE_NORM magnitude=1Ah, x=537Ah, y=1FF0h, z=0FFFFh    ;#04F6: 1A 7A 53 F0 1F FF FF
        FACE_EDGES <7,9,31>                                    ;#04FD: 03 07 09 1F

        ; face normal x=29.23, y=253.24, z=0
        FACE_NORM magnitude=1Ah, x=137Ah, y=1FF0h, z=0FFFFh    ;#0501: 1A 7A 13 F0 1F FF FF
        FACE_EDGES <6,10,31>                                   ;#0508: 03 06 0A 1F

        ; face normal x=-129.31, y=219.83, z=0
        FACE_NORM magnitude=3Bh, x=5C0Fh, y=1F1Fh, z=0FFFFh    ;#050C: 3B 0F 5C 1F 1F FF FF
        FACE_EDGES <3,8,11>                                    ;#0513: 03 03 08 0B

        ; face normal x=129.31, y=219.83, z=0
        FACE_NORM magnitude=3Bh, x=1C0Fh, y=1F1Fh, z=0FFFFh    ;#0517: 3B 0F 1C 1F 1F FF FF
        FACE_EDGES <4,5,12>                                    ;#051E: 03 04 05 0C

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=28h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0522: 28 FF FF FF FF FA 5F
        FACE_EDGES <5,6,7,8,15,16,17,23,24,25,26,27,28,29,30,32,33,34,35,36,37> ;#0529: 15 05 06 07 08 0F 10 ...

        ; face normal x=-37.11, y=-247.31, z=49.48
        FACE_NORM magnitude=15h, x=54DBh, y=5FCDh, z=1684h     ;#053F: 15 DB 54 CD 5F 84 16
        FACE_EDGES <2,18>                                      ;#0546: 02 02 12

        ; face normal x=0, y=-250.01, z=50.02
        FACE_NORM magnitude=0Fh, x=0FFFFh, y=5FDDh, z=1694h    ;#0549: 0F FF FF DD 5F 94 16
        FACE_EDGES <0,16,18,19,22>                             ;#0550: 05 00 10 12 13 16

        ; face normal x=37.11, y=-247.31, z=49.48
        FACE_NORM magnitude=15h, x=14DBh, y=5FCDh, z=1684h     ;#0556: 15 DB 14 CD 5F 84 16
        FACE_EDGES <1,19>                                      ;#055D: 02 01 13

        ; face normal x=-37.11, y=-247.31, z=49.48
        FACE_NORM magnitude=15h, x=54DBh, y=5FCDh, z=1684h     ;#0560: 15 DB 54 CD 5F 84 16
        FACE_EDGES <3,15>                                      ;#0567: 02 03 0F

        ; face normal x=37.11, y=-247.31, z=49.48
        FACE_NORM magnitude=15h, x=14DBh, y=5FCDh, z=1684h     ;#056A: 15 DB 14 CD 5F 84 16
        FACE_EDGES <4,17>                                      ;#0571: 02 04 11

SHIP_ASP_MK2:
        ; Blueprint t25: ptrs, info, name, verts, edges, faces
        dw      SHIP_ASP_MK2_VERTICES                          ;#0574 96 05
        dw      SHIP_ASP_MK2_EDGES                             ;#0576 08 06
        dw      SHIP_ASP_MK2_FACES                             ;#0578 44 06
        dw      SHIP_ASP_MK2_NAME                              ;#057A 8E 05
        GEOMETRY vertices=19, edges=30, faces=14               ;#057C: 0E 1E 13
        SHIP_HULL pad=39h, energy=0C8h                         ;#057F: 39 C8
        SHIP_DRAW scale=28h, vdist=12h, norm=01h               ;#0581: 28 12 01
        SHIP_COMBAT radius=46h, hit=10h, behav=26h             ;#0584: 46 10 26
        SHIP_AI missile=01h, loot=31h, aggro=96h               ;#0587: 01 31 96
        SHIP_REWARD bounty=0078h, score=006Eh                  ;#058A: 78 00 6E 00

SHIP_ASP_MK2_NAME:
        ; Ship name (bit7-terminated)
        db      "Asp MkII"C                                    ;#058E: 41 73 70 20 4D 6B 49 ...

SHIP_ASP_MK2_VERTICES:
        ; 19 vertices (6B: 3 antilog words)
        VERTEX x=0, y=-18, z=0                                 ;#0596: FF FF AE 50 FF FF
        VERTEX x=0, y=-9, z=-45                                ;#059C: FF FF AE 4C F8 55
        VERTEX x=43, y=0, z=-45                                ;#05A2: B4 15 FF FF F8 55
        VERTEX x=69, y=-3, z=0                                 ;#05A8: 6F 18 57 46 FF FF
        VERTEX x=43, y=-14, z=28                               ;#05AE: B4 15 3B 4F 3B 13
        VERTEX x=-43, y=0, z=-45                               ;#05B4: B4 55 FF FF F8 55
        VERTEX x=-69, y=-3, z=0                                ;#05BA: 6F 58 57 46 FF FF
        VERTEX x=-43, y=-14, z=28                              ;#05C0: B4 55 3B 4F 3B 13
        VERTEX x=26, y=-7, z=73                                ;#05C6: CD 12 3B 4B C2 18
        VERTEX x=-26, y=-7, z=73                               ;#05CC: CD 52 3B 4B C2 18
        VERTEX x=43, y=14, z=28                                ;#05D2: B4 15 3B 0F 3B 13
        VERTEX x=-43, y=14, z=28                               ;#05D8: B4 55 3B 0F 3B 13
        VERTEX x=0, y=9, z=-45                                 ;#05DE: FF FF AE 0C F8 55
        VERTEX x=-17, y=0, z=-45                               ;#05E4: 5A 50 FF FF F8 55
        VERTEX x=17, y=0, z=-45                                ;#05EA: 5A 10 FF FF F8 55
        VERTEX x=0, y=-4, z=-45                                ;#05F0: FF FF 00 48 F8 55
        VERTEX x=0, y=4, z=-45                                 ;#05F6: FF FF 00 08 F8 55
        VERTEX x=0, y=-7, z=73                                 ;#05FC: FF FF 3B 4B C2 18
        VERTEX x=0, y=-7, z=83                                 ;#0602: FF FF 3B 4B 80 19
SHIP_ASP_MK2_EDGES:
        ; 30 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0608: 00 01
        EDGE    0, 4                                           ;#060A: 00 04
        EDGE    0, 7                                           ;#060C: 00 07
        EDGE    1, 2                                           ;#060E: 01 02
        EDGE    2, 3                                           ;#0610: 02 03
        EDGE    3, 8                                           ;#0612: 03 08
        EDGE    8, 9                                           ;#0614: 08 09
        EDGE    6, 9                                           ;#0616: 06 09
        EDGE    5, 6                                           ;#0618: 05 06
        EDGE    1, 5                                           ;#061A: 01 05
        EDGE    3, 4                                           ;#061C: 03 04
        EDGE    4, 8                                           ;#061E: 04 08
        EDGE    6, 7                                           ;#0620: 06 07
        EDGE    7, 9                                           ;#0622: 07 09
        EDGE    2, 12                                          ;#0624: 02 0C
        EDGE    5, 12                                          ;#0626: 05 0C
        EDGE    10, 12                                         ;#0628: 0A 0C
        EDGE    11, 12                                         ;#062A: 0B 0C
        EDGE    10, 11                                         ;#062C: 0A 0B
        EDGE    6, 11                                          ;#062E: 06 0B
        EDGE    9, 11                                          ;#0630: 09 0B
        EDGE    3, 10                                          ;#0632: 03 0A
        EDGE    8, 10                                          ;#0634: 08 0A
        EDGE    13, 15                                         ;#0636: 0D 0F
        EDGE    15, 14                                         ;#0638: 0F 0E
        EDGE    14, 16                                         ;#063A: 0E 10
        EDGE    16, 13                                         ;#063C: 10 0D
        EDGE    18, 17                                         ;#063E: 12 11
        EDGE    254, 10                                        ;#0640: FE 0A
        EDGE    251, 11                                        ;#0642: FB 0B

SHIP_ASP_MK2_FACES:
        ; 14 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=-251.53, z=41.92
        FACE_NORM magnitude=12h, x=0FFFFh, y=5FE6h, z=158Fh    ;#0644: 12 FF FF E6 5F 8F 15
        FACE_EDGES <1,2,6,11,13,27>                            ;#064B: 06 01 02 06 0B 0D 1B

        ; face normal x=57.55, y=-244.65, z=-43.16
        FACE_NORM magnitude=12h, x=1763h, y=5FBDh, z=55BAh     ;#0652: 12 63 17 BD 5F BA 55
        FACE_EDGES <0,1,3,4,10>                                ;#0659: 05 00 01 03 04 0A

        ; face normal x=-57.55, y=-244.65, z=-43.16
        FACE_NORM magnitude=12h, x=5763h, y=5FBDh, z=55BAh     ;#065F: 12 63 57 BD 5F BA 55
        FACE_EDGES <0,2,8,9,12>                                ;#0666: 05 00 02 08 09 0C

        ; face normal x=0, y=254.10, z=-21.18
        FACE_NORM magnitude=0Ch, x=0FFFFh, y=1FF5h, z=519Eh    ;#066C: 0C FF FF F5 1F 9E 51
        FACE_EDGES <16,17,18>                                  ;#0673: 03 10 11 12

        ; face normal x=0, y=232.07, z=105.54
        FACE_NORM magnitude=18h, x=0FFFFh, y=1F6Fh, z=1AE3h    ;#0677: 18 FF FF 6F 1F E3 1A
        FACE_EDGES <6,18,20,22,27>                             ;#067E: 05 06 12 14 16 1B

        ; face normal x=-100.39, y=230.97, z=-40.17
        FACE_NORM magnitude=19h, x=5A99h, y=1F68h, z=5550h     ;#0684: 19 99 5A 68 1F 50 55
        FACE_EDGES <8,19,29>                                   ;#068B: 03 08 13 1D

        ; face normal x=100.39, y=230.97, z=-40.17
        FACE_NORM magnitude=19h, x=1A99h, y=1F68h, z=5550h     ;#068F: 19 99 1A 68 1F 50 55
        FACE_EDGES <4,21,28>                                   ;#0696: 03 04 15 1C

        ; face normal x=165.77, y=-171.13, z=90.88
        FACE_NORM magnitude=30h, x=1D7Eh, y=5DADh, z=1A06h     ;#069A: 30 7E 1D AD 5D 06 1A
        FACE_EDGES <5,10,11>                                   ;#06A1: 03 05 0A 0B

        ; face normal x=-165.77, y=-171.13, z=90.88
        FACE_NORM magnitude=30h, x=5D7Eh, y=5DADh, z=1A06h     ;#06A5: 30 7E 5D AD 5D 06 1A
        FACE_EDGES <7,12,13>                                   ;#06AC: 03 07 0C 0D

        ; face normal x=199.42, y=102.17, z=121.66
        FACE_NORM magnitude=34h, x=1E8Fh, y=1AB3h, z=1BB5h     ;#06B0: 34 8F 1E B3 1A B5 1B
        FACE_EDGES <5,21,22>                                   ;#06B7: 03 05 15 16

        ; face normal x=-199.42, y=102.17, z=121.66
        FACE_NORM magnitude=34h, x=5E8Fh, y=1AB3h, z=1BB5h     ;#06BB: 34 8F 5E B3 1A B5 1B
        FACE_EDGES <7,19,20>                                   ;#06C2: 03 07 13 14

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=2Dh, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#06C6: 2D FF FF FF FF FA 5F
        FACE_EDGES <3,9,14,15,23,24,25,26>                     ;#06CD: 08 03 09 0E 0F 17 18 ...

        ; face normal x=46.21, y=246.48, z=-46.21
        FACE_NORM magnitude=11h, x=161Fh, y=1FC8h, z=561Fh     ;#06D6: 11 1F 16 C8 1F 1F 56
        FACE_EDGES <14,16,28>                                  ;#06DD: 03 0E 10 1C

        ; face normal x=-46.21, y=246.48, z=-46.21
        FACE_NORM magnitude=11h, x=561Fh, y=1FC8h, z=561Fh     ;#06E1: 11 1F 56 C8 1F 1F 56
        FACE_EDGES <15,17,29>                                  ;#06E8: 03 0F 11 1D

SHIP_ADDER:
        ; Blueprint t23: ptrs, info, name, verts, edges, faces
        dw      SHIP_ADDER_VERTICES                            ;#06EC 0B 07
        dw      SHIP_ADDER_EDGES                               ;#06EE 77 07
        dw      SHIP_ADDER_FACES                               ;#06F0 B1 07
        dw      SHIP_ADDER_NAME                                ;#06F2 06 07
        GEOMETRY vertices=18, edges=29, faces=13               ;#06F4: 0D 1D 12
        SHIP_HULL pad=24h, energy=70h                          ;#06F7: 24 70
        SHIP_DRAW scale=18h, vdist=00h, norm=01h               ;#06F9: 18 00 01
        SHIP_COMBAT radius=32h, hit=10h, behav=26h             ;#06FC: 32 10 26
        SHIP_AI missile=01h, loot=61h, aggro=64h               ;#06FF: 01 61 64
        SHIP_REWARD bounty=0078h, score=0064h                  ;#0702: 78 00 64 00

SHIP_ADDER_NAME:
        ; Ship name (bit7-terminated)
        db      "Adder"C                                       ;#0706: 41 64 64 65 F2

SHIP_ADDER_VERTICES:
        ; 18 vertices (6B: 3 antilog words)
        VERTEX x=-18, y=0, z=40                                ;#070B: AE 50 FF FF 4A 15
        VERTEX x=18, y=0, z=40                                 ;#0711: AE 10 FF FF 4A 15
        VERTEX x=30, y=0, z=-24                                ;#0717: A1 13 FF FF 57 52
        VERTEX x=30, y=0, z=-40                                ;#071D: A1 13 FF FF 4A 55
        VERTEX x=18, y=-7, z=-40                               ;#0723: AE 10 3B 4B 4A 55
        VERTEX x=-18, y=-7, z=-40                              ;#0729: AE 50 3B 4B 4A 55
        VERTEX x=-30, y=0, z=-40                               ;#072F: A1 53 FF FF 4A 55
        VERTEX x=-30, y=0, z=-24                               ;#0735: A1 53 FF FF 57 52
        VERTEX x=-18, y=7, z=-40                               ;#073B: AE 50 3B 0B 4A 55
        VERTEX x=18, y=7, z=-40                                ;#0741: AE 10 3B 0B 4A 55
        VERTEX x=-18, y=7, z=13                                ;#0747: AE 50 3B 0B CD 0E
        VERTEX x=18, y=7, z=13                                 ;#074D: AE 10 3B 0B CD 0E
        VERTEX x=-18, y=-7, z=13                               ;#0753: AE 50 3B 4B CD 0E
        VERTEX x=18, y=-7, z=13                                ;#0759: AE 10 3B 4B CD 0E
        VERTEX x=-11, y=3, z=29                                ;#075F: D6 4D 57 06 6F 13
        VERTEX x=11, y=3, z=29                                 ;#0765: D6 0D 57 06 6F 13
        VERTEX x=11, y=4, z=24                                 ;#076B: D6 0D 00 08 57 12
        VERTEX x=-11, y=4, z=24                                ;#0771: D6 4D 00 08 57 12
SHIP_ADDER_EDGES:
        ; 29 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0777: 00 01
        EDGE    1, 2                                           ;#0779: 01 02
        EDGE    2, 3                                           ;#077B: 02 03
        EDGE    3, 4                                           ;#077D: 03 04
        EDGE    4, 5                                           ;#077F: 04 05
        EDGE    5, 6                                           ;#0781: 05 06
        EDGE    6, 7                                           ;#0783: 06 07
        EDGE    7, 0                                           ;#0785: 07 00
        EDGE    3, 9                                           ;#0787: 03 09
        EDGE    9, 8                                           ;#0789: 09 08
        EDGE    8, 6                                           ;#078B: 08 06
        EDGE    0, 10                                          ;#078D: 00 0A
        EDGE    7, 10                                          ;#078F: 07 0A
        EDGE    1, 11                                          ;#0791: 01 0B
        EDGE    2, 11                                          ;#0793: 02 0B
        EDGE    0, 12                                          ;#0795: 00 0C
        EDGE    7, 12                                          ;#0797: 07 0C
        EDGE    1, 13                                          ;#0799: 01 0D
        EDGE    2, 13                                          ;#079B: 02 0D
        EDGE    10, 11                                         ;#079D: 0A 0B
        EDGE    12, 13                                         ;#079F: 0C 0D
        EDGE    8, 10                                          ;#07A1: 08 0A
        EDGE    9, 11                                          ;#07A3: 09 0B
        EDGE    5, 12                                          ;#07A5: 05 0C
        EDGE    4, 13                                          ;#07A7: 04 0D
        EDGE    14, 15                                         ;#07A9: 0E 0F
        EDGE    15, 16                                         ;#07AB: 0F 10
        EDGE    16, 17                                         ;#07AD: 10 11
        EDGE    17, 14                                         ;#07AF: 11 0E

SHIP_ADDER_FACES:
        ; 13 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=244.32, z=73.28
        FACE_NORM magnitude=0Ah, x=0FFFFh, y=SHIP_WOLF_MK2, z=18C8h ;#07B1: 0A FF FF BB 1F C8 18
        FACE_EDGES <0,11,13,19,25,26,27,28>                    ;#07B8: 08 00 0B 0D 13 19 1A ...

        ; face normal x=0, y=-244.32, z=73.28
        FACE_NORM magnitude=0Ah, x=0FFFFh, y=5FBBh, z=18C8h    ;#07C1: 0A FF FF BB 5F C8 18
        FACE_EDGES <0,15,17,20>                                ;#07C8: 04 00 0F 11 14

        ; face normal x=201.73, y=151.29, z=37.82
        FACE_NORM magnitude=14h, x=1EA0h, y=1CF7h, z=14F7h     ;#07CD: 14 A0 1E F7 1C F7 14
        FACE_EDGES <1,13,14>                                   ;#07D4: 03 01 0D 0E

        ; face normal x=201.73, y=-151.29, z=37.82
        FACE_NORM magnitude=14h, x=1EA0h, y=5CF7h, z=14F7h     ;#07D8: 14 A0 1E F7 5C F7 14
        FACE_EDGES <1,17,18>                                   ;#07DF: 03 01 11 12

        ; face normal x=133.67, y=217.17, z=0
        FACE_NORM magnitude=0Fh, x=1C40h, y=1F0Dh, z=0FFFFh    ;#07E3: 0F 40 1C 0D 1F FF FF
        FACE_EDGES <2,8,14,22>                                 ;#07EA: 04 02 08 0E 16

        ; face normal x=133.67, y=-217.17, z=0
        FACE_NORM magnitude=0Fh, x=1C40h, y=5F0Dh, z=0FFFFh    ;#07EF: 0F 40 1C 0D 5F FF FF
        FACE_EDGES <2,3,18,24>                                 ;#07F6: 04 02 03 12 18

        ; face normal x=-133.67, y=217.17, z=0
        FACE_NORM magnitude=0Fh, x=5C40h, y=1F0Dh, z=0FFFFh    ;#07FB: 0F 40 5C 0D 1F FF FF
        FACE_EDGES <6,10,12,21>                                ;#0802: 04 06 0A 0C 15

        ; face normal x=-133.67, y=-217.17, z=0
        FACE_NORM magnitude=0Fh, x=5C40h, y=5F0Dh, z=0FFFFh    ;#0807: 0F 40 5C 0D 5F FF FF
        FACE_EDGES <5,6,16,23>                                 ;#080E: 04 05 06 10 17

        ; face normal x=-201.73, y=151.29, z=37.82
        FACE_NORM magnitude=14h, x=5EA0h, y=1CF7h, z=14F7h     ;#0813: 14 A0 5E F7 1C F7 14
        FACE_EDGES <7,11,12>                                   ;#081A: 03 07 0B 0C

        ; face normal x=-201.73, y=-151.29, z=37.82
        FACE_NORM magnitude=14h, x=5EA0h, y=5CF7h, z=14F7h     ;#081E: 14 A0 5E F7 5C F7 14
        FACE_EDGES <7,15,16>                                   ;#0825: 03 07 0F 10

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=07h, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#0829: 07 FF FF FA 1F FF FF
        FACE_EDGES <9,19,21,22>                                ;#0830: 04 09 13 15 16

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=07h, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#0835: 07 FF FF FA 5F FF FF
        FACE_EDGES <4,20,23,24>                                ;#083C: 04 04 14 17 18

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=28h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0841: 28 FF FF FF FF FA 5F
        FACE_EDGES <3,8,4,9,5,10>                              ;#0848: 06 03 08 04 09 05 0A

SHIP_SPACE_STATION:
        ; Blueprint t1: ptrs, info, name, verts, edges, faces
        dw      SHIP_SPACE_STATION_VERTICES                    ;#084F 76 08
        dw      SHIP_SPACE_STATION_EDGES                       ;#0851 D6 08
        dw      SHIP_SPACE_STATION_FACES                       ;#0853 0E 09
        dw      SHIP_SPACE_STATION_NAME                        ;#0855 69 08
        GEOMETRY vertices=16, edges=28, faces=14               ;#0857: 0E 1C 10
        SHIP_HULL pad=0D2h, energy=0FFh                        ;#085A: D2 FF
        SHIP_DRAW scale=00h, vdist=00h, norm=01h               ;#085C: 00 00 01
        SHIP_COMBAT radius=0E2h, hit=00h, behav=18h            ;#085F: E2 00 18
        SHIP_AI missile=80h, loot=73h, aggro=00h               ;#0862: 80 73 00
        SHIP_REWARD bounty=0000h, score=01F4h                  ;#0865: 00 00 F4 01

SHIP_SPACE_STATION_NAME:
        ; Ship name (bit7-terminated)
        db      "Space Station"C                               ;#0869: 53 70 61 63 65 20 53 ...

SHIP_SPACE_STATION_VERTICES:
        ; 16 vertices (6B: 3 antilog words)
        VERTEX x=160, y=0, z=160                               ;#0876: 4A 1D FF FF 4A 1D
        VERTEX x=0, y=160, z=160                               ;#087C: FF FF 4A 1D 4A 1D
        VERTEX x=-160, y=0, z=160                              ;#0882: 4A 5D FF FF 4A 1D
        VERTEX x=0, y=-160, z=160                              ;#0888: FF FF 4A 5D 4A 1D
        VERTEX x=160, y=-160, z=0                              ;#088E: 4A 1D 4A 5D FF FF
        VERTEX x=160, y=160, z=0                               ;#0894: 4A 1D 4A 1D FF FF
        VERTEX x=-160, y=160, z=0                              ;#089A: 4A 5D 4A 1D FF FF
        VERTEX x=-160, y=-160, z=0                             ;#08A0: 4A 5D 4A 5D FF FF
        VERTEX x=160, y=0, z=-160                              ;#08A6: 4A 1D FF FF 4A 5D
        VERTEX x=0, y=160, z=-160                              ;#08AC: FF FF 4A 1D 4A 5D
        VERTEX x=-160, y=0, z=-160                             ;#08B2: 4A 5D FF FF 4A 5D
        VERTEX x=0, y=-160, z=-160                             ;#08B8: FF FF 4A 5D 4A 5D
        VERTEX x=10, y=-30, z=160                              ;#08BE: 4A 0D A1 53 4A 1D
        VERTEX x=10, y=30, z=160                               ;#08C4: 4A 0D A1 13 4A 1D
        VERTEX x=-10, y=30, z=160                              ;#08CA: 4A 4D A1 13 4A 1D
        VERTEX x=-10, y=-30, z=160                             ;#08D0: 4A 4D A1 53 4A 1D
SHIP_SPACE_STATION_EDGES:
        ; 28 edges (2B: v1,v2 indices)
        EDGE    0, 3                                           ;#08D6: 00 03
        EDGE    0, 1                                           ;#08D8: 00 01
        EDGE    1, 2                                           ;#08DA: 01 02
        EDGE    2, 3                                           ;#08DC: 02 03
        EDGE    3, 4                                           ;#08DE: 03 04
        EDGE    0, 4                                           ;#08E0: 00 04
        EDGE    0, 5                                           ;#08E2: 00 05
        EDGE    5, 1                                           ;#08E4: 05 01
        EDGE    1, 6                                           ;#08E6: 01 06
        EDGE    2, 6                                           ;#08E8: 02 06
        EDGE    2, 7                                           ;#08EA: 02 07
        EDGE    3, 7                                           ;#08EC: 03 07
        EDGE    8, 11                                          ;#08EE: 08 0B
        EDGE    8, 9                                           ;#08F0: 08 09
        EDGE    9, 10                                          ;#08F2: 09 0A
        EDGE    10, 11                                         ;#08F4: 0A 0B
        EDGE    4, 11                                          ;#08F6: 04 0B
        EDGE    4, 8                                           ;#08F8: 04 08
        EDGE    5, 8                                           ;#08FA: 05 08
        EDGE    5, 9                                           ;#08FC: 05 09
        EDGE    6, 9                                           ;#08FE: 06 09
        EDGE    6, 10                                          ;#0900: 06 0A
        EDGE    7, 10                                          ;#0902: 07 0A
        EDGE    7, 11                                          ;#0904: 07 0B
        EDGE    12, 13                                         ;#0906: 0C 0D
        EDGE    13, 14                                         ;#0908: 0D 0E
        EDGE    14, 15                                         ;#090A: 0E 0F
        EDGE    15, 12                                         ;#090C: 0F 0C

SHIP_SPACE_STATION_FACES:
        ; 14 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=0, z=254.96
        FACE_NORM magnitude=0A0h, x=0FFFFh, y=0FFFFh, z=1FFAh  ;#090E: A0 FF FF FF FF FA 1F
        FACE_EDGES <0,1,2,3,24,25,26,27>                       ;#0915: 08 00 01 02 03 18 19 ...

        ; face normal x=147.25, y=-147.25, z=147.25
        FACE_NORM magnitude=0B9h, x=1CCFh, y=5CCFh, z=1CCFh    ;#091E: B9 CF 1C CF 5C CF 1C
        FACE_EDGES <0,4,5>                                     ;#0925: 03 00 04 05

        ; face normal x=147.25, y=147.25, z=147.25
        FACE_NORM magnitude=0B9h, x=1CCFh, y=1CCFh, z=1CCFh    ;#0929: B9 CF 1C CF 1C CF 1C
        FACE_EDGES <1,6,7>                                     ;#0930: 03 01 06 07

        ; face normal x=-147.25, y=147.25, z=147.25
        FACE_NORM magnitude=0B9h, x=5CCFh, y=1CCFh, z=1CCFh    ;#0934: B9 CF 5C CF 1C CF 1C
        FACE_EDGES <2,8,9>                                     ;#093B: 03 02 08 09

        ; face normal x=-147.25, y=-147.25, z=147.25
        FACE_NORM magnitude=0B9h, x=5CCFh, y=5CCFh, z=1CCFh    ;#093F: B9 CF 5C CF 5C CF 1C
        FACE_EDGES <3,10,11>                                   ;#0946: 03 03 0A 0B

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=0A0h, x=0FFFFh, y=5FFAh, z=0FFFFh  ;#094A: A0 FF FF FA 5F FF FF
        FACE_EDGES <4,11,16,23>                                ;#0951: 04 04 0B 10 17

        ; face normal x=254.96, y=0, z=0
        FACE_NORM magnitude=0A0h, x=1FFAh, y=0FFFFh, z=0FFFFh  ;#0956: A0 FA 1F FF FF FF FF
        FACE_EDGES <5,6,17,18>                                 ;#095D: 04 05 06 11 12

        ; face normal x=-254.96, y=0, z=0
        FACE_NORM magnitude=0A0h, x=5FFAh, y=0FFFFh, z=0FFFFh  ;#0962: A0 FA 5F FF FF FF FF
        FACE_EDGES <9,10,21,22>                                ;#0969: 04 09 0A 15 16

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=0A0h, x=0FFFFh, y=1FFAh, z=0FFFFh  ;#096E: A0 FF FF FA 1F FF FF
        FACE_EDGES <7,8,19,20>                                 ;#0975: 04 07 08 13 14

        ; face normal x=-147.25, y=-147.25, z=-147.25
        FACE_NORM magnitude=0B9h, x=5CCFh, y=5CCFh, z=5CCFh    ;#097A: B9 CF 5C CF 5C CF 5C
        FACE_EDGES <15,22,23>                                  ;#0981: 03 0F 16 17

        ; face normal x=147.25, y=-147.25, z=-147.25
        FACE_NORM magnitude=0B9h, x=1CCFh, y=5CCFh, z=5CCFh    ;#0985: B9 CF 1C CF 5C CF 5C
        FACE_EDGES <12,16,17>                                  ;#098C: 03 0C 10 11

        ; face normal x=147.25, y=147.25, z=-147.25
        FACE_NORM magnitude=0B9h, x=1CCFh, y=1CCFh, z=5CCFh    ;#0990: B9 CF 1C CF 1C CF 5C
        FACE_EDGES <13,18,19>                                  ;#0997: 03 0D 12 13

        ; face normal x=-147.25, y=147.25, z=-147.25
        FACE_NORM magnitude=0B9h, x=5CCFh, y=1CCFh, z=5CCFh    ;#099B: B9 CF 5C CF 1C CF 5C
        FACE_EDGES <14,20,21>                                  ;#09A2: 03 0E 14 15

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=0A0h, x=0FFFFh, y=0FFFFh, z=5FFAh  ;#09A6: A0 FF FF FF FF FA 5F
        FACE_EDGES <12,13,14,15>                               ;#09AD: 04 0C 0D 0E 0F

SHIP_CARGO_CANISTER:
        ; Blueprint t3: ptrs, info, name, verts, edges, faces
        dw      SHIP_CARGO_CANISTER_VERTICES                   ;#09B2 DA 09
        dw      SHIP_CARGO_CANISTER_EDGES                      ;#09B4 16 0A
        dw      SHIP_CARGO_CANISTER_FACES                      ;#09B6 34 0A
        dw      SHIP_CARGO_CANISTER_NAME                       ;#09B8 CC 09
        GEOMETRY vertices=10, edges=15, faces=7                ;#09BA: 07 0F 0A
        SHIP_HULL pad=1Ch, energy=11h                          ;#09BD: 1C 11
        SHIP_DRAW scale=0Fh, vdist=00h, norm=01h               ;#09BF: 0F 00 01
        SHIP_COMBAT radius=32h, hit=00h, behav=18h             ;#09C2: 32 00 18
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#09C5: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#09C8: 00 00 00 00

SHIP_CARGO_CANISTER_NAME:
        ; Ship name (bit7-terminated)
        db      "Cargo Canister"C                              ;#09CC: 43 61 72 67 6F 20 43 ...

SHIP_CARGO_CANISTER_VERTICES:
        ; 10 vertices (6B: 3 antilog words)
        VERTEX x=24, y=16, z=0                                 ;#09DA: 57 12 00 10 FF FF
        VERTEX x=24, y=5, z=15                                 ;#09E0: 57 12 4A 09 A1 0F
        VERTEX x=24, y=-13, z=9                                ;#09E6: 57 12 CD 4E AE 0C
        VERTEX x=24, y=-13, z=-9                               ;#09EC: 57 12 CD 4E AE 4C
        VERTEX x=24, y=5, z=-15                                ;#09F2: 57 12 4A 09 A1 4F
        VERTEX x=-24, y=16, z=0                                ;#09F8: 57 52 00 10 FF FF
        VERTEX x=-24, y=5, z=15                                ;#09FE: 57 52 4A 09 A1 0F
        VERTEX x=-24, y=-13, z=9                               ;#0A04: 57 52 CD 4E AE 0C
        VERTEX x=-24, y=-13, z=-9                              ;#0A0A: 57 52 CD 4E AE 4C
        VERTEX x=-24, y=5, z=-15                               ;#0A10: 57 52 4A 09 A1 4F
SHIP_CARGO_CANISTER_EDGES:
        ; 15 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0A16: 00 01
        EDGE    1, 2                                           ;#0A18: 01 02
        EDGE    2, 3                                           ;#0A1A: 02 03
        EDGE    3, 4                                           ;#0A1C: 03 04
        EDGE    0, 4                                           ;#0A1E: 00 04
        EDGE    0, 5                                           ;#0A20: 00 05
        EDGE    1, 6                                           ;#0A22: 01 06
        EDGE    2, 7                                           ;#0A24: 02 07
        EDGE    3, 8                                           ;#0A26: 03 08
        EDGE    4, 9                                           ;#0A28: 04 09
        EDGE    5, 6                                           ;#0A2A: 05 06
        EDGE    6, 7                                           ;#0A2C: 06 07
        EDGE    7, 8                                           ;#0A2E: 07 08
        EDGE    8, 9                                           ;#0A30: 08 09
        EDGE    9, 5                                           ;#0A32: 09 05

SHIP_CARGO_CANISTER_FACES:
        ; 7 faces (FACE_NORM + edge-index list)
        ; face normal x=254.96, y=0, z=0
        FACE_NORM magnitude=18h, x=1FFAh, y=0FFFFh, z=0FFFFh   ;#0A34: 18 FA 1F FF FF FF FF
        FACE_EDGES <0,1,2,3,4>                                 ;#0A3B: 05 00 01 02 03 04

        ; face normal x=0, y=199.15, z=159.28
        FACE_NORM magnitude=0Dh, x=0FFFFh, y=1E8Dh, z=1D43h    ;#0A41: 0D FF FF 8D 1E 43 1D
        FACE_EDGES <0,5,6,10>                                  ;#0A48: 04 00 05 06 0A

        ; face normal x=0, y=-80.62, z=241.85
        FACE_NORM magnitude=0Dh, x=0FFFFh, y=5955h, z=1FACh    ;#0A4D: 0D FF FF 55 59 AC 1F
        FACE_EDGES <1,6,7,11>                                  ;#0A54: 04 01 06 07 0B

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=0Dh, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#0A59: 0D FF FF FA 5F FF FF
        FACE_EDGES <2,7,8,12>                                  ;#0A60: 04 02 07 08 0C

        ; face normal x=0, y=-80.62, z=-241.85
        FACE_NORM magnitude=0Dh, x=0FFFFh, y=5955h, z=5FACh    ;#0A65: 0D FF FF 55 59 AC 5F
        FACE_EDGES <3,8,9,13>                                  ;#0A6C: 04 03 08 09 0D

        ; face normal x=0, y=199.15, z=-159.28
        FACE_NORM magnitude=0Dh, x=0FFFFh, y=1E8Dh, z=5D43h    ;#0A71: 0D FF FF 8D 1E 43 5D
        FACE_EDGES <4,5,9,14>                                  ;#0A78: 04 04 05 09 0E

        ; face normal x=-254.96, y=0, z=0
        FACE_NORM magnitude=18h, x=5FFAh, y=0FFFFh, z=0FFFFh   ;#0A7D: 18 FA 5F FF FF FF FF
        FACE_EDGES <10,11,12,13,14>                            ;#0A84: 05 0A 0B 0C 0D 0E

SHIP_GECKO:
        ; Blueprint t21: ptrs, info, name, verts, edges, faces
        dw      SHIP_GECKO_VERTICES                            ;#0A8A A9 0A
        dw      SHIP_GECKO_EDGES                               ;#0A8C F7 0A
        dw      SHIP_GECKO_FACES                               ;#0A8E 19 0B
        dw      SHIP_GECKO_NAME                                ;#0A90 A4 0A
        GEOMETRY vertices=13, edges=17, faces=9                ;#0A92: 09 11 0D
        SHIP_HULL pad=27h, energy=0BEh                         ;#0A95: 27 BE
        SHIP_DRAW scale=1Eh, vdist=00h, norm=01h               ;#0A97: 1E 00 01
        SHIP_COMBAT radius=42h, hit=1Ch, behav=26h             ;#0A9A: 42 1C 26
        SHIP_AI missile=82h, loot=42h, aggro=96h               ;#0A9D: 82 42 96
        SHIP_REWARD bounty=0096h, score=005Ah                  ;#0AA0: 96 00 5A 00

SHIP_GECKO_NAME:
        ; Ship name (bit7-terminated)
        db      "Gecko"C                                       ;#0AA4: 47 65 63 6B EF

SHIP_GECKO_VERTICES:
        ; 13 vertices (6B: 3 antilog words)
        VERTEX x=-10, y=-4, z=47                               ;#0AA9: 4A 4D 00 48 38 16
        VERTEX x=10, y=-4, z=47                                ;#0AAF: 4A 0D 00 48 38 16
        VERTEX x=-16, y=8, z=-23                               ;#0AB5: 00 50 00 0C 18 52
        VERTEX x=16, y=8, z=-23                                ;#0ABB: 00 10 00 0C 18 52
        VERTEX x=-66, y=0, z=-3                                ;#0AC1: 2D 58 FF FF 57 46
        VERTEX x=66, y=0, z=-3                                 ;#0AC7: 2D 18 FF FF 57 46
        VERTEX x=-20, y=-14, z=-23                             ;#0ACD: 4A 51 3B 4F 18 52
        VERTEX x=20, y=-14, z=-23                              ;#0AD3: 4A 11 3B 4F 18 52
        VERTEX x=-8, y=-6, z=33                                ;#0AD9: 00 4C 57 4A 2D 14
        VERTEX x=8, y=-6, z=33                                 ;#0ADF: 00 0C 57 4A 2D 14
        VERTEX x=-8, y=-13, z=-16                              ;#0AE5: 00 4C CD 4E 00 50
        VERTEX x=8, y=-13, z=-16                               ;#0AEB: 00 0C CD 4E 00 50
        VERTEX x=0, y=-4, z=47                                 ;#0AF1: FF FF 00 48 38 16
SHIP_GECKO_EDGES:
        ; 17 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0AF7: 00 01
        EDGE    1, 5                                           ;#0AF9: 01 05
        EDGE    5, 3                                           ;#0AFB: 05 03
        EDGE    3, 2                                           ;#0AFD: 03 02
        EDGE    2, 4                                           ;#0AFF: 02 04
        EDGE    4, 0                                           ;#0B01: 04 00
        EDGE    5, 7                                           ;#0B03: 05 07
        EDGE    7, 6                                           ;#0B05: 07 06
        EDGE    6, 4                                           ;#0B07: 06 04
        EDGE    0, 2                                           ;#0B09: 00 02
        EDGE    1, 3                                           ;#0B0B: 01 03
        EDGE    0, 6                                           ;#0B0D: 00 06
        EDGE    1, 7                                           ;#0B0F: 01 07
        EDGE    2, 6                                           ;#0B11: 02 06
        EDGE    3, 7                                           ;#0B13: 03 07
        EDGE    8, 10                                          ;#0B15: 08 0A
        EDGE    9, 11                                          ;#0B17: 09 0B

SHIP_GECKO_FACES:
        ; 9 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=247.31, z=61.83
        FACE_NORM magnitude=04h, x=0FFFFh, y=1FCDh, z=17CDh    ;#0B19: 04 FF FF CD 1F CD 17
        FACE_EDGES <0,3,9,10>                                  ;#0B20: 04 00 03 09 0A

        ; face normal x=0, y=250.01, z=50.02
        FACE_NORM magnitude=05h, x=0FFFFh, y=1FDDh, z=1694h    ;#0B25: 05 FF FF DD 1F 94 16
        FACE_EDGES <1,2,10>                                    ;#0B2C: 03 01 02 0A

        ; face normal x=56.70, y=-245.64, z=37.80
        FACE_NORM magnitude=0Dh, x=174Dh, y=5FC3h, z=14F6h     ;#0B30: 0D 4D 17 C3 5F F6 14
        FACE_EDGES <1,6,12>                                    ;#0B37: 03 01 06 0C

        ; face normal x=0, y=-250.85, z=45.62
        FACE_NORM magnitude=0Bh, x=0FFFFh, y=5FE2h, z=160Ch    ;#0B3B: 0B FF FF E2 5F 0C 16
        FACE_EDGES <0,7,11,12,15,16>                           ;#0B42: 06 00 07 0B 0C 0F 10

        ; face normal x=-56.70, y=-245.64, z=37.80
        FACE_NORM magnitude=0Dh, x=574Dh, y=5FC3h, z=14F6h     ;#0B49: 0D 4D 57 C3 5F F6 14
        FACE_EDGES <5,8,11>                                    ;#0B50: 03 05 08 0B

        ; face normal x=0, y=250.01, z=50.02
        FACE_NORM magnitude=05h, x=0FFFFh, y=1FDDh, z=1694h    ;#0B54: 05 FF FF DD 1F 94 16
        FACE_EDGES <4,5,9>                                     ;#0B5B: 03 04 05 09

        ; face normal x=-99.10, y=18.02, z=-234.28
        FACE_NORM magnitude=1Ch, x=5A86h, y=10B0h, z=5F7Dh     ;#0B5F: 1C 86 5A B0 10 7D 5F
        FACE_EDGES <4,8,13>                                    ;#0B66: 03 04 08 0D

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=17h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0B6A: 17 FF FF FF FF FA 5F
        FACE_EDGES <3,7,13,14>                                 ;#0B71: 04 03 07 0D 0E

        ; face normal x=99.10, y=18.02, z=-234.28
        FACE_NORM magnitude=1Ch, x=1A86h, y=10B0h, z=5F7Dh     ;#0B76: 1C 86 1A B0 10 7D 5F
        FACE_EDGES <2,6,14>                                    ;#0B7D: 03 02 06 0E

SHIP_MISSILE:
        ; Blueprint t2: ptrs, info, name, verts, edges, faces
        dw      SHIP_MISSILE_VERTICES                          ;#0B81 A2 0B
        dw      SHIP_MISSILE_EDGES                             ;#0B83 08 0C
        dw      SHIP_MISSILE_FACES                             ;#0B85 38 0C
        dw      SHIP_MISSILE_NAME                              ;#0B87 9B 0B
        GEOMETRY vertices=17, edges=24, faces=9                ;#0B89: 09 18 11
        SHIP_HULL pad=26h, energy=01h                          ;#0B8C: 26 01
        SHIP_DRAW scale=38h, vdist=00h, norm=01h               ;#0B8E: 38 00 01
        SHIP_COMBAT radius=44h, hit=28h, behav=18h             ;#0B91: 44 28 18
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#0B94: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#0B97: 00 00 00 00

SHIP_MISSILE_NAME:
        ; Ship name (bit7-terminated)
        db      "Missile"C                                     ;#0B9B: 4D 69 73 73 69 6C E5

SHIP_MISSILE_VERTICES:
        ; 17 vertices (6B: 3 antilog words)
        VERTEX x=0, y=0, z=68                                  ;#0BA2: FF FF FF FF 5A 18
        VERTEX x=8, y=-8, z=36                                 ;#0BA8: 00 0C 00 4C AE 14
        VERTEX x=8, y=8, z=36                                  ;#0BAE: 00 0C 00 0C AE 14
        VERTEX x=-8, y=8, z=36                                 ;#0BB4: 00 4C 00 0C AE 14
        VERTEX x=-8, y=-8, z=36                                ;#0BBA: 00 4C 00 4C AE 14
        VERTEX x=8, y=8, z=-44                                 ;#0BC0: 00 0C 00 0C D6 55
        VERTEX x=8, y=-8, z=-44                                ;#0BC6: 00 0C 00 4C D6 55
        VERTEX x=-8, y=-8, z=-44                               ;#0BCC: 00 4C 00 4C D6 55
        VERTEX x=-8, y=8, z=-44                                ;#0BD2: 00 4C 00 0C D6 55
        VERTEX x=12, y=12, z=-44                               ;#0BD8: 57 0E 57 0E D6 55
        VERTEX x=12, y=-12, z=-44                              ;#0BDE: 57 0E 57 4E D6 55
        VERTEX x=-12, y=-12, z=-44                             ;#0BE4: 57 4E 57 4E D6 55
        VERTEX x=-12, y=12, z=-44                              ;#0BEA: 57 4E 57 0E D6 55
        VERTEX x=-8, y=8, z=-12                                ;#0BF0: 00 4C 00 0C 57 4E
        VERTEX x=-8, y=-8, z=-12                               ;#0BF6: 00 4C 00 4C 57 4E
        VERTEX x=8, y=8, z=-12                                 ;#0BFC: 00 0C 00 0C 57 4E
        VERTEX x=8, y=-8, z=-12                                ;#0C02: 00 0C 00 4C 57 4E
SHIP_MISSILE_EDGES:
        ; 24 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0C08: 00 01
        EDGE    0, 2                                           ;#0C0A: 00 02
        EDGE    0, 3                                           ;#0C0C: 00 03
        EDGE    0, 4                                           ;#0C0E: 00 04
        EDGE    1, 2                                           ;#0C10: 01 02
        EDGE    1, 4                                           ;#0C12: 01 04
        EDGE    3, 4                                           ;#0C14: 03 04
        EDGE    2, 3                                           ;#0C16: 02 03
        EDGE    2, 5                                           ;#0C18: 02 05
        EDGE    1, 6                                           ;#0C1A: 01 06
        EDGE    4, 7                                           ;#0C1C: 04 07
        EDGE    3, 8                                           ;#0C1E: 03 08
        EDGE    7, 8                                           ;#0C20: 07 08
        EDGE    5, 8                                           ;#0C22: 05 08
        EDGE    5, 6                                           ;#0C24: 05 06
        EDGE    6, 7                                           ;#0C26: 06 07
        EDGE    6, 10                                          ;#0C28: 06 0A
        EDGE    5, 9                                           ;#0C2A: 05 09
        EDGE    8, 12                                          ;#0C2C: 08 0C
        EDGE    7, 11                                          ;#0C2E: 07 0B
        EDGE    9, 15                                          ;#0C30: 09 0F
        EDGE    10, 16                                         ;#0C32: 0A 10
        EDGE    12, 13                                         ;#0C34: 0C 0D
        EDGE    11, 14                                         ;#0C36: 0B 0E

SHIP_MISSILE_FACES:
        ; 9 faces (FACE_NORM + edge-index list)
        ; face normal x=-247.31, y=0, z=61.83
        FACE_NORM magnitude=10h, x=5FCDh, y=0FFFFh, z=17CDh    ;#0C38: 10 CD 5F FF FF CD 17
        FACE_EDGES <2,3,6>                                     ;#0C3F: 03 02 03 06

        ; face normal x=0, y=-247.31, z=61.83
        FACE_NORM magnitude=10h, x=0FFFFh, y=5FCDh, z=17CDh    ;#0C43: 10 FF FF CD 5F CD 17
        FACE_EDGES <0,3,5>                                     ;#0C4A: 03 00 03 05

        ; face normal x=247.31, y=0, z=61.83
        FACE_NORM magnitude=10h, x=1FCDh, y=0FFFFh, z=17CDh    ;#0C4E: 10 CD 1F FF FF CD 17
        FACE_EDGES <0,1,4>                                     ;#0C55: 03 00 01 04

        ; face normal x=0, y=247.31, z=61.83
        FACE_NORM magnitude=10h, x=0FFFFh, y=1FCDh, z=17CDh    ;#0C59: 10 FF FF CD 1F CD 17
        FACE_EDGES <1,2,7>                                     ;#0C60: 03 01 02 07

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=08h, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#0C64: 08 FF FF FA 5F FF FF
        FACE_EDGES <5,9,10,15,16,19,21,23>                     ;#0C6B: 08 05 09 0A 0F 10 13 ...

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=08h, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#0C74: 08 FF FF FA 1F FF FF
        FACE_EDGES <7,8,11,13,17,18,20,22>                     ;#0C7B: 08 07 08 0B 0D 11 12 ...

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=2Ch, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0C84: 2C FF FF FF FF FA 5F
        FACE_EDGES <12,13,14,15,16,17,18,19>                   ;#0C8B: 08 0C 0D 0E 0F 10 11 ...

        ; face normal x=254.96, y=0, z=0
        FACE_NORM magnitude=08h, x=1FFAh, y=0FFFFh, z=0FFFFh   ;#0C94: 08 FA 1F FF FF FF FF
        FACE_EDGES <4,8,9,14,20,21,17,16>                      ;#0C9B: 08 04 08 09 0E 14 15 ...

        ; face normal x=-254.96, y=0, z=0
        FACE_NORM magnitude=08h, x=5FFAh, y=0FFFFh, z=0FFFFh   ;#0CA4: 08 FA 5F FF FF FF FF
        FACE_EDGES <6,10,11,12,22,23,18,19>                    ;#0CAB: 08 06 0A 0B 0C 16 17 ...

SHIP_PLATLET:
        ; Blueprint t7: ptrs, info, name, verts, edges, faces
        dw      SHIP_PLATLET_VERTICES                          ;#0CB4 D5 0C
        dw      SHIP_PLATLET_EDGES                             ;#0CB6 ED 0C
        dw      SHIP_PLATLET_FACES                             ;#0CB8 F5 0C
        dw      SHIP_PLATLET_NAME                              ;#0CBA CE 0C
        GEOMETRY vertices=4, edges=4, faces=1                  ;#0CBC: 01 04 04
        SHIP_HULL pad=27h, energy=00h                          ;#0CBF: 27 00
        SHIP_DRAW scale=14h, vdist=00h, norm=00h               ;#0CC1: 14 00 00
        SHIP_COMBAT radius=2Fh, hit=00h, behav=18h             ;#0CC4: 2F 00 18
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#0CC7: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#0CCA: 00 00 00 00

SHIP_PLATLET_NAME:
        ; Ship name (bit7-terminated)
        db      "Platlet"C                                     ;#0CCE: 50 6C 61 74 6C 65 F4

SHIP_PLATLET_VERTICES:
        ; 4 vertices (6B: 3 antilog words)
        VERTEX x=-15, y=-22, z=-9                              ;#0CD5: A1 4F D6 51 AE 4C
        VERTEX x=-15, y=38, z=-9                               ;#0CDB: A1 4F FE 14 AE 4C
        VERTEX x=19, y=32, z=11                                ;#0CE1: FE 10 00 14 D6 0D
        VERTEX x=10, y=-46, z=6                                ;#0CE7: 4A 0D 18 56 57 0A
SHIP_PLATLET_EDGES:
        ; 4 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0CED: 00 01
        EDGE    1, 2                                           ;#0CEF: 01 02
        EDGE    2, 3                                           ;#0CF1: 02 03
        EDGE    3, 0                                           ;#0CF3: 03 00

SHIP_PLATLET_FACES:
        ; 1 faces (FACE_NORM + edge-index list)
        FACE_EDGES <0,1,2,3>                                   ;#0CF5: 04 00 01 02 03

SHIP_ORBIT_SHUTTLE:
        ; Blueprint t28: ptrs, info, name, verts, edges, faces
        dw      SHIP_ORBIT_SHUTTLE_VERTICES                    ;#0CFA 21 0D
        dw      SHIP_ORBIT_SHUTTLE_EDGES                       ;#0CFC 93 0D
        dw      SHIP_ORBIT_SHUTTLE_FACES                       ;#0CFE CF 0D
        dw      SHIP_ORBIT_SHUTTLE_NAME                        ;#0D00 14 0D
        GEOMETRY vertices=19, edges=30, faces=13               ;#0D02: 0D 1E 13
        SHIP_HULL pad=1Fh, energy=70h                          ;#0D05: 1F 70
        SHIP_DRAW scale=08h, vdist=00h, norm=01h               ;#0D07: 08 00 01
        SHIP_COMBAT radius=27h, hit=10h, behav=09h             ;#0D0A: 27 10 09
        SHIP_AI missile=01h, loot=81h, aggro=32h               ;#0D0D: 01 81 32
        SHIP_REWARD bounty=0000h, score=0003h                  ;#0D10: 00 00 03 00

SHIP_ORBIT_SHUTTLE_NAME:
        ; Ship name (bit7-terminated)
        db      "Orbit Shuttle"C                               ;#0D14: 4F 72 62 69 74 20 53 ...

SHIP_ORBIT_SHUTTLE_VERTICES:
        ; 19 vertices (6B: 3 antilog words)
        VERTEX x=0, y=-17, z=23                                ;#0D21: FF FF 5A 50 18 12
        VERTEX x=-17, y=0, z=23                                ;#0D27: 5A 50 FF FF 18 12
        VERTEX x=0, y=18, z=23                                 ;#0D2D: FF FF AE 10 18 12
        VERTEX x=18, y=0, z=23                                 ;#0D33: AE 10 FF FF 18 12
        VERTEX x=-20, y=-20, z=-27                             ;#0D39: 4A 51 4A 51 05 53
        VERTEX x=-20, y=20, z=-27                              ;#0D3F: 4A 51 4A 11 05 53
        VERTEX x=20, y=20, z=-27                               ;#0D45: 4A 11 4A 11 05 53
        VERTEX x=20, y=-20, z=-27                              ;#0D4B: 4A 11 4A 51 05 53
        VERTEX x=5, y=0, z=-27                                 ;#0D51: 4A 09 FF FF 05 53
        VERTEX x=0, y=-2, z=-27                                ;#0D57: FF FF 00 44 05 53
        VERTEX x=-5, y=0, z=-27                                ;#0D5D: 4A 49 FF FF 05 53
        VERTEX x=0, y=3, z=-27                                 ;#0D63: FF FF 57 06 05 53
        VERTEX x=0, y=-9, z=35                                 ;#0D69: FF FF AE 4C 84 14
        VERTEX x=3, y=-1, z=31                                 ;#0D6F: 57 06 00 40 D1 13
        VERTEX x=4, y=11, z=25                                 ;#0D75: 00 08 D6 0D 93 12
        VERTEX x=11, y=4, z=25                                 ;#0D7B: D6 0D 00 08 93 12
        VERTEX x=-3, y=-1, z=31                                ;#0D81: 57 46 00 40 D1 13
        VERTEX x=-3, y=11, z=25                                ;#0D87: 57 46 D6 0D 93 12
        VERTEX x=-10, y=4, z=25                                ;#0D8D: 4A 4D 00 08 93 12
SHIP_ORBIT_SHUTTLE_EDGES:
        ; 30 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0D93: 00 01
        EDGE    1, 2                                           ;#0D95: 01 02
        EDGE    2, 3                                           ;#0D97: 02 03
        EDGE    0, 3                                           ;#0D99: 00 03
        EDGE    0, 7                                           ;#0D9B: 00 07
        EDGE    0, 4                                           ;#0D9D: 00 04
        EDGE    1, 4                                           ;#0D9F: 01 04
        EDGE    1, 5                                           ;#0DA1: 01 05
        EDGE    2, 5                                           ;#0DA3: 02 05
        EDGE    2, 6                                           ;#0DA5: 02 06
        EDGE    3, 6                                           ;#0DA7: 03 06
        EDGE    3, 7                                           ;#0DA9: 03 07
        EDGE    4, 5                                           ;#0DAB: 04 05
        EDGE    5, 6                                           ;#0DAD: 05 06
        EDGE    6, 7                                           ;#0DAF: 06 07
        EDGE    4, 7                                           ;#0DB1: 04 07
        EDGE    0, 12                                          ;#0DB3: 00 0C
        EDGE    1, 12                                          ;#0DB5: 01 0C
        EDGE    2, 12                                          ;#0DB7: 02 0C
        EDGE    3, 12                                          ;#0DB9: 03 0C
        EDGE    8, 9                                           ;#0DBB: 08 09
        EDGE    9, 10                                          ;#0DBD: 09 0A
        EDGE    10, 11                                         ;#0DBF: 0A 0B
        EDGE    8, 11                                          ;#0DC1: 08 0B
        EDGE    13, 14                                         ;#0DC3: 0D 0E
        EDGE    14, 15                                         ;#0DC5: 0E 0F
        EDGE    13, 15                                         ;#0DC7: 0D 0F
        EDGE    16, 17                                         ;#0DC9: 10 11
        EDGE    17, 18                                         ;#0DCB: 11 12
        EDGE    16, 18                                         ;#0DCD: 10 12

SHIP_ORBIT_SHUTTLE_FACES:
        ; 13 faces (FACE_NORM + edge-index list)
        ; face normal x=-162.00, y=-162.00, z=112.10
        FACE_NORM magnitude=14h, x=5D5Ch, y=5D5Ch, z=1B3Ch     ;#0DCF: 14 5C 5D 5C 5D 3C 1B
        FACE_EDGES <0,16,17>                                   ;#0DD6: 03 00 10 11

        ; face normal x=0, y=-254.62, z=14.15
        FACE_NORM magnitude=12h, x=0FFFFh, y=5FF8h, z=0F4Ah    ;#0DDA: 12 FF FF F8 5F 4A 0F
        FACE_EDGES <4,5,15>                                    ;#0DE1: 03 04 05 0F

        ; face normal x=-169.98, y=-169.98, z=84.99
        FACE_NORM magnitude=12h, x=5DA3h, y=5DA3h, z=19A3h     ;#0DE5: 12 A3 5D A3 5D A3 19
        FACE_EDGES <0,5,6>                                     ;#0DEC: 03 00 05 06

        ; face normal x=-254.62, y=0, z=14.15
        FACE_NORM magnitude=12h, x=5FF8h, y=0FFFFh, z=0F4Ah    ;#0DF0: 12 F8 5F FF FF 4A 0F
        FACE_EDGES <6,7,12>                                    ;#0DF7: 03 06 07 0C

        ; face normal x=-177.50, y=163.76, z=81.88
        FACE_NORM magnitude=13h, x=5DE3h, y=1D6Ch, z=196Ch     ;#0DFB: 13 E3 5D 6C 1D 6C 19
        FACE_EDGES <1,7,8>                                     ;#0E02: 03 01 07 08

        ; face normal x=0, y=254.62, z=13.40
        FACE_NORM magnitude=13h, x=0FFFFh, y=1FF8h, z=0EFAh    ;#0E06: 13 FF FF F8 1F FA 0E
        FACE_EDGES <8,9,13>                                    ;#0E0D: 03 08 09 0D

        ; face normal x=171.36, y=171.36, z=79.10
        FACE_NORM magnitude=13h, x=1DAFh, y=1DAFh, z=1939h     ;#0E11: 13 AF 1D AF 1D 39 19
        FACE_EDGES <2,9,10>                                    ;#0E18: 03 02 09 0A

        ; face normal x=254.62, y=0, z=13.40
        FACE_NORM magnitude=13h, x=1FF8h, y=0FFFFh, z=0EFAh    ;#0E1C: 13 F8 1F FF FF FA 0E
        FACE_EDGES <10,11,14>                                  ;#0E23: 03 0A 0B 0E

        ; face normal x=163.76, y=-177.50, z=81.88
        FACE_NORM magnitude=13h, x=1D6Ch, y=5DE3h, z=196Ch     ;#0E27: 13 6C 1D E3 5D 6C 19
        FACE_EDGES <3,4,11>                                    ;#0E2E: 03 03 04 0B

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=1Bh, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#0E32: 1B FF FF FF FF FA 5F
        FACE_EDGES <12,13,14,15,20,21,22,23>                   ;#0E39: 08 0C 0D 0E 0F 14 15 ...

        ; face normal x=-97.51, y=97.51, z=214.54
        FACE_NORM magnitude=1Ah, x=5A6Eh, y=1A6Eh, z=1EFBh     ;#0E42: 1A 6E 5A 6E 1A FB 1E
        FACE_EDGES <1,17,18,27,28,29>                          ;#0E49: 06 01 11 12 1B 1C 1D

        ; face normal x=97.51, y=97.51, z=214.54
        FACE_NORM magnitude=1Ah, x=1A6Eh, y=1A6Eh, z=1EFBh     ;#0E50: 1A 6E 1A 6E 1A FB 1E
        FACE_EDGES <2,18,19,24,25,26>                          ;#0E57: 06 02 12 13 18 19 1A

        ; face normal x=156.93, y=-169.06, z=108.66
        FACE_NORM magnitude=15h, x=1D2Dh, y=5D9Bh, z=1B0Eh     ;#0E5E: 15 2D 1D 9B 5D 0E 1B
        FACE_EDGES <3,16,19>                                   ;#0E65: 03 03 10 13

SHIP_KRAIT:
        ; Blueprint t18: ptrs, info, name, verts, edges, faces
        dw      SHIP_KRAIT_VERTICES                            ;#0E69 88 0E
        dw      SHIP_KRAIT_EDGES                               ;#0E6B EE 0E
        dw      SHIP_KRAIT_FACES                               ;#0E6D 18 0F
        dw      SHIP_KRAIT_NAME                                ;#0E6F 83 0E
        GEOMETRY vertices=17, edges=21, faces=6                ;#0E71: 06 15 11
        SHIP_HULL pad=3Dh, energy=0B4h                         ;#0E74: 3D B4
        SHIP_DRAW scale=1Eh, vdist=00h, norm=01h               ;#0E76: 1E 00 01
        SHIP_COMBAT radius=50h, hit=20h, behav=26h             ;#0E79: 50 20 26
        SHIP_AI missile=00h, loot=0C1h, aggro=64h              ;#0E7C: 00 C1 64
        SHIP_REWARD bounty=0064h, score=005Ah                  ;#0E7F: 64 00 5A 00

SHIP_KRAIT_NAME:
        ; Ship name (bit7-terminated)
        db      "Krait"C                                       ;#0E83: 4B 72 61 69 F4

SHIP_KRAIT_VERTICES:
        ; 17 vertices (6B: 3 antilog words)
        VERTEX x=0, y=0, z=96                                  ;#0E88: FF FF FF FF 57 1A
        VERTEX x=0, y=18, z=-48                                ;#0E8E: FF FF AE 10 57 56
        VERTEX x=0, y=-18, z=-48                               ;#0E94: FF FF AE 50 57 56
        VERTEX x=90, y=0, z=-3                                 ;#0E9A: F8 19 FF FF 57 46
        VERTEX x=-90, y=0, z=-3                                ;#0EA0: F8 59 FF FF 57 46
        VERTEX x=90, y=0, z=87                                 ;#0EA6: F8 19 FF FF C6 19
        VERTEX x=-90, y=0, z=87                                ;#0EAC: F8 59 FF FF C6 19
        VERTEX x=0, y=5, z=53                                  ;#0EB2: FF FF 4A 09 E9 16
        VERTEX x=0, y=7, z=38                                  ;#0EB8: FF FF 3B 0B FE 14
        VERTEX x=-18, y=7, z=19                                ;#0EBE: AE 50 3B 0B FE 10
        VERTEX x=18, y=7, z=19                                 ;#0EC4: AE 10 3B 0B FE 10
        VERTEX x=18, y=11, z=-39                               ;#0ECA: AE 10 D6 0D 24 55
        VERTEX x=18, y=-11, z=-39                              ;#0ED0: AE 10 D6 4D 24 55
        VERTEX x=36, y=0, z=-30                                ;#0ED6: AE 14 FF FF A1 53
        VERTEX x=-18, y=11, z=-39                              ;#0EDC: AE 50 D6 0D 24 55
        VERTEX x=-18, y=-11, z=-39                             ;#0EE2: AE 50 D6 4D 24 55
        VERTEX x=-36, y=0, z=-30                               ;#0EE8: AE 54 FF FF A1 53
SHIP_KRAIT_EDGES:
        ; 21 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0EEE: 00 01
        EDGE    0, 2                                           ;#0EF0: 00 02
        EDGE    0, 3                                           ;#0EF2: 00 03
        EDGE    0, 4                                           ;#0EF4: 00 04
        EDGE    1, 4                                           ;#0EF6: 01 04
        EDGE    4, 2                                           ;#0EF8: 04 02
        EDGE    2, 3                                           ;#0EFA: 02 03
        EDGE    3, 1                                           ;#0EFC: 03 01
        EDGE    3, 5                                           ;#0EFE: 03 05
        EDGE    4, 6                                           ;#0F00: 04 06
        EDGE    1, 2                                           ;#0F02: 01 02
        EDGE    7, 10                                          ;#0F04: 07 0A
        EDGE    8, 10                                          ;#0F06: 08 0A
        EDGE    7, 9                                           ;#0F08: 07 09
        EDGE    8, 9                                           ;#0F0A: 08 09
        EDGE    11, 13                                         ;#0F0C: 0B 0D
        EDGE    13, 12                                         ;#0F0E: 0D 0C
        EDGE    12, 11                                         ;#0F10: 0C 0B
        EDGE    14, 15                                         ;#0F12: 0E 0F
        EDGE    15, 16                                         ;#0F14: 0F 10
        EDGE    16, 14                                         ;#0F16: 10 0E

SHIP_KRAIT_FACES:
        ; 6 faces (FACE_NORM + edge-index list)
        ; face normal x=41.78, y=250.68, z=20.89
        FACE_NORM magnitude=0Ch, x=158Ah, y=1FE1h, z=118Ah     ;#0F18: 0C 8A 15 E1 1F 8A 11
        FACE_EDGES <0,2,7,8,11,12>                             ;#0F1F: 06 00 02 07 08 0B 0C

        ; face normal x=41.78, y=-250.68, z=20.89
        FACE_NORM magnitude=0Ch, x=158Ah, y=5FE1h, z=118Ah     ;#0F26: 0C 8A 15 E1 5F 8A 11
        FACE_EDGES <1,2,6,8>                                   ;#0F2D: 04 01 02 06 08

        ; face normal x=-41.78, y=-250.68, z=20.89
        FACE_NORM magnitude=0Ch, x=558Ah, y=5FE1h, z=118Ah     ;#0F32: 0C 8A 55 E1 5F 8A 11
        FACE_EDGES <1,3,5,9>                                   ;#0F39: 04 01 03 05 09

        ; face normal x=-41.78, y=250.68, z=20.89
        FACE_NORM magnitude=0Ch, x=558Ah, y=1FE1h, z=118Ah     ;#0F3E: 0C 8A 55 E1 1F 8A 11
        FACE_EDGES <0,3,4,9,13,14>                             ;#0F45: 06 00 03 04 09 0D 0E

        ; face normal x=114.01, y=0, z=-228.02
        FACE_NORM magnitude=2Ah, x=1B55h, y=0FFFFh, z=5F55h    ;#0F4C: 2A 55 1B FF FF 55 5F
        FACE_EDGES <6,7,10,15,16,17>                           ;#0F53: 06 06 07 0A 0F 10 11

        ; face normal x=-114.01, y=0, z=-228.02
        FACE_NORM magnitude=2Ah, x=5B55h, y=0FFFFh, z=5F55h    ;#0F5A: 2A 55 5B FF FF 55 5F
        FACE_EDGES <4,5,10,18,19,20>                           ;#0F61: 06 04 05 0A 12 13 14

SHIP_ESCAPE_CAPSULE:
        ; Blueprint t5: ptrs, info, name, verts, edges, faces
        dw      SHIP_ESCAPE_CAPSULE_VERTICES                   ;#0F68 90 0F
        dw      SHIP_ESCAPE_CAPSULE_EDGES                      ;#0F6A D2 0F
        dw      SHIP_ESCAPE_CAPSULE_FACES                      ;#0F6C F2 0F
        dw      SHIP_ESCAPE_CAPSULE_NAME                       ;#0F6E 82 0F
        GEOMETRY vertices=11, edges=16, faces=8                ;#0F70: 08 10 0B
        SHIP_HULL pad=1Eh, energy=28h                          ;#0F73: 1E 28
        SHIP_DRAW scale=17h, vdist=00h, norm=01h               ;#0F75: 17 00 01
        SHIP_COMBAT radius=26h, hit=18h, behav=0Ah             ;#0F78: 26 18 0A
        SHIP_AI missile=00h, loot=00h, aggro=32h               ;#0F7B: 00 00 32
        SHIP_REWARD bounty=0000h, score=005Ah                  ;#0F7E: 00 00 5A 00

SHIP_ESCAPE_CAPSULE_NAME:
        ; Ship name (bit7-terminated)
        db      "Escape Capsule"C                              ;#0F82: 45 73 63 61 70 65 20 ...

SHIP_ESCAPE_CAPSULE_VERTICES:
        ; 11 vertices (6B: 3 antilog words)
        VERTEX x=10, y=-10, z=35                               ;#0F90: 4A 0D 4A 4D 84 14
        VERTEX x=-10, y=-10, z=35                              ;#0F96: 4A 4D 4A 4D 84 14
        VERTEX x=5, y=6, z=15                                  ;#0F9C: 4A 09 57 0A A1 0F
        VERTEX x=-5, y=6, z=15                                 ;#0FA2: 4A 49 57 0A A1 0F
        VERTEX x=15, y=-10, z=25                               ;#0FA8: A1 0F 4A 4D 93 12
        VERTEX x=-15, y=-10, z=25                              ;#0FAE: A1 4F 4A 4D 93 12
        VERTEX x=26, y=-10, z=-25                              ;#0FB4: CD 12 4A 4D 93 52
        VERTEX x=-26, y=-10, z=-25                             ;#0FBA: CD 52 4A 4D 93 52
        VERTEX x=8, y=14, z=-25                                ;#0FC0: 00 0C 3B 0F 93 52
        VERTEX x=-8, y=14, z=-25                               ;#0FC6: 00 4C 3B 0F 93 52
        VERTEX x=0, y=-10, z=35                                ;#0FCC: FF FF 4A 4D 84 14
SHIP_ESCAPE_CAPSULE_EDGES:
        ; 16 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#0FD2: 00 01
        EDGE    1, 5                                           ;#0FD4: 01 05
        EDGE    5, 7                                           ;#0FD6: 05 07
        EDGE    7, 6                                           ;#0FD8: 07 06
        EDGE    6, 4                                           ;#0FDA: 06 04
        EDGE    4, 0                                           ;#0FDC: 04 00
        EDGE    0, 2                                           ;#0FDE: 00 02
        EDGE    1, 3                                           ;#0FE0: 01 03
        EDGE    4, 2                                           ;#0FE2: 04 02
        EDGE    5, 3                                           ;#0FE4: 05 03
        EDGE    2, 8                                           ;#0FE6: 02 08
        EDGE    8, 6                                           ;#0FE8: 08 06
        EDGE    3, 9                                           ;#0FEA: 03 09
        EDGE    9, 7                                           ;#0FEC: 09 07
        EDGE    2, 3                                           ;#0FEE: 02 03
        EDGE    8, 9                                           ;#0FF0: 08 09

SHIP_ESCAPE_CAPSULE_FACES:
        ; 8 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=197.40, z=161.45
        FACE_NORM magnitude=0Eh, x=0FFFFh, y=1E80h, z=1D57h    ;#0FF2: 0E FF FF 80 1E 57 1D
        FACE_EDGES <0,6,7,14>                                  ;#0FF9: 04 00 06 07 0E

        ; face normal x=0, y=248.99, z=55.33
        FACE_NORM magnitude=09h, x=0FFFFh, y=1FD7h, z=1729h    ;#0FFE: 09 FF FF D7 1F 29 17
        FACE_EDGES <10,12,14,15>                               ;#1005: 04 0A 0C 0E 0F

        ; face normal x=180.90, y=160.80, z=80.40
        FACE_NORM magnitude=0Dh, x=1DFFh, y=1D51h, z=1951h     ;#100A: 0D FF 1D 51 1D 51 19
        FACE_EDGES <5,6,8>                                     ;#1011: 03 05 06 08

        ; face normal x=-180.90, y=160.80, z=80.40
        FACE_NORM magnitude=0Dh, x=5DFFh, y=1D51h, z=1951h     ;#1015: 0D FF 5D 51 1D 51 19
        FACE_EDGES <1,7,9>                                     ;#101C: 03 01 07 09

        ; face normal x=200.09, y=150.07, z=50.02
        FACE_NORM magnitude=0Ah, x=1E94h, y=1CEBh, z=1694h     ;#1020: 0A 94 1E EB 1C 94 16
        FACE_EDGES <4,8,10,11>                                 ;#1027: 04 04 08 0A 0B

        ; face normal x=-200.09, y=150.07, z=50.02
        FACE_NORM magnitude=0Ah, x=5E94h, y=1CEBh, z=1694h     ;#102C: 0A 94 5E EB 1C 94 16
        FACE_EDGES <2,9,12,13>                                 ;#1033: 04 02 09 0C 0D

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=19h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#1038: 19 FF FF FF FF FA 5F
        FACE_EDGES <3,11,13,15>                                ;#103F: 04 03 0B 0D 0F

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=0Ah, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#1044: 0A FF FF FA 5F FF FF
        FACE_EDGES <0,1,2,3,4,5>                               ;#104B: 06 00 01 02 03 04 05

SHIP_ANACONDA:
        ; Blueprint t16: ptrs, info, name, verts, edges, faces
        dw      SHIP_ANACONDA_VERTICES                         ;#1052 74 10
        dw      SHIP_ANACONDA_EDGES                            ;#1054 CE 10
        dw      SHIP_ANACONDA_FACES                            ;#1056 00 11
        dw      SHIP_ANACONDA_NAME                             ;#1058 6C 10
        GEOMETRY vertices=15, edges=25, faces=12               ;#105A: 0C 19 0F
        SHIP_HULL pad=4Fh, energy=70h                          ;#105D: 4F 70
        SHIP_DRAW scale=0Eh, vdist=0Ch, norm=01h               ;#105F: 0E 0C 01
        SHIP_COMBAT radius=5Ah, hit=0Ch, behav=02h             ;#1062: 5A 0C 02
        SHIP_AI missile=83h, loot=83h, aggro=64h               ;#1065: 83 83 64
        SHIP_REWARD bounty=0000h, score=005Ah                  ;#1068: 00 00 5A 00

SHIP_ANACONDA_NAME:
        ; Ship name (bit7-terminated)
        db      "Anaconda"C                                    ;#106C: 41 6E 61 63 6F 6E 64 ...

SHIP_ANACONDA_VERTICES:
        ; 15 vertices (6B: 3 antilog words)
        VERTEX x=0, y=7, z=-58                                 ;#1074: FF FF 3B 0B 6F 57
        VERTEX x=-43, y=-13, z=-37                             ;#107A: B4 55 CD 4E D6 54
        VERTEX x=-26, y=-47, z=-3                              ;#1080: CD 52 38 56 57 46
        VERTEX x=26, y=-47, z=-3                               ;#1086: CD 12 38 56 57 46
        VERTEX x=43, y=-13, z=-37                              ;#108C: B4 15 CD 4E D6 54
        VERTEX x=0, y=48, z=-49                                ;#1092: FF FF 57 16 75 56
        VERTEX x=-69, y=15, z=-15                              ;#1098: 6F 58 A1 0F A1 4F
        VERTEX x=-43, y=-39, z=40                              ;#109E: B4 55 24 55 4A 15
        VERTEX x=43, y=-39, z=40                               ;#10A4: B4 15 24 55 4A 15
        VERTEX x=69, y=15, z=-15                               ;#10AA: 6F 18 A1 0F A1 4F
        VERTEX x=-43, y=53, z=-23                              ;#10B0: B4 55 E9 16 18 52
        VERTEX x=-69, y=-1, z=32                               ;#10B6: 6F 58 00 40 00 14
        VERTEX x=0, y=0, z=254                                 ;#10BC: FF FF FF FF F4 1F
        VERTEX x=69, y=-1, z=32                                ;#10C2: 6F 18 00 40 00 14
        VERTEX x=43, y=53, z=-23                               ;#10C8: B4 15 E9 16 18 52
SHIP_ANACONDA_EDGES:
        ; 25 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#10CE: 00 01
        EDGE    1, 2                                           ;#10D0: 01 02
        EDGE    2, 3                                           ;#10D2: 02 03
        EDGE    3, 4                                           ;#10D4: 03 04
        EDGE    0, 4                                           ;#10D6: 00 04
        EDGE    0, 5                                           ;#10D8: 00 05
        EDGE    1, 6                                           ;#10DA: 01 06
        EDGE    2, 7                                           ;#10DC: 02 07
        EDGE    3, 8                                           ;#10DE: 03 08
        EDGE    4, 9                                           ;#10E0: 04 09
        EDGE    5, 10                                          ;#10E2: 05 0A
        EDGE    6, 10                                          ;#10E4: 06 0A
        EDGE    6, 11                                          ;#10E6: 06 0B
        EDGE    7, 11                                          ;#10E8: 07 0B
        EDGE    7, 12                                          ;#10EA: 07 0C
        EDGE    8, 12                                          ;#10EC: 08 0C
        EDGE    8, 13                                          ;#10EE: 08 0D
        EDGE    9, 13                                          ;#10F0: 09 0D
        EDGE    9, 14                                          ;#10F2: 09 0E
        EDGE    5, 14                                          ;#10F4: 05 0E
        EDGE    10, 14                                         ;#10F6: 0A 0E
        EDGE    10, 12                                         ;#10F8: 0A 0C
        EDGE    11, 12                                         ;#10FA: 0B 0C
        EDGE    12, 13                                         ;#10FC: 0C 0D
        EDGE    12, 14                                         ;#10FE: 0C 0E

SHIP_ANACONDA_FACES:
        ; 12 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=-183.98, z=-176.54
        FACE_NORM magnitude=23h, x=0FFFFh, y=5E18h, z=5DDBh    ;#1100: 23 FF FF 18 5E DB 5D
        FACE_EDGES <0,1,2,3,4>                                 ;#1107: 05 00 01 02 03 04

        ; face normal x=-126.11, y=45.41, z=-216.88
        FACE_NORM magnitude=33h, x=5BEAh, y=1605h, z=5F0Bh     ;#110D: 33 EA 5B 05 16 0B 5F
        FACE_EDGES <0,5,6,10,11>                               ;#1114: 05 00 05 06 0A 0B

        ; face normal x=-198.47, y=-151.40, z=-52.20
        FACE_NORM magnitude=31h, x=5E88h, y=5CF8h, z=56D3h     ;#111A: 31 88 5E F8 5C D3 56
        FACE_EDGES <1,6,7,12,13>                               ;#1121: 05 01 06 07 0C 0D

        ; face normal x=0, y=-251.02, z=44.65
        FACE_NORM magnitude=2Eh, x=0FFFFh, y=5FE3h, z=15ECh    ;#1127: 2E FF FF E3 5F EC 15
        FACE_EDGES <2,7,8,14,15>                               ;#112E: 05 02 07 08 0E 0F

        ; face normal x=198.47, y=-151.40, z=-52.20
        FACE_NORM magnitude=31h, x=1E88h, y=5CF8h, z=56D3h     ;#1134: 31 88 1E F8 5C D3 56
        FACE_EDGES <3,8,9,16,17>                               ;#113B: 05 03 08 09 10 11

        ; face normal x=126.11, y=45.41, z=-216.88
        FACE_NORM magnitude=33h, x=SHIP_TRANSPORTER_NAME, y=1605h, z=5F0Bh ;#1141: 33 EA 1B 05 16 0B 5F
        FACE_EDGES <4,5,9,18,19>                               ;#1148: 05 04 05 09 12 13

        ; face normal x=0, y=250.01, z=-50.02
        FACE_NORM magnitude=38h, x=0FFFFh, y=1FDDh, z=5694h    ;#114E: 38 FF FF DD 1F 94 56
        FACE_EDGES <10,19,20>                                  ;#1155: 03 0A 13 14

        ; face normal x=-193.43, y=154.82, z=60.22
        FACE_NORM magnitude=3Bh, x=5E62h, y=1D19h, z=17A6h     ;#1159: 3B 62 5E 19 1D A6 17
        FACE_EDGES <11,12,21,22>                               ;#1160: 04 0B 0C 15 16

        ; face normal x=-210.09, y=-128.43, z=66.16
        FACE_NORM magnitude=42h, x=5EDCh, y=5C05h, z=1831h     ;#1165: 42 DC 5E 05 5C 31 18
        FACE_EDGES <13,14,22>                                  ;#116C: 03 0D 0E 16

        ; face normal x=210.09, y=-128.43, z=66.16
        FACE_NORM magnitude=42h, x=1EDCh, y=5C05h, z=1831h     ;#1170: 42 DC 1E 05 5C 31 18
        FACE_EDGES <15,16,23>                                  ;#1177: 03 0F 10 17

        ; face normal x=193.43, y=154.82, z=60.22
        FACE_NORM magnitude=3Bh, x=1E62h, y=1D19h, z=17A6h     ;#117B: 3B 62 1E 19 1D A6 17
        FACE_EDGES <17,18,23,24>                               ;#1182: 04 11 12 17 18

        ; face normal x=0, y=250.51, z=47.97
        FACE_NORM magnitude=30h, x=0FFFFh, y=1FE0h, z=SHIP_MAMBA_VERTICES ;#1187: 30 FF FF E0 1F 56 16
        FACE_EDGES <20,21,24>                                  ;#118E: 03 14 15 18

SHIP_ASTEROID:
        ; Blueprint t4: ptrs, info, name, verts, edges, faces
        dw      SHIP_ASTEROID_VERTICES                         ;#1192 B4 11
        dw      SHIP_ASTEROID_EDGES                            ;#1194 EA 11
        dw      SHIP_ASTEROID_FACES                            ;#1196 14 12
        dw      SHIP_ASTEROID_NAME                             ;#1198 AC 11
        GEOMETRY vertices=9, edges=21, faces=14                ;#119A: 0E 15 09
        SHIP_HULL pad=4Fh, energy=3Ch                          ;#119D: 4F 3C
        SHIP_DRAW scale=1Eh, vdist=00h, norm=01h               ;#119F: 1E 00 01
        SHIP_COMBAT radius=51h, hit=00h, behav=0Ch             ;#11A2: 51 00 0C
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#11A5: 00 00 00
        SHIP_REWARD bounty=0005h, score=0000h                  ;#11A8: 05 00 00 00

SHIP_ASTEROID_NAME:
        ; Ship name (bit7-terminated)
        db      "Asteroid"C                                    ;#11AC: 41 73 74 65 72 6F 69 ...

SHIP_ASTEROID_VERTICES:
        ; 9 vertices (6B: 3 antilog words)
        VERTEX x=0, y=80, z=0                                  ;#11B4: FF FF 4A 19 FF FF
        VERTEX x=-80, y=-10, z=0                               ;#11BA: 4A 59 4A 4D FF FF
        VERTEX x=0, y=-80, z=0                                 ;#11C0: FF FF 4A 59 FF FF
        VERTEX x=70, y=-40, z=0                                ;#11C6: 84 18 4A 55 FF FF
        VERTEX x=60, y=50, z=0                                 ;#11CC: A1 17 93 16 FF FF
        VERTEX x=50, y=0, z=60                                 ;#11D2: 93 16 FF FF A1 17
        VERTEX x=-40, y=0, z=70                                ;#11D8: 4A 55 FF FF 84 18
        VERTEX x=0, y=30, z=-75                                ;#11DE: FF FF A1 13 EA 58
        VERTEX x=0, y=-50, z=-60                               ;#11E4: FF FF 93 56 A1 57
SHIP_ASTEROID_EDGES:
        ; 21 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#11EA: 00 01
        EDGE    0, 4                                           ;#11EC: 00 04
        EDGE    3, 4                                           ;#11EE: 03 04
        EDGE    2, 3                                           ;#11F0: 02 03
        EDGE    1, 2                                           ;#11F2: 01 02
        EDGE    1, 6                                           ;#11F4: 01 06
        EDGE    2, 6                                           ;#11F6: 02 06
        EDGE    2, 5                                           ;#11F8: 02 05
        EDGE    5, 6                                           ;#11FA: 05 06
        EDGE    0, 5                                           ;#11FC: 00 05
        EDGE    3, 5                                           ;#11FE: 03 05
        EDGE    0, 6                                           ;#1200: 00 06
        EDGE    4, 5                                           ;#1202: 04 05
        EDGE    1, 8                                           ;#1204: 01 08
        EDGE    1, 7                                           ;#1206: 01 07
        EDGE    0, 7                                           ;#1208: 00 07
        EDGE    4, 7                                           ;#120A: 04 07
        EDGE    3, 7                                           ;#120C: 03 07
        EDGE    3, 8                                           ;#120E: 03 08
        EDGE    2, 8                                           ;#1210: 02 08
        EDGE    7, 8                                           ;#1212: 07 08

SHIP_ASTEROID_FACES:
        ; 14 faces (FACE_NORM + edge-index list)
        ; face normal x=20.15, y=161.23, z=196.47
        FACE_NORM magnitude=33h, x=1155h, y=1D55h, z=1E79h     ;#1214: 33 55 11 55 1D 79 1E
        FACE_EDGES <8,9,11>                                    ;#121B: 03 08 09 0B

        ; face normal x=20.15, y=-161.23, z=196.47
        FACE_NORM magnitude=33h, x=1155h, y=5D55h, z=1E79h     ;#121F: 33 55 11 55 5D 79 1E
        FACE_EDGES <6,7,8>                                     ;#1226: 03 06 07 08

        ; face normal x=-180.90, y=160.80, z=80.40
        FACE_NORM magnitude=33h, x=5DFFh, y=1D51h, z=1951h     ;#122A: 33 FF 5D 51 1D 51 19
        FACE_EDGES <0,5,11>                                    ;#1231: 03 00 05 0B

        ; face normal x=-149.77, y=-173.11, z=112.32
        FACE_NORM magnitude=36h, x=5CE8h, y=5DBEh, z=1B3Fh     ;#1235: 36 E8 5C BE 5D 3F 1B
        FACE_EDGES <4,5,6>                                     ;#123C: 03 04 05 06

        ; face normal x=100.86, y=-178.83, z=151.29
        FACE_NORM magnitude=38h, x=1AA0h, y=5DEEh, z=1CF7h     ;#1240: 38 A0 1A EE 5D F7 1C
        FACE_EDGES <3,7,10>                                    ;#1247: 03 03 07 0A

        ; face normal x=245.15, y=28.14, z=64.30
        FACE_NORM magnitude=3Fh, x=1FC0h, y=1342h, z=1807h     ;#124B: 3F C0 1F 42 13 07 18
        FACE_EDGES <2,10,12>                                   ;#1252: 03 02 0A 0C

        ; face normal x=88.03, y=176.06, z=162.11
        FACE_NORM magnitude=37h, x=19D7h, y=1DD7h, z=1D5Dh     ;#1256: 37 D7 19 D7 1D 5D 1D
        FACE_EDGES <1,9,12>                                    ;#125D: 03 01 09 0C

        ; face normal x=-172.18, y=156.50, z=-104.33
        FACE_NORM magnitude=31h, x=5DB6h, y=1D29h, z=5AD2h     ;#1261: 31 B6 5D 29 1D D2 5A
        FACE_EDGES <0,14,15>                                   ;#1268: 03 00 0E 0F

        ; face normal x=-163.65, y=-33.71, z=-192.65
        FACE_NORM magnitude=35h, x=5D6Bh, y=544Dh, z=5E5Ch     ;#126C: 35 6B 5D 4D 54 5C 5E
        FACE_EDGES <13,14,20>                                  ;#1273: 03 0D 0E 14

        ; face normal x=168.49, y=-34.68, z=-188.27
        FACE_NORM magnitude=33h, x=1D96h, y=5477h, z=5E3Ah     ;#1277: 33 96 1D 77 54 3A 5E
        FACE_EDGES <17,18,20>                                  ;#127E: 03 11 12 14

        ; face normal x=-157.14, y=-179.55, z=-89.78
        FACE_NORM magnitude=39h, x=5D2Fh, y=5DF4h, z=59F4h     ;#1282: 39 2F 5D F4 5D F4 59
        FACE_EDGES <4,13,19>                                   ;#1289: 03 04 0D 13

        ; face normal x=115.96, y=-203.92, z=-99.98
        FACE_NORM magnitude=40h, x=1B6Eh, y=5EB0h, z=5A93h     ;#128D: 40 6E 1B B0 5E 93 5A
        FACE_EDGES <3,18,19>                                   ;#1294: 03 03 12 13

        ; face normal x=196.47, y=20.15, z=-161.23
        FACE_NORM magnitude=33h, x=1E79h, y=1155h, z=5D55h     ;#1298: 33 79 1E 55 11 55 5D
        FACE_EDGES <2,16,17>                                   ;#129F: 03 02 10 11

        ; face normal x=99.98, y=195.81, z=-129.13
        FACE_NORM magnitude=3Dh, x=1A93h, y=1E74h, z=5C0Dh     ;#12A3: 3D 93 1A 74 1E 0D 5C
        FACE_EDGES <1,15,16>                                   ;#12AA: 03 01 0F 10

SHIP_BOA:
        ; Blueprint t20: ptrs, info, name, verts, edges, faces
        dw      SHIP_BOA_VERTICES                              ;#12AE D9 12
        dw      SHIP_BOA_EDGES                                 ;#12B0 27 13
        dw      SHIP_BOA_FACES                                 ;#12B2 57 13
        dw      SHIP_BOA_NAME                                  ;#12B4 C8 12
        GEOMETRY vertices=13, edges=24, faces=13               ;#12B6: 0D 18 0D
        SHIP_HULL pad=50h, energy=7Ch                          ;#12B9: 50 7C
        SHIP_DRAW scale=18h, vdist=00h, norm=01h               ;#12BB: 18 00 01
        SHIP_COMBAT radius=5Fh, hit=10h, behav=26h             ;#12BE: 5F 10 26
        SHIP_AI missile=01h, loot=93h, aggro=32h               ;#12C1: 01 93 32
        SHIP_REWARD bounty=0096h, score=003Ch                  ;#12C4: 96 00 3C 00

SHIP_BOA_NAME:
        ; Ship name (bit7-terminated)
        db      "Boa Class Cruiser"C                           ;#12C8: 42 6F 61 20 43 6C 61 ...

SHIP_BOA_VERTICES:
        ; 13 vertices (6B: 3 antilog words)
        VERTEX x=0, y=0, z=93                                  ;#12D9: FF FF FF FF 28 1A
        VERTEX x=0, y=40, z=-87                                ;#12DF: FF FF 4A 15 C6 59
        VERTEX x=38, y=-25, z=-99                              ;#12E5: FE 14 93 52 84 5A
        VERTEX x=-38, y=-25, z=-99                             ;#12EB: FE 54 93 52 84 5A
        VERTEX x=-38, y=40, z=-59                              ;#12F1: FE 54 4A 15 88 57
        VERTEX x=38, y=40, z=-59                               ;#12F7: FE 14 4A 15 88 57
        VERTEX x=62, y=0, z=-67                                ;#12FD: D1 17 FF FF 44 58
        VERTEX x=24, y=-65, z=-79                              ;#1303: 57 12 17 58 37 59
        VERTEX x=-24, y=-65, z=-79                             ;#1309: 57 52 17 58 37 59
        VERTEX x=-62, y=0, z=-67                               ;#130F: D1 57 FF FF 44 58
        VERTEX x=0, y=7, z=-107                                ;#1315: FF FF 3B 0B F7 5A
        VERTEX x=13, y=-9, z=-107                              ;#131B: CD 0E AE 4C F7 5A
        VERTEX x=-13, y=-9, z=-107                             ;#1321: CD 4E AE 4C F7 5A
SHIP_BOA_EDGES:
        ; 24 edges (2B: v1,v2 indices)
        EDGE    0, 5                                           ;#1327: 00 05
        EDGE    0, 7                                           ;#1329: 00 07
        EDGE    0, 9                                           ;#132B: 00 09
        EDGE    0, 4                                           ;#132D: 00 04
        EDGE    0, 6                                           ;#132F: 00 06
        EDGE    0, 8                                           ;#1331: 00 08
        EDGE    4, 5                                           ;#1333: 04 05
        EDGE    5, 6                                           ;#1335: 05 06
        EDGE    6, 7                                           ;#1337: 06 07
        EDGE    7, 8                                           ;#1339: 07 08
        EDGE    8, 9                                           ;#133B: 08 09
        EDGE    4, 9                                           ;#133D: 04 09
        EDGE    1, 4                                           ;#133F: 01 04
        EDGE    1, 5                                           ;#1341: 01 05
        EDGE    3, 9                                           ;#1343: 03 09
        EDGE    3, 8                                           ;#1345: 03 08
        EDGE    2, 6                                           ;#1347: 02 06
        EDGE    2, 7                                           ;#1349: 02 07
        EDGE    1, 10                                          ;#134B: 01 0A
        EDGE    2, 11                                          ;#134D: 02 0B
        EDGE    3, 12                                          ;#134F: 03 0C
        EDGE    10, 11                                         ;#1351: 0A 0B
        EDGE    11, 12                                         ;#1353: 0B 0C
        EDGE    12, 10                                         ;#1355: 0C 0A

SHIP_BOA_FACES:
        ; 13 faces (FACE_NORM + edge-index list)
        ; face normal x=136.69, y=111.26, z=-184.36
        FACE_NORM magnitude=50h, x=1C61h, y=1B31h, z=5E1Bh     ;#1357: 50 61 1C 31 1B 1B 5E
        FACE_EDGES <7,13,16,18,19,21>                          ;#135E: 06 07 0D 10 12 13 15

        ; face normal x=0, y=-115.09, z=-227.56
        FACE_NORM magnitude=64h, x=0FFFFh, y=5B63h, z=5F52h    ;#1365: 64 FF FF 63 5B 52 5F
        FACE_EDGES <9,15,17,19,20,22>                          ;#136C: 06 09 0F 11 13 14 16

        ; face normal x=-136.69, y=111.26, z=-184.36
        FACE_NORM magnitude=50h, x=5C61h, y=1B31h, z=5E1Bh     ;#1373: 50 61 5C 31 1B 1B 5E
        FACE_EDGES <11,12,14,18,20,23>                         ;#137A: 06 0B 0C 0E 12 14 17

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=28h, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#1381: 28 FF FF FA 1F FF FF
        FACE_EDGES <6,12,13>                                   ;#1388: 03 06 0C 0D

        ; face normal x=216.00, y=-113.32, z=-74.38
        FACE_NORM magnitude=48h, x=1F05h, y=5B4Ch, z=58DEh     ;#138C: 48 05 1F 4C 5B DE 58
        FACE_EDGES <8,16,17>                                   ;#1393: 03 08 10 11

        ; face normal x=-216.00, y=-113.32, z=-74.38
        FACE_NORM magnitude=48h, x=5F05h, y=5B4Ch, z=58DEh     ;#1397: 48 05 5F 4C 5B DE 58
        FACE_EDGES <10,14,15>                                  ;#139E: 03 0A 0E 0F

        ; face normal x=0, y=246.81, z=64.35
        FACE_NORM magnitude=18h, x=0FFFFh, y=1FCAh, z=1808h    ;#13A2: 18 FF FF CA 1F 08 18
        FACE_EDGES <0,3,6>                                     ;#13A9: 03 00 03 06

        ; face normal x=-202.96, y=-132.41, z=79.43
        FACE_NORM magnitude=1Dh, x=5EA9h, y=5C32h, z=193Fh     ;#13AD: 1D A9 5E 32 5C 3F 19
        FACE_EDGES <2,5,10>                                    ;#13B4: 03 02 05 0A

        ; face normal x=202.96, y=-132.41, z=79.43
        FACE_NORM magnitude=1Dh, x=1EA9h, y=5C32h, z=193Fh     ;#13B8: 1D A9 1E 32 5C 3F 19
        FACE_EDGES <1,4,8>                                     ;#13BF: 03 01 04 08

        ; face normal x=-213.24, y=110.89, z=85.28
        FACE_NORM magnitude=1Eh, x=5EF2h, y=1B2Ch, z=19A8h     ;#13C3: 1E F2 5E 2C 1B A8 19
        FACE_EDGES <2,3,11>                                    ;#13CA: 03 02 03 0B

        ; face normal x=0, y=-237.79, z=92.05
        FACE_NORM magnitude=21h, x=0FFFFh, y=5F93h, z=1A19h    ;#13CE: 21 FF FF 93 5F 19 1A
        FACE_EDGES <1,5,9>                                     ;#13D5: 03 01 05 09

        ; face normal x=213.24, y=110.89, z=85.28
        FACE_NORM magnitude=1Eh, x=1EF2h, y=1B2Ch, z=19A8h     ;#13D9: 1E F2 1E 2C 1B A8 19
        FACE_EDGES <0,4,7>                                     ;#13E0: 03 00 04 07

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=6Bh, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#13E4: 6B FF FF FF FF FA 5F
        FACE_EDGES <21,22,23>                                  ;#13EB: 03 15 16 17

SHIP_COBRA_MK1:
        ; Blueprint t17: ptrs, info, name, verts, edges, faces
        dw      SHIP_COBRA_MK1_VERTICES                        ;#13EF 12 14
        dw      SHIP_COBRA_MK1_EDGES                           ;#13F1 54 14
        dw      SHIP_COBRA_MK1_FACES                           ;#13F3 78 14
        dw      SHIP_COBRA_MK1_NAME                            ;#13F5 09 14
        GEOMETRY vertices=11, edges=18, faces=10               ;#13F7: 0A 12 0B
        SHIP_HULL pad=36h, energy=48h                          ;#13FA: 36 48
        SHIP_DRAW scale=1Ah, vdist=0Ah, norm=01h               ;#13FC: 1A 0A 01
        SHIP_COMBAT radius=43h, hit=20h, behav=02h             ;#13FF: 43 20 02
        SHIP_AI missile=83h, loot=00h, aggro=32h               ;#1402: 83 00 32
        SHIP_REWARD bounty=0000h, score=003Ch                  ;#1405: 00 00 3C 00

SHIP_COBRA_MK1_NAME:
        ; Ship name (bit7-terminated)
        db      "Cobra MK1"C                                   ;#1409: 43 6F 62 72 61 20 4D ...

SHIP_COBRA_MK1_VERTICES:
        ; 11 vertices (6B: 3 antilog words)
        VERTEX x=-18, y=-1, z=50                               ;#1412: AE 50 00 40 93 16
        VERTEX x=18, y=-1, z=50                                ;#1418: AE 10 00 40 93 16
        VERTEX x=-66, y=0, z=7                                 ;#141E: 2D 58 FF FF 3B 0B
        VERTEX x=66, y=0, z=7                                  ;#1424: 2D 18 FF FF 3B 0B
        VERTEX x=-32, y=12, z=-38                              ;#142A: 00 54 57 0E FE 54
        VERTEX x=32, y=12, z=-38                               ;#1430: 00 14 57 0E FE 54
        VERTEX x=-54, y=-12, z=-38                             ;#1436: 05 57 57 4E FE 54
        VERTEX x=54, y=-12, z=-38                              ;#143C: 05 17 57 4E FE 54
        VERTEX x=0, y=12, z=-6                                 ;#1442: FF FF 57 0E 57 4A
        VERTEX x=0, y=-1, z=50                                 ;#1448: FF FF 00 40 93 16
        VERTEX x=0, y=-1, z=60                                 ;#144E: FF FF 00 40 A1 17
SHIP_COBRA_MK1_EDGES:
        ; 18 edges (2B: v1,v2 indices)
        EDGE    1, 0                                           ;#1454: 01 00
        EDGE    0, 2                                           ;#1456: 00 02
        EDGE    2, 6                                           ;#1458: 02 06
        EDGE    6, 7                                           ;#145A: 06 07
        EDGE    7, 3                                           ;#145C: 07 03
        EDGE    3, 1                                           ;#145E: 03 01
        EDGE    2, 4                                           ;#1460: 02 04
        EDGE    4, 5                                           ;#1462: 04 05
        EDGE    5, 3                                           ;#1464: 05 03
        EDGE    0, 8                                           ;#1466: 00 08
        EDGE    8, 1                                           ;#1468: 08 01
        EDGE    4, 8                                           ;#146A: 04 08
        EDGE    8, 5                                           ;#146C: 08 05
        EDGE    4, 6                                           ;#146E: 04 06
        EDGE    5, 7                                           ;#1470: 05 07
        EDGE    0, 6                                           ;#1472: 00 06
        EDGE    1, 7                                           ;#1474: 01 07
        EDGE    10, 9                                          ;#1476: 0A 09

SHIP_COBRA_MK1_FACES:
        ; 10 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=250.01, z=50.02
        FACE_NORM magnitude=0Ah, x=0FFFFh, y=1FDDh, z=1694h    ;#1478: 0A FF FF DD 1F 94 16
        FACE_EDGES <0,9,10,17>                                 ;#147F: 04 00 09 0A 11

        ; face normal x=0, y=-252.39, z=36.07
        FACE_NORM magnitude=07h, x=0FFFFh, y=5FEBh, z=14B1h    ;#1484: 07 FF FF EB 5F B1 14
        FACE_EDGES <0,3,15,16,17>                              ;#148B: 05 00 03 0F 10 11

        ; face normal x=-24.89, y=248.82, z=49.79
        FACE_NORM magnitude=0Ah, x=528Dh, y=1FD6h, z=168Dh     ;#1491: 0A 8D 52 D6 1F 8D 16
        FACE_EDGES <1,6,9,11>                                  ;#1498: 04 01 06 09 0B

        ; face normal x=-52.31, y=-243.99, z=52.31
        FACE_NORM magnitude=0Fh, x=56D6h, y=5FB9h, z=16D6h     ;#149D: 0F D6 56 B9 5F D6 16
        FACE_EDGES <1,2,15>                                    ;#14A4: 03 01 02 0F

        ; face normal x=24.89, y=248.82, z=49.79
        FACE_NORM magnitude=0Ah, x=128Dh, y=1FD6h, z=168Dh     ;#14A8: 0A 8D 12 D6 1F 8D 16
        FACE_EDGES <5,8,10,12>                                 ;#14AF: 04 05 08 0A 0C

        ; face normal x=52.31, y=-243.99, z=52.31
        FACE_NORM magnitude=0Fh, x=16D6h, y=5FB9h, z=16D6h     ;#14B4: 0F D6 16 B9 5F D6 16
        FACE_EDGES <4,5,16>                                    ;#14BB: 03 04 05 10

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=0Ch, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#14BF: 0C FF FF FA 1F FF FF
        FACE_EDGES <7,11,12>                                   ;#14C6: 03 07 0B 0C

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=26h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#14CA: 26 FF FF FF FF FA 5F
        FACE_EDGES <3,7,13,14>                                 ;#14D1: 04 03 07 0D 0E

        ; face normal x=-177.62, y=159.93, z=-88.81
        FACE_NORM magnitude=2Bh, x=5DE4h, y=1D49h, z=59E4h     ;#14D6: 2B E4 5D 49 1D E4 59
        FACE_EDGES <2,6,13>                                    ;#14DD: 03 02 06 0D

        ; face normal x=177.62, y=159.93, z=-88.81
        FACE_NORM magnitude=2Bh, x=1DE4h, y=1D49h, z=59E4h     ;#14E1: 2B E4 1D 49 1D E4 59
        FACE_EDGES <4,8,14>                                    ;#14E8: 03 04 08 0E

SHIP_FER_DE_LANCE:
        ; Blueprint t13: ptrs, info, name, verts, edges, faces
        dw      SHIP_FER_DE_LANCE_VERTICES                     ;#14EC 12 15
        dw      SHIP_FER_DE_LANCE_EDGES                        ;#14EE 84 15
        dw      SHIP_FER_DE_LANCE_FACES                        ;#14F0 BA 15
        dw      SHIP_FER_DE_LANCE_NAME                         ;#14F2 06 15
        GEOMETRY vertices=19, edges=27, faces=10               ;#14F4: 0A 1B 13
        SHIP_HULL pad=31h, energy=28h                          ;#14F7: 31 28
        SHIP_DRAW scale=1Eh, vdist=00h, norm=01h               ;#14F9: 1E 00 01
        SHIP_COMBAT radius=37h, hit=14h, behav=56h             ;#14FC: 37 14 56
        SHIP_AI missile=01h, loot=00h, aggro=32h               ;#14FF: 01 00 32
        SHIP_REWARD bounty=0046h, score=0064h                  ;#1502: 46 00 64 00

SHIP_FER_DE_LANCE_NAME:
        ; Ship name (bit7-terminated)
        db      "Fer-De-Lance"C                                ;#1506: 46 65 72 2D 44 65 2D ...

SHIP_FER_DE_LANCE_VERTICES:
        ; 19 vertices (6B: 3 antilog words)
        VERTEX x=0, y=-14, z=108                               ;#1512: FF FF 3B 4F 05 1B
        VERTEX x=-40, y=-14, z=-4                              ;#1518: 4A 55 3B 4F 00 48
        VERTEX x=-12, y=-14, z=-52                             ;#151E: 57 4E 3B 4F CD 56
        VERTEX x=12, y=-14, z=-52                              ;#1524: 57 0E 3B 4F CD 56
        VERTEX x=40, y=-14, z=-4                               ;#152A: 4A 15 3B 4F 00 48
        VERTEX x=-40, y=14, z=-4                               ;#1530: 4A 55 3B 0F 00 48
        VERTEX x=-12, y=2, z=-52                               ;#1536: 57 4E 00 04 CD 56
        VERTEX x=12, y=2, z=-52                                ;#153C: 57 0E 00 04 CD 56
        VERTEX x=40, y=14, z=-4                                ;#1542: 4A 15 3B 0F 00 48
        VERTEX x=0, y=18, z=-20                                ;#1548: FF FF AE 10 4A 51
        VERTEX x=-3, y=-11, z=97                               ;#154E: 57 46 D6 4D 66 1A
        VERTEX x=-26, y=8, z=18                                ;#1554: CD 52 00 0C AE 10
        VERTEX x=-16, y=14, z=-4                               ;#155A: 00 50 3B 0F 00 48
        VERTEX x=3, y=-11, z=97                                ;#1560: 57 06 D6 4D 66 1A
        VERTEX x=26, y=8, z=18                                 ;#1566: CD 12 00 0C AE 10
        VERTEX x=16, y=14, z=-4                                ;#156C: 00 10 3B 0F 00 48
        VERTEX x=0, y=-14, z=-20                               ;#1572: FF FF 3B 4F 4A 51
        VERTEX x=-14, y=-14, z=44                              ;#1578: 3B 4F 3B 4F D6 15
        VERTEX x=14, y=-14, z=44                               ;#157E: 3B 0F 3B 4F D6 15
SHIP_FER_DE_LANCE_EDGES:
        ; 27 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#1584: 00 01
        EDGE    1, 2                                           ;#1586: 01 02
        EDGE    2, 3                                           ;#1588: 02 03
        EDGE    3, 4                                           ;#158A: 03 04
        EDGE    0, 4                                           ;#158C: 00 04
        EDGE    0, 5                                           ;#158E: 00 05
        EDGE    5, 6                                           ;#1590: 05 06
        EDGE    6, 7                                           ;#1592: 06 07
        EDGE    7, 8                                           ;#1594: 07 08
        EDGE    0, 8                                           ;#1596: 00 08
        EDGE    5, 9                                           ;#1598: 05 09
        EDGE    6, 9                                           ;#159A: 06 09
        EDGE    7, 9                                           ;#159C: 07 09
        EDGE    8, 9                                           ;#159E: 08 09
        EDGE    1, 5                                           ;#15A0: 01 05
        EDGE    2, 6                                           ;#15A2: 02 06
        EDGE    3, 7                                           ;#15A4: 03 07
        EDGE    4, 8                                           ;#15A6: 04 08
        EDGE    10, 11                                         ;#15A8: 0A 0B
        EDGE    11, 12                                         ;#15AA: 0B 0C
        EDGE    10, 12                                         ;#15AC: 0A 0C
        EDGE    13, 14                                         ;#15AE: 0D 0E
        EDGE    14, 15                                         ;#15B0: 0E 0F
        EDGE    13, 15                                         ;#15B2: 0D 0F
        EDGE    16, 17                                         ;#15B4: 10 11
        EDGE    16, 18                                         ;#15B6: 10 12
        EDGE    17, 18                                         ;#15B8: 11 12

SHIP_FER_DE_LANCE_FACES:
        ; 10 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=247.31, z=61.83
        FACE_NORM magnitude=0Ch, x=0FFFFh, y=1FCDh, z=17CDh    ;#15BA: 0C FF FF CD 1F CD 17
        FACE_EDGES <5,9,10,13,18,19,20,21,22,23>               ;#15C1: 0A 05 09 0A 0D 12 13 ...

        ; face normal x=-240.54, y=0, z=84.87
        FACE_NORM magnitude=24h, x=5FA4h, y=0FFFFh, z=19A1h    ;#15CC: 24 A4 5F FF FF A1 19
        FACE_EDGES <0,5,14>                                    ;#15D3: 03 00 05 0E

        ; face normal x=-222.23, y=0, z=-125.00
        FACE_NORM magnitude=25h, x=5F2Fh, y=0FFFFh, z=5BDDh    ;#15D7: 25 2F 5F FF FF DD 5B
        FACE_EDGES <1,6,14,15>                                 ;#15DE: 04 01 06 0E 0F

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=34h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#15E3: 34 FF FF FF FF FA 5F
        FACE_EDGES <2,7,15,16>                                 ;#15EA: 04 02 07 0F 10

        ; face normal x=222.23, y=0, z=-125.00
        FACE_NORM magnitude=25h, x=1F2Fh, y=0FFFFh, z=5BDDh    ;#15EF: 25 2F 1F FF FF DD 5B
        FACE_EDGES <3,8,16,17>                                 ;#15F6: 04 03 08 10 11

        ; face normal x=240.54, y=0, z=84.87
        FACE_NORM magnitude=24h, x=1FA4h, y=0FFFFh, z=19A1h    ;#15FB: 24 A4 1F FF FF A1 19
        FACE_EDGES <4,9,17>                                    ;#1602: 03 04 09 11

        ; face normal x=-64.78, y=226.63, z=-97.18
        FACE_NORM magnitude=18h, x=5812h, y=1F4Ch, z=5A69h     ;#1606: 18 12 58 4C 1F 69 5A
        FACE_EDGES <6,10,11>                                   ;#160D: 03 06 0A 0B

        ; face normal x=0, y=228.02, z=-114.01
        FACE_NORM magnitude=19h, x=0FFFFh, y=1F55h, z=5B55h    ;#1611: 19 FF FF 55 1F 55 5B
        FACE_EDGES <7,11,12>                                   ;#1618: 03 07 0B 0C

        ; face normal x=64.78, y=226.63, z=-97.18
        FACE_NORM magnitude=18h, x=1812h, y=1F4Ch, z=5A69h     ;#161C: 18 12 18 4C 1F 69 5A
        FACE_EDGES <8,12,13>                                   ;#1623: 03 08 0C 0D

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=0Eh, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#1627: 0E FF FF FA 5F FF FF
        FACE_EDGES <0,1,2,3,4,24,25,26>                        ;#162E: 08 00 01 02 03 04 18 ...

SHIP_MAMBA:
        ; Blueprint t24: ptrs, info, name, verts, edges, faces
        dw      SHIP_MAMBA_VERTICES                            ;#1637 56 16
        dw      SHIP_MAMBA_EDGES                               ;#1639 EC 16
        dw      SHIP_MAMBA_FACES                               ;#163B 24 17
        dw      SHIP_MAMBA_NAME                                ;#163D 51 16
        GEOMETRY vertices=25, edges=28, faces=5                ;#163F: 05 1C 19
        SHIP_HULL pad=27h, energy=28h                          ;#1642: 27 28
        SHIP_DRAW scale=20h, vdist=00h, norm=01h               ;#1644: 20 00 01
        SHIP_COMBAT radius=48h, hit=24h, behav=26h             ;#1647: 48 24 26
        SHIP_AI missile=01h, loot=0A1h, aggro=64h              ;#164A: 01 A1 64
        SHIP_REWARD bounty=0096h, score=003Ch                  ;#164D: 96 00 3C 00

SHIP_MAMBA_NAME:
        ; Ship name (bit7-terminated)
        db      "Mamba"C                                       ;#1651: 4D 61 6D 62 E1

SHIP_MAMBA_VERTICES:
        ; 25 vertices (6B: 3 antilog words)
        VERTEX x=0, y=0, z=70                                  ;#1656: FF FF FF FF 84 18
        VERTEX x=-70, y=-9, z=-35                              ;#165C: 84 58 AE 4C 84 54
        VERTEX x=-35, y=9, z=-35                               ;#1662: 84 54 AE 0C 84 54
        VERTEX x=35, y=9, z=-35                                ;#1668: 84 14 AE 0C 84 54
        VERTEX x=70, y=-9, z=-35                               ;#166E: 84 18 AE 4C 84 54
        VERTEX x=-4, y=4, z=18                                 ;#1674: 00 48 00 08 AE 10
        VERTEX x=4, y=4, z=18                                  ;#167A: 00 08 00 08 AE 10
        VERTEX x=9, y=3, z=31                                  ;#1680: AE 0C 57 06 D1 13
        VERTEX x=-9, y=3, z=31                                 ;#1686: AE 4C 57 06 D1 13
        VERTEX x=-22, y=-4, z=18                               ;#168C: D6 51 00 48 AE 10
        VERTEX x=22, y=-4, z=18                                ;#1692: D6 11 00 48 AE 10
        VERTEX x=-26, y=-8, z=-22                              ;#1698: CD 52 00 4C D6 51
        VERTEX x=-18, y=-8, z=-22                              ;#169E: AE 50 00 4C D6 51
        VERTEX x=18, y=-8, z=-22                               ;#16A4: AE 10 00 4C D6 51
        VERTEX x=26, y=-8, z=-22                               ;#16AA: CD 12 00 4C D6 51
        VERTEX x=-9, y=4, z=-35                                ;#16B0: AE 4C 00 08 84 54
        VERTEX x=9, y=4, z=-35                                 ;#16B6: AE 0C 00 08 84 54
        VERTEX x=9, y=-4, z=-35                                ;#16BC: AE 0C 00 48 84 54
        VERTEX x=-9, y=-4, z=-35                               ;#16C2: AE 4C 00 48 84 54
        VERTEX x=-35, y=4, z=-35                               ;#16C8: 84 54 00 08 84 54
        VERTEX x=35, y=4, z=-35                                ;#16CE: 84 14 00 08 84 54
        VERTEX x=40, y=-4, z=-35                               ;#16D4: 4A 15 00 48 84 54
        VERTEX x=-40, y=-4, z=-35                              ;#16DA: 4A 55 00 48 84 54
        VERTEX x=-42, y=0, z=-35                               ;#16E0: 92 55 FF FF 84 54
        VERTEX x=42, y=0, z=-35                                ;#16E6: 92 15 FF FF 84 54
SHIP_MAMBA_EDGES:
        ; 28 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#16EC: 00 01
        EDGE    0, 4                                           ;#16EE: 00 04
        EDGE    1, 4                                           ;#16F0: 01 04
        EDGE    1, 2                                           ;#16F2: 01 02
        EDGE    2, 3                                           ;#16F4: 02 03
        EDGE    3, 4                                           ;#16F6: 03 04
        EDGE    5, 6                                           ;#16F8: 05 06
        EDGE    6, 7                                           ;#16FA: 06 07
        EDGE    7, 8                                           ;#16FC: 07 08
        EDGE    5, 8                                           ;#16FE: 05 08
        EDGE    9, 11                                          ;#1700: 09 0B
        EDGE    9, 12                                          ;#1702: 09 0C
        EDGE    10, 13                                         ;#1704: 0A 0D
        EDGE    10, 14                                         ;#1706: 0A 0E
        EDGE    13, 14                                         ;#1708: 0D 0E
        EDGE    11, 12                                         ;#170A: 0B 0C
        EDGE    15, 16                                         ;#170C: 0F 10
        EDGE    17, 18                                         ;#170E: 11 12
        EDGE    15, 18                                         ;#1710: 0F 12
        EDGE    16, 17                                         ;#1712: 10 11
        EDGE    20, 21                                         ;#1714: 14 15
        EDGE    20, 24                                         ;#1716: 14 18
        EDGE    21, 24                                         ;#1718: 15 18
        EDGE    19, 22                                         ;#171A: 13 16
        EDGE    19, 23                                         ;#171C: 13 17
        EDGE    22, 23                                         ;#171E: 16 17
        EDGE    0, 2                                           ;#1720: 00 02
        EDGE    0, 3                                           ;#1722: 00 03

SHIP_MAMBA_FACES:
        ; 5 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=-251.53, z=41.92
        FACE_NORM magnitude=06h, x=0FFFFh, y=5FE6h, z=158Fh    ;#1724: 06 FF FF E6 5F 8F 15
        FACE_EDGES <0,1,2,10,11,12,13,14,15>                   ;#172B: 09 00 01 02 0A 0B 0C ...

        ; face normal x=0, y=251.53, z=41.92
        FACE_NORM magnitude=06h, x=0FFFFh, y=1FE6h, z=158Fh    ;#1735: 06 FF FF E6 1F 8F 15
        FACE_EDGES <4,6,7,8,9,26,27>                           ;#173C: 07 04 06 07 08 09 1A ...

        ; face normal x=-112.02, y=224.04, z=48.00
        FACE_NORM magnitude=10h, x=5B3Bh, y=1F3Bh, z=1657h     ;#1744: 10 3B 5B 3B 1F 57 16
        FACE_EDGES <0,3,26>                                    ;#174B: 03 00 03 1A

        ; face normal x=112.02, y=224.04, z=48.00
        FACE_NORM magnitude=10h, x=1B3Bh, y=1F3Bh, z=1657h     ;#174F: 10 3B 1B 3B 1F 57 16
        FACE_EDGES <1,5,27>                                    ;#1756: 03 01 05 1B

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=23h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#175A: 23 FF FF FF FF FA 5F
        FACE_EDGES <2,3,4,5,16,17,18,19,20,21,22,23,24,25>     ;#1761: 0E 02 03 04 05 10 11 ...

SHIP_MORAY:
        ; Blueprint t22: ptrs, info, name, verts, edges, faces
        dw      SHIP_MORAY_VERTICES                            ;#1770 99 17
        dw      SHIP_MORAY_EDGES                               ;#1772 ED 17
        dw      SHIP_MORAY_FACES                               ;#1774 13 18
        dw      SHIP_MORAY_NAME                                ;#1776 8A 17
        GEOMETRY vertices=14, edges=19, faces=9                ;#1778: 09 13 0E
        SHIP_HULL pad=31h, energy=60h                          ;#177B: 31 60
        SHIP_DRAW scale=19h, vdist=0Bh, norm=01h               ;#177D: 19 0B 01
        SHIP_COMBAT radius=43h, hit=10h, behav=26h             ;#1780: 43 10 26
        SHIP_AI missile=02h, loot=81h, aggro=64h               ;#1783: 02 81 64
        SHIP_REWARD bounty=0046h, score=0032h                  ;#1786: 46 00 32 00

SHIP_MORAY_NAME:
        ; Ship name (bit7-terminated)
        db      "Moray Star Boat"C                             ;#178A: 4D 6F 72 61 79 20 53 ...

SHIP_MORAY_VERTICES:
        ; 14 vertices (6B: 3 antilog words)
        VERTEX x=15, y=0, z=65                                 ;#1799: A1 0F FF FF 17 18
        VERTEX x=-15, y=0, z=65                                ;#179F: A1 4F FF FF 17 18
        VERTEX x=0, y=18, z=-40                                ;#17A5: FF FF AE 10 4A 55
        VERTEX x=-60, y=0, z=0                                 ;#17AB: A1 57 FF FF FF FF
        VERTEX x=60, y=0, z=0                                  ;#17B1: A1 17 FF FF FF FF
        VERTEX x=30, y=-27, z=-10                              ;#17B7: A1 13 05 53 4A 4D
        VERTEX x=-30, y=-27, z=-10                             ;#17BD: A1 53 05 53 4A 4D
        VERTEX x=-9, y=-4, z=-25                               ;#17C3: AE 4C 00 48 93 52
        VERTEX x=9, y=-4, z=-25                                ;#17C9: AE 0C 00 48 93 52
        VERTEX x=0, y=-18, z=-16                               ;#17CF: FF FF AE 50 00 50
        VERTEX x=13, y=3, z=49                                 ;#17D5: CD 0E 57 06 75 16
        VERTEX x=6, y=0, z=65                                  ;#17DB: 57 0A FF FF 17 18
        VERTEX x=-13, y=3, z=49                                ;#17E1: CD 4E 57 06 75 16
        VERTEX x=-6, y=0, z=65                                 ;#17E7: 57 4A FF FF 17 18
SHIP_MORAY_EDGES:
        ; 19 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#17ED: 00 01
        EDGE    1, 3                                           ;#17EF: 01 03
        EDGE    3, 6                                           ;#17F1: 03 06
        EDGE    5, 6                                           ;#17F3: 05 06
        EDGE    4, 5                                           ;#17F5: 04 05
        EDGE    0, 4                                           ;#17F7: 00 04
        EDGE    1, 6                                           ;#17F9: 01 06
        EDGE    0, 5                                           ;#17FB: 00 05
        EDGE    0, 2                                           ;#17FD: 00 02
        EDGE    1, 2                                           ;#17FF: 01 02
        EDGE    2, 3                                           ;#1801: 02 03
        EDGE    2, 4                                           ;#1803: 02 04
        EDGE    2, 5                                           ;#1805: 02 05
        EDGE    2, 6                                           ;#1807: 02 06
        EDGE    7, 8                                           ;#1809: 07 08
        EDGE    7, 9                                           ;#180B: 07 09
        EDGE    8, 9                                           ;#180D: 08 09
        EDGE    10, 11                                         ;#180F: 0A 0B
        EDGE    12, 13                                         ;#1811: 0C 0D

SHIP_MORAY_FACES:
        ; 9 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=250.85, z=45.62
        FACE_NORM magnitude=0Bh, x=0FFFFh, y=1FE2h, z=160Ch    ;#1813: 0B FF FF E2 1F 0C 16
        FACE_EDGES <0,8,9,17,18>                               ;#181A: 05 00 08 09 11 12

        ; face normal x=-41.36, y=248.15, z=41.36
        FACE_NORM magnitude=0Ch, x=557Bh, y=1FD2h, z=157Bh     ;#1820: 0C 7B 55 D2 1F 7B 15
        FACE_EDGES <1,9,10>                                    ;#1827: 03 01 09 0A

        ; face normal x=41.36, y=248.15, z=41.36
        FACE_NORM magnitude=0Ch, x=157Bh, y=1FD2h, z=157Bh     ;#182B: 0C 7B 15 D2 1F 7B 15
        FACE_EDGES <5,8,11>                                    ;#1832: 03 05 08 0B

        ; face normal x=-121.01, y=-60.50, z=-216.15
        FACE_NORM magnitude=1Dh, x=5BADh, y=57ADh, z=5F06h     ;#1836: 1D AD 5B AD 57 06 5F
        FACE_EDGES <2,10,13>                                   ;#183D: 03 02 0A 0D

        ; face normal x=0, y=-144.00, z=-210.51
        FACE_NORM magnitude=17h, x=0FFFFh, y=5CAEh, z=5EDFh    ;#1841: 17 FF FF AE 5C DF 5E
        FACE_EDGES <3,12,13,14,15,16>                          ;#1848: 06 03 0C 0D 0E 0F 10

        ; face normal x=121.01, y=-60.50, z=-216.15
        FACE_NORM magnitude=1Dh, x=1BADh, y=57ADh, z=5F06h     ;#184F: 1D AD 1B AD 57 06 5F
        FACE_EDGES <4,11,12>                                   ;#1856: 03 04 0B 0C

        ; face normal x=-142.06, y=-189.42, z=94.71
        FACE_NORM magnitude=20h, x=5C9Ah, y=5E43h, z=1A43h     ;#185A: 20 9A 5C 43 5E 43 1A
        FACE_EDGES <1,2,6>                                     ;#1861: 03 01 02 06

        ; face normal x=0, y=-241.85, z=80.62
        FACE_NORM magnitude=16h, x=0FFFFh, y=5FACh, z=1955h    ;#1865: 16 FF FF AC 5F 55 19
        FACE_EDGES <0,3,6,7>                                   ;#186C: 04 00 03 06 07

        ; face normal x=142.06, y=-189.42, z=94.71
        FACE_NORM magnitude=20h, x=1C9Ah, y=5E43h, z=1A43h     ;#1871: 20 9A 1C 43 5E 43 1A
        FACE_EDGES <4,5,7>                                     ;#1878: 03 04 05 07

SHIP_PYTHON:
        ; Blueprint t15: ptrs, info, name, verts, edges, faces
        dw      SHIP_PYTHON_VERTICES                           ;#187C 9C 18
        dw      SHIP_PYTHON_EDGES                              ;#187E DE 18
        dw      SHIP_PYTHON_FACES                              ;#1880 12 19
        dw      SHIP_PYTHON_NAME                               ;#1882 96 18
        GEOMETRY vertices=11, edges=26, faces=13               ;#1884: 0D 1A 0B
        SHIP_HULL pad=50h, energy=50h                          ;#1887: 50 50
        SHIP_DRAW scale=14h, vdist=00h, norm=01h               ;#1889: 14 00 01
        SHIP_COMBAT radius=64h, hit=0Ch, behav=01h             ;#188C: 64 0C 01
        SHIP_AI missile=01h, loot=0B3h, aggro=32h              ;#188F: 01 B3 32
        SHIP_REWARD bounty=0000h, score=0028h                  ;#1892: 00 00 28 00

SHIP_PYTHON_NAME:
        ; Ship name (bit7-terminated)
        db      "Python"C                                      ;#1896: 50 79 74 68 6F EE

SHIP_PYTHON_VERTICES:
        ; 11 vertices (6B: 3 antilog words)
        VERTEX x=0, y=0, z=224                                 ;#189C: FF FF FF FF 3B 1F
        VERTEX x=0, y=48, z=48                                 ;#18A2: FF FF 57 16 57 16
        VERTEX x=96, y=0, z=-16                                ;#18A8: 57 1A FF FF 00 50
        VERTEX x=-96, y=0, z=-16                               ;#18AE: 57 5A FF FF 00 50
        VERTEX x=0, y=48, z=-32                                ;#18B4: FF FF 57 16 00 54
        VERTEX x=0, y=24, z=-112                               ;#18BA: FF FF 57 12 3B 5B
        VERTEX x=-48, y=0, z=-112                              ;#18C0: 57 56 FF FF 3B 5B
        VERTEX x=48, y=0, z=-112                               ;#18C6: 57 16 FF FF 3B 5B
        VERTEX x=0, y=-48, z=48                                ;#18CC: FF FF 57 56 57 16
        VERTEX x=0, y=-48, z=-32                               ;#18D2: FF FF 57 56 00 54
        VERTEX x=0, y=-24, z=-112                              ;#18D8: FF FF 57 52 3B 5B
SHIP_PYTHON_EDGES:
        ; 26 edges (2B: v1,v2 indices)
        EDGE    0, 8                                           ;#18DE: 00 08
        EDGE    0, 3                                           ;#18E0: 00 03
        EDGE    0, 2                                           ;#18E2: 00 02
        EDGE    0, 1                                           ;#18E4: 00 01
        EDGE    2, 4                                           ;#18E6: 02 04
        EDGE    1, 2                                           ;#18E8: 01 02
        EDGE    2, 8                                           ;#18EA: 02 08
        EDGE    1, 3                                           ;#18EC: 01 03
        EDGE    3, 8                                           ;#18EE: 03 08
        EDGE    2, 9                                           ;#18F0: 02 09
        EDGE    3, 4                                           ;#18F2: 03 04
        EDGE    3, 9                                           ;#18F4: 03 09
        EDGE    3, 5                                           ;#18F6: 03 05
        EDGE    3, 10                                          ;#18F8: 03 0A
        EDGE    2, 5                                           ;#18FA: 02 05
        EDGE    2, 10                                          ;#18FC: 02 0A
        EDGE    2, 7                                           ;#18FE: 02 07
        EDGE    3, 6                                           ;#1900: 03 06
        EDGE    5, 6                                           ;#1902: 05 06
        EDGE    5, 7                                           ;#1904: 05 07
        EDGE    7, 10                                          ;#1906: 07 0A
        EDGE    6, 10                                          ;#1908: 06 0A
        EDGE    4, 5                                           ;#190A: 04 05
        EDGE    9, 10                                          ;#190C: 09 0A
        EDGE    1, 4                                           ;#190E: 01 04
        EDGE    8, 9                                           ;#1910: 08 09

SHIP_PYTHON_FACES:
        ; 13 faces (FACE_NORM + edge-index list)
        ; face normal x=-139.11, y=206.00, z=56.66
        FACE_NORM magnitude=31h, x=5C7Bh, y=1EBFh, z=174Ch     ;#1912: 31 7B 5C BF 1E 4C 17
        FACE_EDGES <1,3,7>                                     ;#1919: 03 01 03 07

        ; face normal x=139.11, y=206.00, z=56.66
        FACE_NORM magnitude=31h, x=1C7Bh, y=1EBFh, z=174Ch     ;#191D: 31 7B 1C BF 1E 4C 17
        FACE_EDGES <2,3,5>                                     ;#1924: 03 02 03 05

        ; face normal x=-139.11, y=-206.00, z=56.66
        FACE_NORM magnitude=31h, x=5C7Bh, y=5EBFh, z=174Ch     ;#1928: 31 7B 5C BF 5E 4C 17
        FACE_EDGES <0,1,8>                                     ;#192F: 03 00 01 08

        ; face normal x=139.11, y=-206.00, z=56.66
        FACE_NORM magnitude=31h, x=1C7Bh, y=5EBFh, z=174Ch     ;#1933: 31 7B 1C BF 5E 4C 17
        FACE_EDGES <0,2,6>                                     ;#193A: 03 00 02 06

        ; face normal x=-114.01, y=228.02, z=0
        FACE_NORM magnitude=2Ah, x=5B55h, y=1F55h, z=0FFFFh    ;#193E: 2A 55 5B 55 1F FF FF
        FACE_EDGES <7,10,24>                                   ;#1945: 03 07 0A 18

        ; face normal x=114.01, y=228.02, z=0
        FACE_NORM magnitude=2Ah, x=1B55h, y=1F55h, z=0FFFFh    ;#1949: 2A 55 1B 55 1F FF FF
        FACE_EDGES <4,5,24>                                    ;#1950: 03 04 05 18

        ; face normal x=-114.01, y=-228.02, z=0
        FACE_NORM magnitude=2Ah, x=5B55h, y=5F55h, z=0FFFFh    ;#1954: 2A 55 5B 55 5F FF FF
        FACE_EDGES <8,11,25>                                   ;#195B: 03 08 0B 19

        ; face normal x=114.01, y=-228.02, z=0
        FACE_NORM magnitude=2Ah, x=1B55h, y=5F55h, z=0FFFFh    ;#195F: 2A 55 1B 55 5F FF FF
        FACE_EDGES <6,9,25>                                    ;#1966: 03 06 09 19

        ; face normal x=-121.50, y=216.58, z=-58.10
        FACE_NORM magnitude=30h, x=5BB3h, y=1F09h, z=5771h     ;#196A: 30 B3 5B 09 1F 71 57
        FACE_EDGES <10,12,17,18,22>                            ;#1971: 05 0A 0C 11 12 16

        ; face normal x=121.50, y=216.58, z=-58.10
        FACE_NORM magnitude=30h, x=1BB3h, y=1F09h, z=5771h     ;#1977: 30 B3 1B 09 1F 71 57
        FACE_EDGES <4,14,16,19,22>                             ;#197E: 05 04 0E 10 13 16

        ; face normal x=121.50, y=-216.58, z=-58.10
        FACE_NORM magnitude=30h, x=1BB3h, y=5F09h, z=5771h     ;#1984: 30 B3 1B 09 5F 71 57
        FACE_EDGES <9,15,16,20,23>                             ;#198B: 05 09 0F 10 14 17

        ; face normal x=-121.50, y=-216.58, z=-58.10
        FACE_NORM magnitude=30h, x=5BB3h, y=5F09h, z=5771h     ;#1991: 30 B3 5B 09 5F 71 57
        FACE_EDGES <11,13,17,21,23>                            ;#1998: 05 0B 0D 11 15 17

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=70h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#199E: 70 FF FF FF FF FA 5F
        FACE_EDGES <18,19,20,21>                               ;#19A5: 04 12 13 14 15

SHIP_SIDEWINDER:
        ; Blueprint t26: ptrs, info, name, verts, edges, faces
        dw      SHIP_SIDEWINDER_VERTICES                       ;#19AA CE 19
        dw      SHIP_SIDEWINDER_EDGES                          ;#19AC 10 1A
        dw      SHIP_SIDEWINDER_FACES                          ;#19AE 2E 1A
        dw      SHIP_SIDEWINDER_NAME                           ;#19B0 C4 19
        GEOMETRY vertices=11, edges=15, faces=7                ;#19B2: 07 0F 0B
        SHIP_HULL pad=2Ah, energy=28h                          ;#19B5: 2A 28
        SHIP_DRAW scale=1Bh, vdist=00h, norm=01h               ;#19B7: 1B 00 01
        SHIP_COMBAT radius=46h, hit=24h, behav=26h             ;#19BA: 46 24 26
        SHIP_AI missile=01h, loot=0B1h, aggro=64h              ;#19BD: 01 B1 64
        SHIP_REWARD bounty=0032h, score=0050h                  ;#19C0: 32 00 50 00

SHIP_SIDEWINDER_NAME:
        ; Ship name (bit7-terminated)
        db      "Sidewinder"C                                  ;#19C4: 53 69 64 65 77 69 6E ...

SHIP_SIDEWINDER_VERTICES:
        ; 11 vertices (6B: 3 antilog words)
        VERTEX x=-32, y=0, z=36                                ;#19CE: 00 54 FF FF AE 14
        VERTEX x=32, y=0, z=36                                 ;#19D4: 00 14 FF FF AE 14
        VERTEX x=64, y=0, z=-28                                ;#19DA: 00 18 FF FF 3B 53
        VERTEX x=-64, y=0, z=-28                               ;#19E0: 00 58 FF FF 3B 53
        VERTEX x=0, y=16, z=-28                                ;#19E6: FF FF 00 10 3B 53
        VERTEX x=0, y=-16, z=-28                               ;#19EC: FF FF 00 50 3B 53
        VERTEX x=-12, y=6, z=-28                               ;#19F2: 57 4E 57 0A 3B 53
        VERTEX x=12, y=6, z=-28                                ;#19F8: 57 0E 57 0A 3B 53
        VERTEX x=12, y=-6, z=-28                               ;#19FE: 57 0E 57 4A 3B 53
        VERTEX x=-12, y=-6, z=-28                              ;#1A04: 57 4E 57 4A 3B 53
        VERTEX x=0, y=0, z=36                                  ;#1A0A: FF FF FF FF AE 14
SHIP_SIDEWINDER_EDGES:
        ; 15 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#1A10: 00 01
        EDGE    1, 2                                           ;#1A12: 01 02
        EDGE    1, 4                                           ;#1A14: 01 04
        EDGE    0, 4                                           ;#1A16: 00 04
        EDGE    0, 3                                           ;#1A18: 00 03
        EDGE    3, 4                                           ;#1A1A: 03 04
        EDGE    2, 4                                           ;#1A1C: 02 04
        EDGE    3, 5                                           ;#1A1E: 03 05
        EDGE    2, 5                                           ;#1A20: 02 05
        EDGE    1, 5                                           ;#1A22: 01 05
        EDGE    0, 5                                           ;#1A24: 00 05
        EDGE    6, 7                                           ;#1A26: 06 07
        EDGE    7, 8                                           ;#1A28: 07 08
        EDGE    6, 9                                           ;#1A2A: 06 09
        EDGE    8, 9                                           ;#1A2C: 08 09

SHIP_SIDEWINDER_FACES:
        ; 7 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=247.31, z=61.83
        FACE_NORM magnitude=08h, x=0FFFFh, y=1FCDh, z=17CDh    ;#1A2E: 08 FF FF CD 1F CD 17
        FACE_EDGES <0,2,3>                                     ;#1A35: 03 00 02 03

        ; face normal x=-61.66, y=246.64, z=20.55
        FACE_NORM magnitude=0Ch, x=57C9h, y=1FC9h, z=1172h     ;#1A39: 0C C9 57 C9 1F 72 11
        FACE_EDGES <3,4,5>                                     ;#1A40: 03 03 04 05

        ; face normal x=61.66, y=246.64, z=20.55
        FACE_NORM magnitude=0Ch, x=17C9h, y=1FC9h, z=1172h     ;#1A44: 0C C9 17 C9 1F 72 11
        FACE_EDGES <1,2,6>                                     ;#1A4B: 03 01 02 06

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=1Ch, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#1A4F: 1C FF FF FF FF FA 5F
        FACE_EDGES <5,6,7,8,11,12,13,14>                       ;#1A56: 08 05 06 07 08 0B 0C ...

        ; face normal x=-61.66, y=-246.64, z=20.55
        FACE_NORM magnitude=0Ch, x=57C9h, y=5FC9h, z=1172h     ;#1A5F: 0C C9 57 C9 5F 72 11
        FACE_EDGES <4,7,10>                                    ;#1A66: 03 04 07 0A

        ; face normal x=0, y=-247.31, z=61.83
        FACE_NORM magnitude=08h, x=0FFFFh, y=5FCDh, z=17CDh    ;#1A6A: 08 FF FF CD 5F CD 17
        FACE_EDGES <0,9,10>                                    ;#1A71: 03 00 09 0A

        ; face normal x=61.66, y=-246.64, z=20.55
        FACE_NORM magnitude=0Ch, x=17C9h, y=5FC9h, z=1172h     ;#1A75: 0C C9 17 C9 5F 72 11
        FACE_EDGES <1,8,9>                                     ;#1A7C: 03 01 08 09

SHIP_THARGOID:
        ; Blueprint t19: ptrs, info, name, verts, edges, faces
        dw      SHIP_THARGOID_VERTICES                         ;#1A80 A2 1A
        dw      SHIP_THARGOID_EDGES                            ;#1A82 1A 1B
        dw      SHIP_THARGOID_FACES                            ;#1A84 4E 1B
        dw      SHIP_THARGOID_NAME                             ;#1A86 9A 1A
        GEOMETRY vertices=20, edges=26, faces=10               ;#1A88: 0A 1A 14
        SHIP_HULL pad=64h, energy=0FFh                         ;#1A8B: 64 FF
        SHIP_DRAW scale=14h, vdist=0Fh, norm=01h               ;#1A8D: 14 0F 01
        SHIP_COMBAT radius=6Eh, hit=20h, behav=3Eh             ;#1A90: 6E 20 3E
        SHIP_AI missile=81h, loot=00h, aggro=96h               ;#1A93: 81 00 96
        SHIP_REWARD bounty=0096h, score=0096h                  ;#1A96: 96 00 96 00

SHIP_THARGOID_NAME:
        ; Ship name (bit7-terminated)
        db      "Thargoid"C                                    ;#1A9A: 54 68 61 72 67 6F 69 ...

SHIP_THARGOID_VERTICES:
        ; 20 vertices (6B: 3 antilog words)
        VERTEX x=32, y=-48, z=48                               ;#1AA2: 00 14 57 56 57 16
        VERTEX x=32, y=-68, z=0                                ;#1AA8: 00 14 5A 58 FF FF
        VERTEX x=32, y=-48, z=-48                              ;#1AAE: 00 14 57 56 57 56
        VERTEX x=32, y=0, z=-68                                ;#1AB4: 00 14 FF FF 5A 58
        VERTEX x=32, y=48, z=-48                               ;#1ABA: 00 14 57 16 57 56
        VERTEX x=32, y=68, z=0                                 ;#1AC0: 00 14 5A 18 FF FF
        VERTEX x=32, y=48, z=48                                ;#1AC6: 00 14 57 16 57 16
        VERTEX x=32, y=0, z=68                                 ;#1ACC: 00 14 FF FF 5A 18
        VERTEX x=-24, y=-116, z=116                            ;#1AD2: 57 52 6F 5B 6F 1B
        VERTEX x=-24, y=-164, z=0                              ;#1AD8: 57 52 6E 5D FF FF
        VERTEX x=-24, y=-116, z=-116                           ;#1ADE: 57 52 6F 5B 6F 5B
        VERTEX x=-24, y=0, z=-164                              ;#1AE4: 57 52 FF FF 6E 5D
        VERTEX x=-24, y=116, z=-116                            ;#1AEA: 57 52 6F 1B 6F 5B
        VERTEX x=-24, y=164, z=0                               ;#1AF0: 57 52 6E 1D FF FF
        VERTEX x=-24, y=116, z=116                             ;#1AF6: 57 52 6F 1B 6F 1B
        VERTEX x=-24, y=0, z=164                               ;#1AFC: 57 52 FF FF 6E 1D
        VERTEX x=-24, y=64, z=80                               ;#1B02: 57 52 00 18 4A 19
        VERTEX x=-24, y=64, z=-80                              ;#1B08: 57 52 00 18 4A 59
        VERTEX x=-24, y=-64, z=-80                             ;#1B0E: 57 52 00 58 4A 59
        VERTEX x=-24, y=-64, z=80                              ;#1B14: 57 52 00 58 4A 19
SHIP_THARGOID_EDGES:
        ; 26 edges (2B: v1,v2 indices)
        EDGE    0, 7                                           ;#1B1A: 00 07
        EDGE    0, 1                                           ;#1B1C: 00 01
        EDGE    1, 2                                           ;#1B1E: 01 02
        EDGE    2, 3                                           ;#1B20: 02 03
        EDGE    3, 4                                           ;#1B22: 03 04
        EDGE    4, 5                                           ;#1B24: 04 05
        EDGE    5, 6                                           ;#1B26: 05 06
        EDGE    6, 7                                           ;#1B28: 06 07
        EDGE    0, 8                                           ;#1B2A: 00 08
        EDGE    1, 9                                           ;#1B2C: 01 09
        EDGE    2, 10                                          ;#1B2E: 02 0A
        EDGE    3, 11                                          ;#1B30: 03 0B
        EDGE    4, 12                                          ;#1B32: 04 0C
        EDGE    5, 13                                          ;#1B34: 05 0D
        EDGE    6, 14                                          ;#1B36: 06 0E
        EDGE    7, 15                                          ;#1B38: 07 0F
        EDGE    8, 15                                          ;#1B3A: 08 0F
        EDGE    8, 9                                           ;#1B3C: 08 09
        EDGE    9, 10                                          ;#1B3E: 09 0A
        EDGE    10, 11                                         ;#1B40: 0A 0B
        EDGE    11, 12                                         ;#1B42: 0B 0C
        EDGE    12, 13                                         ;#1B44: 0C 0D
        EDGE    13, 14                                         ;#1B46: 0D 0E
        EDGE    14, 15                                         ;#1B48: 0E 0F
        EDGE    16, 17                                         ;#1B4A: 10 11
        EDGE    18, 19                                         ;#1B4C: 12 13

SHIP_THARGOID_FACES:
        ; 10 faces (FACE_NORM + edge-index list)
        ; face normal x=215.42, y=-126.71, z=50.67
        FACE_NORM magnitude=3Ch, x=1F01h, y=5BF1h, z=16A7h     ;#1B4E: 3C 01 1F F1 5B A7 16
        FACE_EDGES <1,8,9,17>                                  ;#1B55: 04 01 08 09 11

        ; face normal x=215.42, y=-126.71, z=-50.67
        FACE_NORM magnitude=3Ch, x=1F01h, y=5BF1h, z=56A7h     ;#1B5A: 3C 01 1F F1 5B A7 56
        FACE_EDGES <2,9,10,18>                                 ;#1B61: 04 02 09 0A 12

        ; face normal x=215.42, y=-50.67, z=-126.71
        FACE_NORM magnitude=3Ch, x=1F01h, y=56A7h, z=5BF1h     ;#1B66: 3C 01 1F A7 56 F1 5B
        FACE_EDGES <3,10,11,19>                                ;#1B6D: 04 03 0A 0B 13

        ; face normal x=215.42, y=50.67, z=-126.71
        FACE_NORM magnitude=3Ch, x=1F01h, y=16A7h, z=5BF1h     ;#1B72: 3C 01 1F A7 16 F1 5B
        FACE_EDGES <4,11,12,20>                                ;#1B79: 04 04 0B 0C 14

        ; face normal x=254.96, y=0, z=0
        FACE_NORM magnitude=20h, x=1FFAh, y=0FFFFh, z=0FFFFh   ;#1B7E: 20 FA 1F FF FF FF FF
        FACE_EDGES <0,1,2,3,4,5,6,7>                           ;#1B85: 08 00 01 02 03 04 05 ...

        ; face normal x=215.42, y=126.71, z=-50.67
        FACE_NORM magnitude=3Ch, x=1F01h, y=1BF1h, z=56A7h     ;#1B8E: 3C 01 1F F1 1B A7 56
        FACE_EDGES <5,12,13,21>                                ;#1B95: 04 05 0C 0D 15

        ; face normal x=215.42, y=126.71, z=50.67
        FACE_NORM magnitude=3Ch, x=1F01h, y=1BF1h, z=16A7h     ;#1B9A: 3C 01 1F F1 1B A7 16
        FACE_EDGES <6,13,14,22>                                ;#1BA1: 04 06 0D 0E 16

        ; face normal x=215.42, y=50.67, z=126.71
        FACE_NORM magnitude=3Ch, x=1F01h, y=16A7h, z=1BF1h     ;#1BA6: 3C 01 1F A7 16 F1 1B
        FACE_EDGES <7,14,15,23>                                ;#1BAD: 04 07 0E 0F 17

        ; face normal x=215.42, y=-50.67, z=126.71
        FACE_NORM magnitude=3Ch, x=1F01h, y=56A7h, z=1BF1h     ;#1BB2: 3C 01 1F A7 56 F1 1B
        FACE_EDGES <0,8,15,16>                                 ;#1BB9: 04 00 08 0F 10

        ; face normal x=-254.96, y=0, z=0
        FACE_NORM magnitude=18h, x=5FFAh, y=0FFFFh, z=0FFFFh   ;#1BBE: 18 FA 5F FF FF FF FF
        FACE_EDGES <16,17,18,19,20,21,22,23,24,25>             ;#1BC5: 0A 10 11 12 13 14 15 ...

SHIP_TRANSPORTER:
        ; Blueprint t29: ptrs, info, name, verts, edges, faces
        dw      SHIP_TRANSPORTER_VERTICES                      ;#1BD0 F5 1B
        dw      SHIP_TRANSPORTER_EDGES                         ;#1BD2 D9 1C
        dw      SHIP_TRANSPORTER_FACES                         ;#1BD4 35 1D
        dw      SHIP_TRANSPORTER_NAME                          ;#1BD6 EA 1B
        GEOMETRY vertices=38, edges=46, faces=14               ;#1BD8: 0E 2E 26
        SHIP_HULL pad=19h, energy=50h                          ;#1BDB: 19 50
        SHIP_DRAW scale=1Eh, vdist=0Ch, norm=01h               ;#1BDD: 1E 0C 01
        SHIP_COMBAT radius=27h, hit=10h, behav=09h             ;#1BE0: 27 10 09
        SHIP_AI missile=00h, loot=00h, aggro=32h               ;#1BE3: 00 00 32
        SHIP_REWARD bounty=0000h, score=000Ah                  ;#1BE6: 00 00 0A 00

SHIP_TRANSPORTER_NAME:
        ; Ship name (bit7-terminated)
        db      "Transporter"C                                 ;#1BEA: 54 72 61 6E 73 70 6F ...

SHIP_TRANSPORTER_VERTICES:
        ; 38 vertices (6B: 3 antilog words)
        VERTEX x=0, y=10, z=-26                                ;#1BF5: FF FF 4A 0D CD 52
        VERTEX x=-25, y=4, z=-26                               ;#1BFB: 93 52 00 08 CD 52
        VERTEX x=-28, y=-3, z=-26                              ;#1C01: 3B 53 57 46 CD 52
        VERTEX x=-25, y=-8, z=-26                              ;#1C07: 93 52 00 4C CD 52
        VERTEX x=26, y=-8, z=-26                               ;#1C0D: CD 12 00 4C CD 52
        VERTEX x=29, y=-3, z=-26                               ;#1C13: 6F 13 57 46 CD 52
        VERTEX x=26, y=4, z=-26                                ;#1C19: CD 12 00 08 CD 52
        VERTEX x=0, y=6, z=12                                  ;#1C1F: FF FF 57 0A 57 0E
        VERTEX x=-30, y=-1, z=12                               ;#1C25: A1 53 00 40 57 0E
        VERTEX x=-33, y=-8, z=12                               ;#1C2B: 2D 54 00 4C 57 0E
        VERTEX x=33, y=-8, z=12                                ;#1C31: 2D 14 00 4C 57 0E
        VERTEX x=30, y=-1, z=12                                ;#1C37: A1 13 00 40 57 0E
        VERTEX x=-11, y=-2, z=30                               ;#1C3D: D6 4D 00 44 A1 13
        VERTEX x=-13, y=-8, z=30                               ;#1C43: CD 4E 00 4C A1 13
        VERTEX x=14, y=-8, z=30                                ;#1C49: 3B 0F 00 4C A1 13
        VERTEX x=11, y=-2, z=30                                ;#1C4F: D6 0D 00 44 A1 13
        VERTEX x=-5, y=6, z=2                                  ;#1C55: 4A 49 57 0A 00 04
        VERTEX x=-18, y=3, z=2                                 ;#1C5B: AE 50 57 06 00 04
        VERTEX x=-5, y=7, z=-7                                 ;#1C61: 4A 49 3B 0B 3B 4B
        VERTEX x=-18, y=4, z=-7                                ;#1C67: AE 50 00 08 3B 4B
        VERTEX x=-11, y=6, z=-14                               ;#1C6D: D6 4D 57 0A 3B 4F
        VERTEX x=-11, y=5, z=-7                                ;#1C73: D6 4D 4A 09 3B 4B
        VERTEX x=5, y=7, z=-14                                 ;#1C79: 4A 09 3B 0B 3B 4F
        VERTEX x=18, y=4, z=-14                                ;#1C7F: AE 10 00 08 3B 4F
        VERTEX x=11, y=5, z=-7                                 ;#1C85: D6 0D 4A 09 3B 4B
        VERTEX x=5, y=6, z=-3                                  ;#1C8B: 4A 09 57 0A 57 46
        VERTEX x=18, y=3, z=-3                                 ;#1C91: AE 10 57 06 57 46
        VERTEX x=11, y=4, z=8                                  ;#1C97: D6 0D 00 08 00 0C
        VERTEX x=11, y=5, z=-3                                 ;#1C9D: D6 0D 4A 09 57 46
        VERTEX x=-16, y=-8, z=-13                              ;#1CA3: 00 50 00 4C CD 4E
        VERTEX x=-16, y=-8, z=16                               ;#1CA9: 00 50 00 4C 00 10
        VERTEX x=17, y=-8, z=-13                               ;#1CAF: 5A 10 00 4C CD 4E
        VERTEX x=17, y=-8, z=16                                ;#1CB5: 5A 10 00 4C 00 10
        VERTEX x=-13, y=-3, z=-26                              ;#1CBB: CD 4E 57 46 CD 52
        VERTEX x=13, y=-3, z=-26                               ;#1CC1: CD 0E 57 46 CD 52
        VERTEX x=9, y=3, z=-26                                 ;#1CC7: AE 0C 57 06 CD 52
        VERTEX x=-8, y=3, z=-26                                ;#1CCD: 00 4C 57 06 CD 52
        VERTEX x=0, y=-2, z=30                                 ;#1CD3: FF FF 00 44 A1 13
SHIP_TRANSPORTER_EDGES:
        ; 46 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#1CD9: 00 01
        EDGE    1, 2                                           ;#1CDB: 01 02
        EDGE    2, 3                                           ;#1CDD: 02 03
        EDGE    3, 4                                           ;#1CDF: 03 04
        EDGE    4, 5                                           ;#1CE1: 04 05
        EDGE    5, 6                                           ;#1CE3: 05 06
        EDGE    0, 6                                           ;#1CE5: 00 06
        EDGE    0, 7                                           ;#1CE7: 00 07
        EDGE    1, 8                                           ;#1CE9: 01 08
        EDGE    2, 9                                           ;#1CEB: 02 09
        EDGE    3, 9                                           ;#1CED: 03 09
        EDGE    4, 10                                          ;#1CEF: 04 0A
        EDGE    5, 10                                          ;#1CF1: 05 0A
        EDGE    6, 11                                          ;#1CF3: 06 0B
        EDGE    7, 8                                           ;#1CF5: 07 08
        EDGE    8, 9                                           ;#1CF7: 08 09
        EDGE    10, 11                                         ;#1CF9: 0A 0B
        EDGE    7, 11                                          ;#1CFB: 07 0B
        EDGE    7, 15                                          ;#1CFD: 07 0F
        EDGE    7, 12                                          ;#1CFF: 07 0C
        EDGE    8, 12                                          ;#1D01: 08 0C
        EDGE    9, 13                                          ;#1D03: 09 0D
        EDGE    10, 14                                         ;#1D05: 0A 0E
        EDGE    11, 15                                         ;#1D07: 0B 0F
        EDGE    12, 13                                         ;#1D09: 0C 0D
        EDGE    13, 14                                         ;#1D0B: 0D 0E
        EDGE    14, 15                                         ;#1D0D: 0E 0F
        EDGE    12, 15                                         ;#1D0F: 0C 0F
        EDGE    16, 17                                         ;#1D11: 10 11
        EDGE    18, 19                                         ;#1D13: 12 13
        EDGE    19, 20                                         ;#1D15: 13 14
        EDGE    18, 20                                         ;#1D17: 12 14
        EDGE    20, 21                                         ;#1D19: 14 15
        EDGE    22, 23                                         ;#1D1B: 16 17
        EDGE    23, 24                                         ;#1D1D: 17 18
        EDGE    24, 22                                         ;#1D1F: 18 16
        EDGE    25, 26                                         ;#1D21: 19 1A
        EDGE    26, 27                                         ;#1D23: 1A 1B
        EDGE    25, 27                                         ;#1D25: 19 1B
        EDGE    27, 28                                         ;#1D27: 1B 1C
        EDGE    29, 30                                         ;#1D29: 1D 1E
        EDGE    31, 32                                         ;#1D2B: 1F 20
        EDGE    33, 34                                         ;#1D2D: 21 22
        EDGE    34, 35                                         ;#1D2F: 22 23
        EDGE    35, 36                                         ;#1D31: 23 24
        EDGE    36, 33                                         ;#1D33: 24 21

SHIP_TRANSPORTER_FACES:
        ; 14 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=1Ah, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#1D35: 1A FF FF FF FF FA 5F
        FACE_EDGES <0,1,2,3,4,5,6,42,43,44,45>                 ;#1D3C: 0B 00 01 02 03 04 05 ...

        ; face normal x=-234.75, y=97.77, z=-19.56
        FACE_NORM magnitude=1Ah, x=5F80h, y=1A72h, z=5129h     ;#1D48: 1A 80 5F 72 1A 29 51
        FACE_EDGES <1,8,9,15>                                  ;#1D4F: 04 01 08 09 0F

        ; face normal x=-215.56, y=-129.31, z=-43.10
        FACE_NORM magnitude=1Eh, x=5F02h, y=5C0Fh, z=55B8h     ;#1D54: 1E 02 5F 0F 5C B8 55
        FACE_EDGES <2,9,10>                                    ;#1D5B: 03 02 09 0A

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=08h, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#1D5F: 08 FF FF FA 5F FF FF
        FACE_EDGES <3,10,11,21,22,25,40,41>                    ;#1D66: 08 03 0A 0B 15 16 19 ...

        ; face normal x=217.91, y=-125.68, z=-41.89
        FACE_NORM magnitude=1Eh, x=1F12h, y=5BE5h, z=558Eh     ;#1D6F: 1E 12 1F E5 5B 8E 55
        FACE_EDGES <4,11,12>                                   ;#1D76: 03 04 0B 0C

        ; face normal x=235.23, y=98.04, z=-9.80
        FACE_NORM magnitude=1Ah, x=1F83h, y=1A76h, z=4D2Ch     ;#1D7A: 1A 83 1F 76 1A 2C 4D
        FACE_EDGES <5,12,13,16>                                ;#1D81: 04 05 0C 0D 10

        ; face normal x=69.42, y=242.83, z=34.71
        FACE_NORM magnitude=07h, x=1878h, y=1FB2h, z=SHIP_COBRA_MK1_FACES ;#1D86: 07 78 18 B2 1F 78 14
        FACE_EDGES <6,7,13,17,33,34,35,36,37,38,39>            ;#1D8D: 0B 06 07 0D 11 21 22 ...

        ; face normal x=-69.42, y=242.83, z=34.71
        FACE_NORM magnitude=07h, x=5878h, y=1FB2h, z=SHIP_COBRA_MK1_FACES ;#1D99: 07 78 58 B2 1F 78 14
        FACE_EDGES <0,7,8,14,28,29,30,31,32>                   ;#1DA0: 09 00 07 08 0E 1C 1D ...

        ; face normal x=-58.13, y=232.54, z=87.20
        FACE_NORM magnitude=09h, x=5772h, y=1F72h, z=19C9h     ;#1DAA: 09 72 57 72 1F C9 19
        FACE_EDGES <14,19,20>                                  ;#1DB1: 03 0E 13 14

        ; face normal x=-163.54, y=72.69, z=181.63
        FACE_NORM magnitude=1Ch, x=5D6Ah, y=18BCh, z=1E05h     ;#1DB5: 1C 6A 5D BC 18 05 1E
        FACE_EDGES <15,20,21,24>                               ;#1DBC: 04 0F 14 15 18

        ; face normal x=163.54, y=72.69, z=181.63
        FACE_NORM magnitude=1Ch, x=1D6Ah, y=18BCh, z=1E05h     ;#1DC1: 1C 6A 1D BC 18 05 1E
        FACE_EDGES <16,22,23,26>                               ;#1DC8: 04 10 16 17 1A

        ; face normal x=58.13, y=232.54, z=87.20
        FACE_NORM magnitude=09h, x=1772h, y=1F72h, z=19C9h     ;#1DCD: 09 72 17 72 1F C9 19
        FACE_EDGES <17,18,23>                                  ;#1DD4: 03 11 12 17

        ; face normal x=0, y=233.01, z=103.56
        FACE_NORM magnitude=0Ah, x=0FFFFh, y=1F75h, z=1AC7h    ;#1DD8: 0A FF FF 75 1F C7 1A
        FACE_EDGES <18,19,27>                                  ;#1DDF: 03 12 13 1B

        ; face normal x=0, y=0, z=254.96
        FACE_NORM magnitude=1Eh, x=0FFFFh, y=0FFFFh, z=1FFAh   ;#1DE3: 1E FF FF FF FF FA 1F
        FACE_EDGES <24,25,26,27>                               ;#1DEA: 04 18 19 1A 1B

SHIP_VIPER:
        ; Blueprint t12: ptrs, info, name, verts, edges, faces
        dw      SHIP_VIPER_VERTICES                            ;#1DEF 0E 1E
        dw      SHIP_VIPER_EDGES                               ;#1DF1 68 1E
        dw      SHIP_VIPER_FACES                               ;#1DF3 90 1E
        dw      SHIP_VIPER_NAME                                ;#1DF5 09 1E
        GEOMETRY vertices=15, edges=20, faces=7                ;#1DF7: 07 14 0F
        SHIP_HULL pad=26h, energy=78h                          ;#1DFA: 26 78
        SHIP_DRAW scale=1Eh, vdist=00h, norm=01h               ;#1DFC: 1E 00 01
        SHIP_COMBAT radius=3Ch, hit=1Ch, behav=52h             ;#1DFF: 3C 1C 52
        SHIP_AI missile=00h, loot=00h, aggro=64h               ;#1E02: 00 00 64
        SHIP_REWARD bounty=0000h, score=0032h                  ;#1E05: 00 00 32 00

SHIP_VIPER_NAME:
        ; Ship name (bit7-terminated)
        db      "Viper"C                                       ;#1E09: 56 69 70 65 F2

SHIP_VIPER_VERTICES:
        ; 15 vertices (6B: 3 antilog words)
        VERTEX x=0, y=0, z=72                                  ;#1E0E: FF FF FF FF AE 18
        VERTEX x=0, y=16, z=24                                 ;#1E14: FF FF 00 10 57 12
        VERTEX x=0, y=-16, z=24                                ;#1E1A: FF FF 00 50 57 12
        VERTEX x=48, y=0, z=-24                                ;#1E20: 57 16 FF FF 57 52
        VERTEX x=-48, y=0, z=-24                               ;#1E26: 57 56 FF FF 57 52
        VERTEX x=24, y=-16, z=-24                              ;#1E2C: 57 12 00 50 57 52
        VERTEX x=-24, y=-16, z=-24                             ;#1E32: 57 52 00 50 57 52
        VERTEX x=24, y=16, z=-24                               ;#1E38: 57 12 00 10 57 52
        VERTEX x=-24, y=16, z=-24                              ;#1E3E: 57 52 00 10 57 52
        VERTEX x=-32, y=0, z=-24                               ;#1E44: 00 54 FF FF 57 52
        VERTEX x=32, y=0, z=-24                                ;#1E4A: 00 14 FF FF 57 52
        VERTEX x=8, y=8, z=-24                                 ;#1E50: 00 0C 00 0C 57 52
        VERTEX x=-8, y=8, z=-24                                ;#1E56: 00 4C 00 0C 57 52
        VERTEX x=-8, y=-8, z=-24                               ;#1E5C: 00 4C 00 4C 57 52
        VERTEX x=8, y=-8, z=-24                                ;#1E62: 00 0C 00 4C 57 52
SHIP_VIPER_EDGES:
        ; 20 edges (2B: v1,v2 indices)
        EDGE    0, 3                                           ;#1E68: 00 03
        EDGE    0, 1                                           ;#1E6A: 00 01
        EDGE    0, 2                                           ;#1E6C: 00 02
        EDGE    0, 4                                           ;#1E6E: 00 04
        EDGE    1, 7                                           ;#1E70: 01 07
        EDGE    1, 8                                           ;#1E72: 01 08
        EDGE    2, 5                                           ;#1E74: 02 05
        EDGE    2, 6                                           ;#1E76: 02 06
        EDGE    7, 8                                           ;#1E78: 07 08
        EDGE    5, 6                                           ;#1E7A: 05 06
        EDGE    4, 8                                           ;#1E7C: 04 08
        EDGE    4, 6                                           ;#1E7E: 04 06
        EDGE    3, 7                                           ;#1E80: 03 07
        EDGE    3, 5                                           ;#1E82: 03 05
        EDGE    9, 12                                          ;#1E84: 09 0C
        EDGE    9, 13                                          ;#1E86: 09 0D
        EDGE    10, 11                                         ;#1E88: 0A 0B
        EDGE    10, 14                                         ;#1E8A: 0A 0E
        EDGE    11, 14                                         ;#1E8C: 0B 0E
        EDGE    12, 13                                         ;#1E8E: 0C 0D

SHIP_VIPER_FACES:
        ; 7 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=10h, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#1E90: 10 FF FF FA 1F FF FF
        FACE_EDGES <4,5,8>                                     ;#1E97: 03 04 05 08

        ; face normal x=-136.32, y=204.48, z=68.16
        FACE_NORM magnitude=13h, x=5C5Dh, y=1EB4h, z=185Dh     ;#1E9B: 13 5D 5C B4 1E 5D 18
        FACE_EDGES <1,3,5,10>                                  ;#1EA2: 04 01 03 05 0A

        ; face normal x=136.32, y=204.48, z=68.16
        FACE_NORM magnitude=13h, x=1C5Dh, y=1EB4h, z=185Dh     ;#1EA7: 13 5D 1C B4 1E 5D 18
        FACE_EDGES <0,1,4,12>                                  ;#1EAE: 04 00 01 04 0C

        ; face normal x=-136.32, y=-204.48, z=68.16
        FACE_NORM magnitude=13h, x=5C5Dh, y=5EB4h, z=185Dh     ;#1EB3: 13 5D 5C B4 5E 5D 18
        FACE_EDGES <2,3,7,11>                                  ;#1EBA: 04 02 03 07 0B

        ; face normal x=136.32, y=-204.48, z=68.16
        FACE_NORM magnitude=13h, x=1C5Dh, y=5EB4h, z=185Dh     ;#1EBF: 13 5D 1C B4 5E 5D 18
        FACE_EDGES <0,2,6,13>                                  ;#1EC6: 04 00 02 06 0D

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=10h, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#1ECB: 10 FF FF FA 5F FF FF
        FACE_EDGES <6,7,9>                                     ;#1ED2: 03 06 07 09

        ; face normal x=0, y=0, z=-254.96
        FACE_NORM magnitude=18h, x=0FFFFh, y=0FFFFh, z=5FFAh   ;#1ED6: 18 FF FF FF FF FA 5F
        FACE_EDGES <8,9,10,11,12,13,14,15,16,17,18,19>         ;#1EDD: 0C 08 09 0A 0B 0C 0D ...

SHIP_THARGON:
        ; Blueprint t6: ptrs, info, name, verts, edges, faces
        dw      SHIP_THARGON_VERTICES                          ;#1EEA 0B 1F
        dw      SHIP_THARGON_EDGES                             ;#1EEC 47 1F
        dw      SHIP_THARGON_FACES                             ;#1EEE 65 1F
        dw      SHIP_THARGON_NAME                              ;#1EF0 04 1F
        GEOMETRY vertices=10, edges=15, faces=7                ;#1EF2: 07 0F 0A
        SHIP_HULL pad=23h, energy=1Eh                          ;#1EF5: 23 1E
        SHIP_DRAW scale=14h, vdist=06h, norm=01h               ;#1EF7: 14 06 01
        SHIP_COMBAT radius=23h, hit=18h, behav=3Eh             ;#1EFA: 23 18 3E
        SHIP_AI missile=00h, loot=00h, aggro=32h               ;#1EFD: 00 00 32
        SHIP_REWARD bounty=000Ah, score=0014h                  ;#1F00: 0A 00 14 00

SHIP_THARGON_NAME:
        ; Ship name (bit7-terminated)
        db      "Thargon"C                                     ;#1F04: 54 68 61 72 67 6F EE

SHIP_THARGON_VERTICES:
        ; 10 vertices (6B: 3 antilog words)
        VERTEX x=-9, y=6, z=0                                  ;#1F0B: AE 4C 57 0A FF FF
        VERTEX x=0, y=6, z=11                                  ;#1F11: FF FF 57 0A D6 0D
        VERTEX x=9, y=6, z=0                                   ;#1F17: AE 0C 57 0A FF FF
        VERTEX x=4, y=6, z=-7                                  ;#1F1D: 00 08 57 0A 3B 4B
        VERTEX x=-4, y=6, z=-7                                 ;#1F23: 00 48 57 0A 3B 4B
        VERTEX x=-20, y=-6, z=0                                ;#1F29: 4A 51 57 4A FF FF
        VERTEX x=0, y=-6, z=26                                 ;#1F2F: FF FF 57 4A CD 12
        VERTEX x=20, y=-6, z=0                                 ;#1F35: 4A 11 57 4A FF FF
        VERTEX x=6, y=-6, z=-20                                ;#1F3B: 57 0A 57 4A 4A 51
        VERTEX x=-6, y=-6, z=-20                               ;#1F41: 57 4A 57 4A 4A 51
SHIP_THARGON_EDGES:
        ; 15 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#1F47: 00 01
        EDGE    1, 2                                           ;#1F49: 01 02
        EDGE    2, 3                                           ;#1F4B: 02 03
        EDGE    3, 4                                           ;#1F4D: 03 04
        EDGE    4, 0                                           ;#1F4F: 04 00
        EDGE    5, 6                                           ;#1F51: 05 06
        EDGE    6, 7                                           ;#1F53: 06 07
        EDGE    7, 8                                           ;#1F55: 07 08
        EDGE    8, 9                                           ;#1F57: 08 09
        EDGE    9, 5                                           ;#1F59: 09 05
        EDGE    0, 5                                           ;#1F5B: 00 05
        EDGE    1, 6                                           ;#1F5D: 01 06
        EDGE    2, 7                                           ;#1F5F: 02 07
        EDGE    3, 8                                           ;#1F61: 03 08
        EDGE    4, 9                                           ;#1F63: 04 09

SHIP_THARGON_FACES:
        ; 7 faces (FACE_NORM + edge-index list)
        ; face normal x=-174.40, y=145.27, z=116.27
        FACE_NORM magnitude=09h, x=5DC9h, y=1CBBh, z=1B72h     ;#1F65: 09 C9 5D BB 1C 72 1B
        FACE_EDGES <0,11,5,10>                                 ;#1F6C: 04 00 0B 05 0A

        ; face normal x=174.40, y=145.27, z=116.27
        FACE_NORM magnitude=09h, x=1DC9h, y=1CBBh, z=1B72h     ;#1F71: 09 C9 1D BB 1C 72 1B
        FACE_EDGES <11,6,1,12>                                 ;#1F78: 04 0B 06 01 0C

        ; face normal x=163.10, y=163.10, z=-108.73
        FACE_NORM magnitude=09h, x=1D66h, y=1D66h, z=5B0Fh     ;#1F7D: 09 66 1D 66 1D 0F 5B
        FACE_EDGES <2,12,7,13>                                 ;#1F84: 04 02 0C 07 0D

        ; face normal x=0, y=193.57, z=-166.00
        FACE_NORM magnitude=09h, x=0FFFFh, y=1E63h, z=5D80h    ;#1F89: 09 FF FF 63 1E 80 5D
        FACE_EDGES <14,3,13,8>                                 ;#1F90: 04 0E 03 0D 08

        ; face normal x=-163.10, y=163.10, z=-108.73
        FACE_NORM magnitude=09h, x=5D66h, y=1D66h, z=5B0Fh     ;#1F95: 09 66 5D 66 1D 0F 5B
        FACE_EDGES <4,14,9,10>                                 ;#1F9C: 04 04 0E 09 0A

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=06h, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#1FA1: 06 FF FF FA 1F FF FF
        FACE_EDGES <0,1,2,3,4>                                 ;#1FA8: 05 00 01 02 03 04

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=06h, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#1FAE: 06 FF FF FA 5F FF FF
        FACE_EDGES <5,6,7,8,9>                                 ;#1FB5: 05 05 06 07 08 09

SHIP_WOLF_MK2:
        ; Blueprint t27: ptrs, info, name, verts, edges, faces
        dw      SHIP_WOLF_MK2_VERTICES                         ;#1FBB DE 1F
        dw      SHIP_WOLF_MK2_EDGES                            ;#1FBD 92 20
        dw      SHIP_WOLF_MK2_FACES                            ;#1FBF E8 20
        dw      SHIP_WOLF_MK2_NAME                             ;#1FC1 D5 1F
        GEOMETRY vertices=30, edges=43, faces=18               ;#1FC3: 12 2B 1E
        SHIP_HULL pad=45h, energy=0FFh                         ;#1FC6: 45 FF
        SHIP_DRAW scale=28h, vdist=1Dh, norm=01h               ;#1FC8: 28 1D 01
        SHIP_COMBAT radius=78h, hit=24h, behav=26h             ;#1FCB: 78 24 26
        SHIP_AI missile=83h, loot=91h, aggro=96h               ;#1FCE: 83 91 96
        SHIP_REWARD bounty=0073h, score=0096h                  ;#1FD1: 73 00 96 00

SHIP_WOLF_MK2_NAME:
        ; Ship name (bit7-terminated)
        db      "Wolf MKII"C                                   ;#1FD5: 57 6F 6C 66 20 4D 4B ...

SHIP_WOLF_MK2_VERTICES:
        ; 30 vertices (6B: 3 antilog words)
        VERTEX x=0, y=30, z=30                                 ;#1FDE: FF FF A1 13 A1 13
        VERTEX x=30, y=-30, z=30                               ;#1FE4: A1 13 A1 53 A1 13
        VERTEX x=30, y=-30, z=-30                              ;#1FEA: A1 13 A1 53 A1 53
        VERTEX x=-30, y=30, z=30                               ;#1FF0: A1 53 A1 13 A1 13
        VERTEX x=-30, y=0, z=120                               ;#1FF6: A1 53 FF FF A1 1B
        VERTEX x=30, y=0, z=120                                ;#1FFC: A1 13 FF FF A1 1B
        VERTEX x=30, y=30, z=30                                ;#2002: A1 13 A1 13 A1 13
        VERTEX x=-80, y=0, z=30                                ;#2008: 4A 59 FF FF A1 13
        VERTEX x=80, y=0, z=30                                 ;#200E: 4A 19 FF FF A1 13
        VERTEX x=80, y=0, z=-20                                ;#2014: 4A 19 FF FF 4A 51
        VERTEX x=30, y=30, z=-20                               ;#201A: A1 13 A1 13 4A 51
        VERTEX x=-30, y=30, z=-20                              ;#2020: A1 53 A1 13 4A 51
        VERTEX x=-80, y=0, z=-20                               ;#2026: 4A 59 FF FF 4A 51
        VERTEX x=-30, y=0, z=-50                               ;#202C: A1 53 FF FF 93 56
        VERTEX x=30, y=0, z=-50                                ;#2032: A1 13 FF FF 93 56
        VERTEX x=-30, y=-30, z=-30                             ;#2038: A1 53 A1 53 A1 53
        VERTEX x=-30, y=-30, z=30                              ;#203E: A1 53 A1 53 A1 13
        VERTEX x=-30, y=0, z=150                               ;#2044: A1 53 FF FF EA 1C
        VERTEX x=30, y=0, z=150                                ;#204A: A1 13 FF FF EA 1C
        VERTEX x=-70, y=5, z=-10                               ;#2050: 84 58 4A 09 4A 4D
        VERTEX x=-40, y=25, z=-10                              ;#2056: 4A 55 93 12 4A 4D
        VERTEX x=-40, y=25, z=20                               ;#205C: 4A 55 93 12 4A 11
        VERTEX x=-20, y=30, z=20                               ;#2062: 4A 51 A1 13 4A 11
        VERTEX x=-20, y=30, z=-10                              ;#2068: 4A 51 A1 13 4A 4D
        VERTEX x=20, y=30, z=-10                               ;#206E: 4A 11 A1 13 4A 4D
        VERTEX x=20, y=30, z=20                                ;#2074: 4A 11 A1 13 4A 11
        VERTEX x=40, y=25, z=20                                ;#207A: 4A 15 93 12 4A 11
        VERTEX x=40, y=25, z=-10                               ;#2080: 4A 15 93 12 4A 4D
        VERTEX x=70, y=5, z=-10                                ;#2086: 84 18 4A 09 4A 4D
        VERTEX x=0, y=0, z=120                                 ;#208C: FF FF FF FF A1 1B
SHIP_WOLF_MK2_EDGES:
        ; 43 edges (2B: v1,v2 indices)
        EDGE    0, 4                                           ;#2092: 00 04
        EDGE    0, 5                                           ;#2094: 00 05
        EDGE    14, 2                                          ;#2096: 0E 02
        EDGE    3, 4                                           ;#2098: 03 04
        EDGE    4, 5                                           ;#209A: 04 05
        EDGE    5, 6                                           ;#209C: 05 06
        EDGE    6, 3                                           ;#209E: 06 03
        EDGE    3, 7                                           ;#20A0: 03 07
        EDGE    7, 4                                           ;#20A2: 07 04
        EDGE    8, 5                                           ;#20A4: 08 05
        EDGE    6, 8                                           ;#20A6: 06 08
        EDGE    9, 8                                           ;#20A8: 09 08
        EDGE    10, 6                                          ;#20AA: 0A 06
        EDGE    11, 3                                          ;#20AC: 0B 03
        EDGE    12, 7                                          ;#20AE: 0C 07
        EDGE    12, 11                                         ;#20B0: 0C 0B
        EDGE    11, 10                                         ;#20B2: 0B 0A
        EDGE    10, 9                                          ;#20B4: 0A 09
        EDGE    9, 14                                          ;#20B6: 09 0E
        EDGE    14, 10                                         ;#20B8: 0E 0A
        EDGE    13, 11                                         ;#20BA: 0D 0B
        EDGE    13, 12                                         ;#20BC: 0D 0C
        EDGE    13, 14                                         ;#20BE: 0D 0E
        EDGE    12, 15                                         ;#20C0: 0C 0F
        EDGE    15, 2                                          ;#20C2: 0F 02
        EDGE    2, 9                                           ;#20C4: 02 09
        EDGE    15, 16                                         ;#20C6: 0F 10
        EDGE    2, 1                                           ;#20C8: 02 01
        EDGE    7, 16                                          ;#20CA: 07 10
        EDGE    16, 1                                          ;#20CC: 10 01
        EDGE    1, 8                                           ;#20CE: 01 08
        EDGE    5, 1                                           ;#20D0: 05 01
        EDGE    4, 16                                          ;#20D2: 04 10
        EDGE    13, 15                                         ;#20D4: 0D 0F
        EDGE    4, 17                                          ;#20D6: 04 11
        EDGE    5, 18                                          ;#20D8: 05 12
        EDGE    19, 20                                         ;#20DA: 13 14
        EDGE    20, 21                                         ;#20DC: 14 15
        EDGE    22, 23                                         ;#20DE: 16 17
        EDGE    23, 24                                         ;#20E0: 17 18
        EDGE    24, 25                                         ;#20E2: 18 19
        EDGE    26, 27                                         ;#20E4: 1A 1B
        EDGE    27, 28                                         ;#20E6: 1B 1C

SHIP_WOLF_MK2_FACES:
        ; 18 faces (FACE_NORM + edge-index list)
        ; face normal x=0, y=241.85, z=80.62
        FACE_NORM magnitude=26h, x=0FFFFh, y=1FACh, z=1955h    ;#20E8: 26 FF FF AC 1F 55 19
        FACE_EDGES <3,4,5,6,0,1,35,34>                         ;#20EF: 08 03 04 05 06 00 01 ...

        ; face normal x=-128.61, y=208.95, z=69.65
        FACE_NORM magnitude=30h, x=5C07h, y=1ED4h, z=187Dh     ;#20F8: 30 07 5C D4 1E 7D 18
        FACE_EDGES <8,3,7,34>                                  ;#20FF: 04 08 03 07 22

        ; face normal x=128.61, y=208.95, z=69.65
        FACE_NORM magnitude=30h, x=1C07h, y=1ED4h, z=187Dh     ;#2104: 30 07 1C D4 1E 7D 18
        FACE_EDGES <5,9,10,35>                                 ;#210B: 04 05 09 0A 23

        ; face normal x=-131.16, y=218.65, z=0
        FACE_NORM magnitude=29h, x=5C24h, y=1F17h, z=0FFFFh    ;#2110: 29 24 5C 17 1F FF FF
        FACE_EDGES <14,7,13,15,36,37>                          ;#2117: 06 0E 07 0D 0F 24 25

        ; face normal x=0, y=254.96, z=0
        FACE_NORM magnitude=1Eh, x=0FFFFh, y=1FFAh, z=0FFFFh   ;#211E: 1E FF FF FA 1F FF FF
        FACE_EDGES <13,6,12,16,38,39,40>                       ;#2125: 07 0D 06 0C 10 26 27 ...

        ; face normal x=131.16, y=218.65, z=0
        FACE_NORM magnitude=29h, x=1C24h, y=1F17h, z=0FFFFh    ;#212D: 29 24 1C 17 1F FF FF
        FACE_EDGES <12,10,11,17,41,42>                         ;#2134: 06 0C 0A 0B 11 29 2A

        ; face normal x=97.64, y=166.56, z=-166.56
        FACE_NORM magnitude=2Ch, x=1A70h, y=1D85h, z=5D85h     ;#213B: 2C 70 1A 85 1D 85 5D
        FACE_EDGES <19,17,18>                                  ;#2142: 03 13 11 12

        ; face normal x=0, y=180.29, z=-180.29
        FACE_NORM magnitude=23h, x=0FFFFh, y=1DFAh, z=5DFAh    ;#2146: 23 FF FF FA 1D FA 5D
        FACE_EDGES <20,16,19,22>                               ;#214D: 04 14 10 13 16

        ; face normal x=-97.64, y=166.56, z=-166.56
        FACE_NORM magnitude=2Ch, x=5A70h, y=1D85h, z=5D85h     ;#2152: 2C 70 5A 85 1D 85 5D
        FACE_EDGES <21,15,20>                                  ;#2159: 03 15 0F 14

        ; face normal x=-115.09, y=-125.09, z=-190.06
        FACE_NORM magnitude=33h, x=5B63h, y=5BDEh, z=5E48h     ;#215D: 33 63 5B DE 5B 48 5E
        FACE_EDGES <23,33,21>                                  ;#2164: 03 17 21 15

        ; face normal x=-131.16, y=-218.65, z=0
        FACE_NORM magnitude=29h, x=5C24h, y=5F17h, z=0FFFFh    ;#2168: 29 24 5C 17 5F FF FF
        FACE_EDGES <26,23,28,14>                               ;#216F: 04 1A 17 1C 0E

        ; face normal x=-128.61, y=-208.95, z=69.65
        FACE_NORM magnitude=30h, x=5C07h, y=5ED4h, z=187Dh     ;#2174: 30 07 5C D4 5E 7D 18
        FACE_EDGES <32,28,8,34>                                ;#217B: 04 20 1C 08 22

        ; face normal x=0, y=-140.06, z=-213.09
        FACE_NORM magnitude=2Ah, x=0FFFFh, y=5C85h, z=5EF1h    ;#2180: 2A FF FF 85 5C F1 5E
        FACE_EDGES <33,24,2,22>                                ;#2187: 04 21 18 02 16

        ; face normal x=0, y=-254.96, z=0
        FACE_NORM magnitude=1Eh, x=0FFFFh, y=5FFAh, z=0FFFFh   ;#218C: 1E FF FF FA 5F FF FF
        FACE_EDGES <26,29,27,24>                               ;#2193: 04 1A 1D 1B 18

        ; face normal x=0, y=-241.85, z=80.62
        FACE_NORM magnitude=26h, x=0FFFFh, y=5FACh, z=1955h    ;#2198: 26 FF FF AC 5F 55 19
        FACE_EDGES <32,29,31,4,34,35>                          ;#219F: 06 20 1D 1F 04 22 23

        ; face normal x=128.61, y=-208.95, z=69.65
        FACE_NORM magnitude=30h, x=1C07h, y=5ED4h, z=187Dh     ;#21A6: 30 07 1C D4 5E 7D 18
        FACE_EDGES <31,30,9,35>                                ;#21AD: 04 1F 1E 09 23

        ; face normal x=131.16, y=-218.65, z=0
        FACE_NORM magnitude=29h, x=1C24h, y=5F17h, z=0FFFFh    ;#21B2: 29 24 1C 17 5F FF FF
        FACE_EDGES <27,25,30,11>                               ;#21B9: 04 1B 19 1E 0B

        ; face normal x=115.09, y=-125.09, z=-190.06
        FACE_NORM magnitude=33h, x=1B63h, y=5BDEh, z=5E48h     ;#21BE: 33 63 1B DE 5B 48 5E
        FACE_EDGES <25,2,18>                                   ;#21C5: 03 19 02 12

SHIP_LETTER_E:
        ; Glyph 'E' of title "ELITE": flat wireframe blueprint t8
        dw      SHIP_LETTER_E_VERTICES                         ;#21C9 E3 21
        dw      SHIP_LETTER_E_EDGES                            ;#21CB 2B 22
        dw      SHIP_LETTER_E_FACES                            ;#21CD 43 22
        dw      SHIP_LETTER_E_VERTICES                         ;#21CF E3 21
        GEOMETRY vertices=12, edges=12, faces=1                ;#21D1: 01 0C 0C
        SHIP_HULL pad=00h, energy=00h                          ;#21D4: 00 00
        SHIP_DRAW scale=00h, vdist=0FFh, norm=00h              ;#21D6: 00 FF 00
        SHIP_COMBAT radius=0Ch, hit=00h, behav=00h             ;#21D9: 0C 00 00
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#21DC: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#21DF: 00 00 00 00

SHIP_LETTER_E_VERTICES:
        ; 12 vertices (6B: 3 antilog words)
        VERTEX x=-6, y=10, z=0                                 ;#21E3: 57 4A 4A 0D FF FF
        VERTEX x=6, y=10, z=0                                  ;#21E9: 57 0A 4A 0D FF FF
        VERTEX x=6, y=6, z=0                                   ;#21EF: 57 0A 57 0A FF FF
        VERTEX x=-2, y=6, z=0                                  ;#21F5: 00 44 57 0A FF FF
        VERTEX x=-2, y=2, z=0                                  ;#21FB: 00 44 00 04 FF FF
        VERTEX x=6, y=2, z=0                                   ;#2201: 57 0A 00 04 FF FF
        VERTEX x=6, y=-2, z=0                                  ;#2207: 57 0A 00 44 FF FF
        VERTEX x=-2, y=-2, z=0                                 ;#220D: 00 44 00 44 FF FF
        VERTEX x=-2, y=-6, z=0                                 ;#2213: 00 44 57 4A FF FF
        VERTEX x=6, y=-6, z=0                                  ;#2219: 57 0A 57 4A FF FF
        VERTEX x=6, y=-10, z=0                                 ;#221F: 57 0A 4A 4D FF FF
        VERTEX x=-6, y=-10, z=0                                ;#2225: 57 4A 4A 4D FF FF
SHIP_LETTER_E_EDGES:
        ; 12 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#222B: 00 01
        EDGE    1, 2                                           ;#222D: 01 02
        EDGE    2, 3                                           ;#222F: 02 03
        EDGE    3, 4                                           ;#2231: 03 04
        EDGE    4, 5                                           ;#2233: 04 05
        EDGE    5, 6                                           ;#2235: 05 06
        EDGE    6, 7                                           ;#2237: 06 07
        EDGE    7, 8                                           ;#2239: 07 08
        EDGE    8, 9                                           ;#223B: 08 09
        EDGE    9, 10                                          ;#223D: 09 0A
        EDGE    10, 11                                         ;#223F: 0A 0B
        EDGE    11, 0                                          ;#2241: 0B 00

SHIP_LETTER_E_FACES:
        ; 1 faces (FACE_NORM + edge-index list)
        FACE_EDGES <0,1,2,3,4,5,6,7,8,9,10,11>                 ;#2243: 0C 00 01 02 03 04 05 ...

SHIP_LETTER_L:
        ; Glyph 'L' of title "ELITE": flat wireframe blueprint t9
        dw      SHIP_LETTER_L_VERTICES                         ;#2250 6A 22
        dw      SHIP_LETTER_L_EDGES                            ;#2252 8E 22
        dw      SHIP_LETTER_L_FACES                            ;#2254 9A 22
        dw      SHIP_LETTER_L_VERTICES                         ;#2256 6A 22
        GEOMETRY vertices=6, edges=6, faces=1                  ;#2258: 01 06 06
        SHIP_HULL pad=00h, energy=00h                          ;#225B: 00 00
        SHIP_DRAW scale=00h, vdist=0FFh, norm=00h              ;#225D: 00 FF 00
        SHIP_COMBAT radius=0Ch, hit=00h, behav=00h             ;#2260: 0C 00 00
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#2263: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#2266: 00 00 00 00

SHIP_LETTER_L_VERTICES:
        ; 6 vertices (6B: 3 antilog words)
        VERTEX x=-6, y=10, z=0                                 ;#226A: 57 4A 4A 0D FF FF
        VERTEX x=-2, y=10, z=0                                 ;#2270: 00 44 4A 0D FF FF
        VERTEX x=-2, y=-6, z=0                                 ;#2276: 00 44 57 4A FF FF
        VERTEX x=6, y=-6, z=0                                  ;#227C: 57 0A 57 4A FF FF
        VERTEX x=6, y=-10, z=0                                 ;#2282: 57 0A 4A 4D FF FF
        VERTEX x=-6, y=-10, z=0                                ;#2288: 57 4A 4A 4D FF FF
SHIP_LETTER_L_EDGES:
        ; 6 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#228E: 00 01
        EDGE    1, 2                                           ;#2290: 01 02
        EDGE    2, 3                                           ;#2292: 02 03
        EDGE    3, 4                                           ;#2294: 03 04
        EDGE    4, 5                                           ;#2296: 04 05
        EDGE    5, 0                                           ;#2298: 05 00

SHIP_LETTER_L_FACES:
        ; 1 faces (FACE_NORM + edge-index list)
        FACE_EDGES <0,1,2,3,4,5>                               ;#229A: 06 00 01 02 03 04 05

SHIP_LETTER_I:
        ; Glyph 'I' of title "ELITE": flat wireframe blueprint t10
        dw      SHIP_LETTER_I_VERTICES                         ;#22A1 BB 22
        dw      SHIP_LETTER_I_EDGES                            ;#22A3 03 23
        dw      SHIP_LETTER_I_FACES                            ;#22A5 1B 23
        dw      SHIP_LETTER_I_VERTICES                         ;#22A7 BB 22
        GEOMETRY vertices=12, edges=12, faces=1                ;#22A9: 01 0C 0C
        SHIP_HULL pad=00h, energy=00h                          ;#22AC: 00 00
        SHIP_DRAW scale=00h, vdist=0FFh, norm=00h              ;#22AE: 00 FF 00
        SHIP_COMBAT radius=0Ch, hit=00h, behav=00h             ;#22B1: 0C 00 00
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#22B4: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#22B7: 00 00 00 00

SHIP_LETTER_I_VERTICES:
        ; 12 vertices (6B: 3 antilog words)
        VERTEX x=-6, y=10, z=0                                 ;#22BB: 57 4A 4A 0D FF FF
        VERTEX x=6, y=10, z=0                                  ;#22C1: 57 0A 4A 0D FF FF
        VERTEX x=6, y=6, z=0                                   ;#22C7: 57 0A 57 0A FF FF
        VERTEX x=2, y=6, z=0                                   ;#22CD: 00 04 57 0A FF FF
        VERTEX x=2, y=-6, z=0                                  ;#22D3: 00 04 57 4A FF FF
        VERTEX x=6, y=-6, z=0                                  ;#22D9: 57 0A 57 4A FF FF
        VERTEX x=6, y=-10, z=0                                 ;#22DF: 57 0A 4A 4D FF FF
        VERTEX x=-6, y=-10, z=0                                ;#22E5: 57 4A 4A 4D FF FF
        VERTEX x=-6, y=-6, z=0                                 ;#22EB: 57 4A 57 4A FF FF
        VERTEX x=-2, y=-6, z=0                                 ;#22F1: 00 44 57 4A FF FF
        VERTEX x=-2, y=6, z=0                                  ;#22F7: 00 44 57 0A FF FF
        VERTEX x=-6, y=6, z=0                                  ;#22FD: 57 4A 57 0A FF FF
SHIP_LETTER_I_EDGES:
        ; 12 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#2303: 00 01
        EDGE    1, 2                                           ;#2305: 01 02
        EDGE    2, 3                                           ;#2307: 02 03
        EDGE    3, 4                                           ;#2309: 03 04
        EDGE    4, 5                                           ;#230B: 04 05
        EDGE    5, 6                                           ;#230D: 05 06
        EDGE    6, 7                                           ;#230F: 06 07
        EDGE    7, 8                                           ;#2311: 07 08
        EDGE    8, 9                                           ;#2313: 08 09
        EDGE    9, 10                                          ;#2315: 09 0A
        EDGE    10, 11                                         ;#2317: 0A 0B
        EDGE    11, 0                                          ;#2319: 0B 00

SHIP_LETTER_I_FACES:
        ; 1 faces (FACE_NORM + edge-index list)
        FACE_EDGES <0,1,2,3,4,5,6,7,8,9,10,11>                 ;#231B: 0C 00 01 02 03 04 05 ...

SHIP_LETTER_T:
        ; Glyph 'T' of title "ELITE" (final E reuses t8): blueprint t11
        dw      SHIP_LETTER_T_VERTICES                         ;#2328 42 23
        dw      SHIP_LETTER_T_EDGES                            ;#232A 72 23
        dw      SHIP_LETTER_T_FACES                            ;#232C 82 23
        dw      SHIP_LETTER_T_VERTICES                         ;#232E 42 23
        GEOMETRY vertices=8, edges=8, faces=1                  ;#2330: 01 08 08
        SHIP_HULL pad=00h, energy=00h                          ;#2333: 00 00
        SHIP_DRAW scale=00h, vdist=0FFh, norm=00h              ;#2335: 00 FF 00
        SHIP_COMBAT radius=0Ch, hit=00h, behav=00h             ;#2338: 0C 00 00
        SHIP_AI missile=00h, loot=00h, aggro=00h               ;#233B: 00 00 00
        SHIP_REWARD bounty=0000h, score=0000h                  ;#233E: 00 00 00 00

SHIP_LETTER_T_VERTICES:
        ; 8 vertices (6B: 3 antilog words)
        VERTEX x=-6, y=10, z=0                                 ;#2342: 57 4A 4A 0D FF FF
        VERTEX x=6, y=10, z=0                                  ;#2348: 57 0A 4A 0D FF FF
        VERTEX x=6, y=6, z=0                                   ;#234E: 57 0A 57 0A FF FF
        VERTEX x=2, y=6, z=0                                   ;#2354: 00 04 57 0A FF FF
        VERTEX x=2, y=-10, z=0                                 ;#235A: 00 04 4A 4D FF FF
        VERTEX x=-2, y=-10, z=0                                ;#2360: 00 44 4A 4D FF FF
        VERTEX x=-2, y=6, z=0                                  ;#2366: 00 44 57 0A FF FF
        VERTEX x=-6, y=6, z=0                                  ;#236C: 57 4A 57 0A FF FF
SHIP_LETTER_T_EDGES:
        ; 8 edges (2B: v1,v2 indices)
        EDGE    0, 1                                           ;#2372: 00 01
        EDGE    1, 2                                           ;#2374: 01 02
        EDGE    2, 3                                           ;#2376: 02 03
        EDGE    3, 4                                           ;#2378: 03 04
        EDGE    4, 5                                           ;#237A: 04 05
        EDGE    5, 6                                           ;#237C: 05 06
        EDGE    6, 7                                           ;#237E: 06 07
        EDGE    7, 0                                           ;#2380: 07 00

SHIP_LETTER_T_FACES:
        ; 1 faces (FACE_NORM + edge-index list)
        FACE_EDGES <0,1,2,3,4,5,6,7>                           ;#2382: 08 00 01 02 03 04 05 ...
        dh      "00000000000000000000000000000000"             ;#238B: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#239B: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#23AB: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#23BB: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#23CB: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#23DB: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "00000000000000000000000000000000"             ;#23EB: 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00 00
        dh      "0000000000"                                   ;#23FB: 00 00 00 00 00

END_POINTER:
        end
