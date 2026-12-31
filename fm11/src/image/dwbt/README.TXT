Enhanced DR-DOS (SvarDOS/edrdos) for the FM-11 (8088): DriveWire boot disk
LICENSE.HTM  EDR-DOS.   LICENSE  the MS-DOS 4.0 commands (MIT, Microsoft).
C: is the disk image of the DriveWire host (FMDW.SYS, RS-232C USART 0).
FD2 in the REM FM11= line of CONFIG.SYS leaves out the drives of the other FDC.
Host: drivewire-svr -s COMn -b 9600 -0 ed11_hdd.img
ed11_hdd.img (30MB, also a hard disk that boots):
  DOS\   COMMAND.COM, COUNTRY.SYS, the MS-DOS 4.0 commands
  CMDS\  FM11MODE, FORMAT, SYS, DSKIMG_R / DSKIMG_W, DSKCPY, DSKFMT, ZIP, UNZIP
         (Info-ZIP), KKFEP and its full dictionary, the other tools, notes (*.MD)
  VZ\    VZ Editor
  the root: the DOS, README.TXT, LICENSE.TXT (the software and its licenses)
AUTOEXEC    DWTIME gets the date and time from the host,
            then PATH A:\;C:\DOS;C:\CMDS;C:\VZ.
            No host: DATE and TIME ask, and C: cannot be read.
Kana-kanji input: KKFEP C:\CMDS\KKDIC.DIC (F10 = on / off)
FM11MODE    the text mode: FM11MODE [RAW|437|SJIS|AX|DOSV] [FM] [EX|BS]
HARD DISK   DEVICE=FMHD.SYS in CONFIG.SYS (remove its REM) adds it as a drive.
            FMHDFMT 0 formats a new disk: ALL DATA ON IT IS LOST.
            Checked only on the emulator Fm11.exe, not on a real FM-11.
2D DISKS    checked only on the emulator Fm11.exe, not on a real FM-11.
