Enhanced DR-DOS (SvarDOS/edrdos) for the FM-11 (8088), on the BIOS shim of the MS-DOS 4.0 port
LICENSE.HTM  EDR-DOS.   LICENSE  the MS-DOS 4.0 commands (MIT, Microsoft).
2HD boot: A: B: 2HD, C: D: 2D.   2D boot: A: B: 2D, C: D: 2HD.
2D set: the second disk (ed10bas2) has the rest of the commands.
2D: checked only on the emulator Fm11.exe, not on a real FM-11.
CONFIG.SYS  REM FM11=[XT | DOSV | WIDE] [RAW | 437 | SJIS | AX | DOSV] [FM] [EX | BS]
            The first line that starts with "REM FM11=" chooses the configuration (none of XT, DOSV, WIDE: WIDE);
            "REM REM FM11=..." lines are off (remove the first REM to choose one).
            VERSION=4.0: the MS-DOS 4.0 commands check the DOS version.
            COUNTRY=081,437,\COUNTRY.SYS = Japan (date yyyy-mm-dd, 24 hours); COUNTRY=001,437,\COUNTRY.SYS = US
FM11MODE    show / set the text mode:  FM11MODE RAW | 437 | SJIS | AX | DOSV  [FM]  [EX | BS]   (FM = the FM mode)
FMNLS       CHCP 932 (Shift-JIS) and CHCP 437 (DEVICE=FMNLS.SYS in CONFIG.SYS)
the other commands are those of MS-DOS 4.0
