Enhanced DR-DOS (SvarDOS/edrdos) for the FM-11 (8088): DOS/V boot disk with the tools
LICENSE.HTM  EDR-DOS.   LICENSE  the MS-DOS 4.0 commands (MIT, Microsoft).
CONFIG.SYS  the REM FM11= lines choose the configuration (remove the first REM).
            DEVICE=FMDW.SYS: the DriveWire disk E: (put REM before it to drop it).
            DEVICE=FMANSI.SYS: the console with the $FF commands and the PC-98 ESC sequences.
            VERSION=4.0: the MS-DOS 4.0 commands check the DOS version.  COUNTRY=081 (Japan) / 001 (US)
AUTOEXEC    DWTIME sets the date and time from a DriveWire host; DATE and TIME ask only when none answers
FM11MODE    the text mode: FM11MODE [RAW|437|SJIS|AX|DOSV] [FM] [EX|BS]    FMNLS  CHCP 932 (Shift-JIS), CHCP 437
DSKIMG_R DSKIMG_W DSKCPY DSKFMT   disk <-> image file, copy, format (no arguments: the usage)
FORMAT SYS  for the FM-11 disks.   ZIP UNZIP  Info-ZIP Zip 3.0, UnZip 6.0 (ZIP.LIC, UNZIP.LIC: their licenses)
            2D: FORMAT SYS DSKCPY DSKFMT UNZIP are on the third disk (ed10dsk3), no ZIP
KKFEP       kana-kanji input (AUTOEXEC.BAT starts it; F10 = on / off), KKDIC.DIC = its dictionary
            KKFEP.TXT: its license (zlib), KKDIC.TXT: the dictionary's
VZ          VZ Editor: VZIBMJ (DOS/V), VZIBMAX (AX), VZUS (single byte codes), VMAP, ZCOPY. Its LICENSE, README.MD.
            2HD: in VZ\.  2D: the second disk (ed10dsk2) in B:, with KKDIC.DIC.
To make room the 2HD disks leave out VZUS and APPEND COMP DISKCOMP EXE2BIN JOIN NLSFUNC PRINT RECOVER
REPLACE RESTORE SHARE SUBST FC MODE (they are on the base disk).
the other commands are those of MS-DOS 4.0
HARD DISK   DEVICE=FMHD.SYS in CONFIG.SYS (remove its REM) adds it as a drive.
            FMHDFMT 0 formats a new disk: ALL DATA ON IT IS LOST.
            Checked only on the emulator Fm11.exe, not on a real FM-11.
2D DISKS    checked only on the emulator Fm11.exe, not on a real FM-11.
