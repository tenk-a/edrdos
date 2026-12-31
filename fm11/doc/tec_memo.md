# FM-11 EDR-DOS: 技術メモ

EDR-DOS 側の作り。ステージ 0、BIOS シム、FMDW.SYS など MS-DOS 4.0 版と共通の
部分と、FM-11 のハードウェアは fm-7-11-misc の `86/fm11bios/doc/tec_memo.md`。

## ディスク
- ディスクの組は MS-DOS 4.0 版 (`MS-DOS/v4.0-FM11`) と同じ
  (fm-7-11-misc の `doc/diskimage.md`)。`fm11\cmds\build.bat` が
  `fm11/diskimage/` に作る。
  - 2HD (1024 バイトセクタ): `ed11base` `ed11xtdv` `ed11wddv` `ed11dwbt`
  - 2D: `ed10base` `ed10bas2` `ed10xtdv` `ed10wddv` `ed10dsk2` `ed10dwbt`
    (`ed10base` `ed10bas2` `ed10dwbt` 以外は `build.bat -All2d` のときだけ)
  - 起動できるハードディスクのイメージ `ed11_hdd.img`
    (`drivewire-svr` にも流用できる)
  (中身は `diskimage/README.md`)
- シムは MS-DOS 版の統合シムをそのまま使う。EDR-DOS のものは、ブートセクタ
  (`86/fm11bios/src/edrboot.asm`) と DOS 本体だけ。ブートセクタはシムの
  INT 13h を BPB の形で読むので、2HD の各形式、2D、ハードディスクの
  どれでも動く。
- ハードディスクは 4 台まで C: からのドライブになる (シムの INT 13h の
  ユニット 80h-83h)。カーネルは変えていない。ドライブの表は見つけた区画の
  数だけ取る。
- フォルダの作りは MS-DOS 版にそろえる (`build.md`)。
  ビルドに使うツール (Open Watcom、JWasm) は `fm11/thirdparty/`。
- CONFIG.SYS に構成を並べる。`REM FM11=` で始まる行が使われ
  (xt: `XT DOSV`、wide: `DOSV DOSV`)、ほかは `REM REM FM11=...`
  (先頭の REM を消すとその構成になる)。`DEVICE=FMDW.SYS`
  (DriveWire のディスク E:) と `DEVICE=FMNLS.SYS` を入れてある。
  base 以外は `DEVICE=FMHD.SYS` (ハードディスク) を REM を付けて書いてある。
  `VERSION=4.0` が無いと、MS-DOS 4.0 のコマンドは「Incorrect DOS version」で
  止まる。
- AUTOEXEC.BAT (xtdv / wddv、dwbt) は MS-DOS 版と同じ
  (`@ECHO OFF`、`DWTIME`、ホストが答えないときだけ `DATE` / `TIME`)。
  base には無い。
- 入っているファイル: EDR のカーネル (IO.SYS)、MSDOS.SYS (中身の無い置き物)、
  COMMAND.COM、COUNTRY.SYS、LICENSE.HTM (EDR-DOS)、
  LICENSE (MS-DOS 4.0 のコマンド、MIT)、MS-DOS 4.0 のコマンド (FORMAT、SYS、
  EDLIN、BACKUP、DISKCOPY を除く)、FM11MODE、FMNLS。
  xtdv / wddv には MS-DOS 版のディスクと同じく FMDW.SYS、DWTIME、FMHD.SYS、
  FMHDFMT、DSKIMG_R/W、DSKCPY、DSKFMT、KKFEP と `VZ\` の VZ Editor も入る。
  2D の 1 枚目には DSKCPY が無い (EDR のファイルで 156KB)。
  FORMAT.EXE と SYS.EXE (IO.SYS = EDR のカーネル、MSDOS.SYS = 置き物、
  COMMAND.COM を写す) は xtdv / wddv にあり、base には無い。

## DOS 本体
- ソースは github.com/SvarDOS/edrdos (JWasm + Open Watcom)。
  ビルドは `fm11\cmds\build.bat`、ツールは `fm11/thirdparty/README.md`。
- `86/fm11bios/src/edrboot.asm` (fm-7-11-misc、シムと一緒) は FAT12 の
  ブートセクタ。MS-DOS 4.0 の MSBOOT.BIN は大きな IO.SYS の一部しか
  読まないので、これを使う。自分を 1800:0000 に写し、ルートの最初の
  エントリ (IO.SYS = KERNEL.SYS) をクラスタの鎖どおり全部 0070:0000
  (= BIO_SEG) に読み、EDR の読み込みの約束 (DL = ユニット、BL も同じ、
  DS:BP = BPB の写し) でそこへ飛ぶ。
  0060 (FreeDOS の約束) に置くと、カーネルの init0 が TEMP_RELOC_SEG = 2000h
  を経て自分を移し (79KB のカーネルを 20000h-33C00h に写す)、
  RAM が 208KB 未満だと最上位の 16KB のシムを壊す。
- カーネルは COMPRESSED=0 (79KB) で作る。COMPRESSED=1 (59KB) も simdos の
  256KB で `dir` まで動くが、必ず TEMP_RELOC_SEG の写し (20000h-2E600h) を
  通るので RAM 208KB 未満では動かず、常駐のメモリも減らない。
- 日本向けの設定は EDR のソースを変えずに、CONFIG.SYS の
  `COUNTRY=081,437,\COUNTRY.SYS` で行う (COUNTRY.SYS 14.6KB は EDR の
  ビルドで作り、ディスクに入れる)。日付は yyyy-mm-dd、時刻は 24 時間。
  `COUNTRY=001,...` は US (mm-dd-yy、年は 4 桁)。
  常駐のメモリは増えない (RAM 256 / 512KB で、あっても無くても空きは
  177 / 433KB)。
- `mem` コマンドは無い (`fm11/src/memf.asm` = MEMF.COM)。
- simdos には 2D のドライブとサブ CPU の MOVE が無く、WIDE / DOSV / XT の
  FM モードは動かない。メモリは `REM FM11=WIDE SERIAL` (シムを `-DSERCON`
  で作ったとき) で測る。IO.SYS MSDOS.SYS COMMAND.COM CONFIG.SYS MEMF.COM の
  起動ディスク (mkfm11dos) を
  `MS-DOS/v4.0-FM11/build/tools/simdos --ram KB --stype 'date\rtime\rmemf\r'`
  で動かす (比べるときは同じディスクを MS-DOS のファイルで)。

## メモリ
simdos `--ram KB`、WIDE SERIAL、MEMF.COM = いちばん大きい空き。

| RAM    | INT 12h | EDR-DOS | MS-DOS 4.0 版 |
|--------|---------|---------|---------------|
| 256 KB | 240 KB  | 177 KB  | 183 KB        |
| 512 KB | 496 KB  | 433 KB  | 437 KB        |

- 差は 4-6KB。
- 統合シムは RAM の最上位 18KB なので、INT 12h = RAM - 18KB
  (広いメモリの構成)。
- 192KB: 空き 113KB (INT 12h 176KB)。208KB: 129KB。
- 128KB では起動しない (1800:0056 で止まる。ブートセクタ自身の 18000h の
  領域と、その FAT / ルートの読み込み先が、1C000h のシムに重なる)。

## 2HD の密度
- 2HD の FDC のサイドのレジスタ FSID ($FD34) の bit 6 が密度
  (1 = MFM、0 = FM)。2HD の起動ディスクはどのトラックも MFM。
  ステージ 0 (fmboot.asm) はいつも MFM で読み、シム (fmbios.asm の `fdcunit`)
  は 128 バイトのセクタだけ FM で読み書きする。
  edrboot.asm はシムの INT 13h で読む。

## 実機のハードウェアの扱い
- FDC、サブ CPU、8259 の扱いは、シムとステージ 0 がブート ROM と
  同じにしている (`86/fm11bios/doc/tec_memo.md`)。edrboot.asm はシムの
  INT 13h で読み、`fm11\cmds\build.bat` が今のシムをイメージに入れる。
