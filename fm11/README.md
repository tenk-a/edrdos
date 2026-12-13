# Enhanced DR-DOS for the FM-11 (8088)

Enhanced DR-DOS (SvarDOS/edrdos) の FM-11 EX/BS (8088) 移植版。  
起動部、IBM PC の ROM BIOS の代わりをする常駐部 (BIOS シム)、
付属のコマンド (FM11MODE、FMNLS、FMDW.SYS など) は MS-DOS 4.0 版と同じもの
(fm-7-11-misc の `86/fm11bios`) で、DOS 本体だけが EDR-DOS。

## ディスクイメージ
`diskimage/` に d77 形式で作る。名前は `ed` + `11` (2HD) / `10` (2D) + 内容。
中身は [diskimage/README.md](diskimage/README.md)。

| 名前                    | 内容                                                              |
|-------------------------|-------------------------------------------------------------------|
| `ed11base` (`ed10base`) | 基本。EDR-DOS と MS-DOS 4.0 のコマンド、モード切り替えツール      |
| `ed11xtdv` (`ed10xtdv`) | ツール入り (VZ Editor、かな漢字変換、ZIP など)。XT + DOS/V で起動 |
| `ed11wddv` (`ed10wddv`) | ツール入り。広いメモリ + DOS/V で起動                             |
| `ed11dwbt` (`ed10dwbt`) | ホストの DriveWire のディスクを C: にして使う起動ディスク         |

2D は `ed10base` と `ed10dwbt` だけ作ってある。
ほかの 2D は `cmds\build.bat -All2d` で作る (`doc/build.md`)。

## 入れ方と使い方
MS-DOS 4.0 版と同じ
(fm-7-11-misc の `86/MS-DOS/v4.0-FM11` の `README.md` と `MANUAL.md`)。
違う所は次のとおり。

- CONFIG.SYS に `COUNTRY=081,437,\COUNTRY.SYS` (日付は年-月-日、24 時間制) と
  `VERSION=4.0` が入っている。`VERSION=4.0` は MS-DOS 4.0 のコマンドのためで、
  外すと "Incorrect DOS version" で止まる。
- `CHCP 932` / `CHCP 437` 以外のコードページは、
  EDR-DOS 自身のメッセージで断られる。
- 基本のディスクに FORMAT、SYS、EDLIN、BACKUP、DISKCOPY は無い。
  ツール入りのディスクには FORMAT と SYS がある。

## ライセンス
EDR-DOS はディスクの `LICENSE.HTM`、MS-DOS 4.0 のコマンドは `LICENSE` (MIT)。

## 関連文書
- ビルド: [doc/build.md](doc/build.md)
- 内部の作り: [doc/tec_memo.md](doc/tec_memo.md)
