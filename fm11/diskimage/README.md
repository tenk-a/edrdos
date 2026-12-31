# diskimage

FM-11 用 Enhanced DR-DOS のディスクイメージ。
`ed11` が 2HD、`ed10` が 2D (名前の読み方は fm-7-11-misc の
`doc/diskimage.md`)。形式は d77。作り方は `../doc/build.md`。

| 名前                                          | 内容                                                                                                                       |
|-----------------------------------------------|----------------------------------------------------------------------------------------------------------------------------|
| `ed11base`                                    | 基本。EDR-DOS と MS-DOS 4.0 のコマンド、FM-11 のモード調整ツール。2HD、1024 バイトセクタ                                   |
| `ed10base` `ed10bas2`                         | `ed11base` の 2D 版 2 枚組。2 枚目は残りのコマンド (起動しない)                                                            |
| `ed11xtdv` `ed11wddv`                         | ツール入り。XT + DOS/V / 広いメモリ + DOS/V で起動。2HD                                                                    |
| `ed10xtdv` `ed10wddv` + `ed10dsk2` `ed10dsk3` | ツール入りの 2D 版 3 枚組。2 枚目 `ed10dsk2` と 3 枚目 `ed10dsk3` (起動しない、両方で共通) は B: に入れる。`-All2d` で作る |
| `ed11dwbt` `ed10dwbt`                         | ホストの DriveWire を C: にして使う起動ディスク (2HD / 2D)                                                                 |
| `ed11_hdd.img`                                | 起動できるハードディスク (M2242B、FAT12 の 30MB と 10MB)。全部入り。`drivewire-svr` にも流用できる                         |
| `ed11hdbt`                                    | `ed11xtdv` に `FMHDFMT.COM` を入れた 2HD。`-Hd` で作る                                                                     |

全部入りの辞書の 2D は MS-DOS 側の `md10kdic.d77` を使う。
2D から起動すると A: B: = 2D、C: D: = 2HD。

2D のイメージとハードディスク (`FMHD.SYS` `FMHDFMT`) は、
エミュレータ (Fm11.exe) だけで確かめた。

## 中身
- 共通: `IO.SYS` (EDR のカーネル)、`MSDOS.SYS`
  (MS-DOS 用のツールが要る中身のない置き物)、`COMMAND.COM`、`COUNTRY.SYS`、
  `LICENSE.HTM` (EDR-DOS)、`LICENSE` (MS-DOS 4.0 のコマンド、MIT)、
  `FM11MODE` `FMNLS`
- CONFIG.SYS: 構成の行をコメントで並べたもの。
  `COUNTRY=081,437,\COUNTRY.SYS` (日付は年-月-日)、
  `VERSION=4.0` (MS-DOS 4.0 のコマンドが版を調べるため)、`DEVICE=FMNLS.SYS`。
  xtdv / wddv は `DEVICE=FMDW.SYS` も。
  base 以外は `DEVICE=FMHD.SYS` を REM を付けて書いてある
- base: MS-DOS 4.0 のコマンド (FORMAT、SYS、EDLIN、BACKUP、DISKCOPY は無い)。
  AUTOEXEC.BAT は無い。2D 版の 1 枚目は ASSIGN CHKDSK DEBUG FIND LABEL MEM MODE
  MORE SORT TREE、残りは 2 枚目
- xtdv / wddv: base に `FMDW.SYS` `DWTIME` `AUTOEXEC.BAT` (MS-DOS 版と同じ)、
  `FMHD.SYS` `FMHDFMT`、`DSKIMG_R/W` `DSKCPY` `DSKFMT` `FORMAT` `SYS`、
  Info-ZIP の `ZIP` `UNZIP` と許諾 `ZIP.LIC` `UNZIP.LIC`
  (`86/infozip` がビルドしてあるとき)、`KKFEP.COM` `KKFEP.SYS`、
  許諾 `KKFEP.TXT` (zlib) と `KKDIC.TXT`、辞書 `KKDIC.DIC` (96KB 版)、
  `VZ\` (VZ Editor)。2D 版の 1 枚目は OS、FM11MODE、FMNLS、FMDW.SYS、
  FMANSI.SYS、DWTIME、FMHD.SYS、FMHDFMT、DSKIMG_R/W、KKFEP.COM、
  KKFEP.TXT (容量の都合でほかのコマンドは無い)。
  2 枚目 `ed10dsk2` は VZ 一式と辞書 64KB 版。
  3 枚目 `ed10dsk3` は FORMAT、SYS、DSKCPY、DSKFMT、
  UNZIP と `UNZIP.LIC` (ZIP は入らない)
- ed11xtdv / ed11wddv は Info-ZIP を入れるために VZUS と APPEND COMP DISKCOMP
  EXE2BIN JOIN NLSFUNC PRINT RECOVER REPLACE RESTORE SHARE SUBST FC MODE を
  抜く
- dwbt: OS、FM11MODE、FMNLS、FMDW.SYS、DWTIME、FMHD.SYS、FMHDFMT、
  CONFIG.SYS (`REM FM11=XT DOSV FD2`)、AUTOEXEC.BAT、README.TXT、ライセンス
- ed11_hdd.img: 次のフォルダに分けて入れる
  (dwbt の AUTOEXEC.BAT は PATH A:\;C:\DOS;C:\CMDS;C:\VZ)
  - ルート: OS、CONFIG.SYS、AUTOEXEC.BAT、README.TXT、
    LICENSE.TXT (入っているソフトの名前とライセンスの一覧、
    それぞれのライセンス文。Shift-JIS)
  - `DOS\`: COMMAND.COM、COUNTRY.SYS、MS-DOS 4.0 のコマンド
  - `CMDS\`: FM11MODE FMNLS FMDW.SYS FMANSI.SYS DWTIME FMHD.SYS FMHDFMT、
    DSKIMG 一式と FORMAT SYS、ZIP UNZIP (Info-ZIP)、
    SAVESUB SAVEBIOS RS232T FMC、cons の見本、
    KKFEP と 96KB 版と全部入りの辞書、そのライセンス文
    (`ZIP.LIC` `UNZIP.LIC` `KKFEP.TXT` `KKDIC.TXT`)、
    説明 (`FM11BIOS.MD` `DSKIMG.MD` `ROMSAVE.MD` `KKFEP.MD` `INFOZIP.MD`。
    Shift-JIS)
  - `VZ\`: VZ Editor (その `LICENSE` も)、`MEMO.TXT`
