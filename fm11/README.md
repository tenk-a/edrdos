# Enhanced DR-DOS for the FM-11 EX/BS

Enhanced DR-DOS (SvarDOS/edrdos) の FM-11 EX/BS 移植版。  
DOS 本体のほかは MS-DOS 4.0 版と同じものを使う
(fm-7-11-misc の `86/fm11bios`)。

## ディスクイメージ
`diskimage/` に d77 形式で作る。`ed11` が 2HD、`ed10` が 2D。
中身は [diskimage/README.md](diskimage/README.md)。

| 名前                  | 内容                                                                             |
|-----------------------|----------------------------------------------------------------------------------|
| `ed11base` `ed10base` | 基本。EDR-DOS と MS-DOS 4.0 のコマンド、モード切り替えツール                     |
| `ed11xtdv`            | ツール入り (VZ Editor、かな漢字変換、ZIP など)。XT + DOS/V で起動                |
| `ed11wddv`            | ツール入り。広いメモリ + DOS/V で起動                                            |
| `ed11_hdd.img`        | 起動できるハードディスク (30MB + 10MB、全部入り)。`drivewire-svr` にも流用できる |
| `ed11dwbt` `ed10dwbt` | ホストの DriveWire のディスクを C: にして使う起動ディスク                        |

2D とハードディスクは、エミュレータ (Fm11.exe) だけで確かめた。

## 入れ方と使い方
MS-DOS 4.0 版と同じ
(fm-7-11-misc の `86/MS-DOS/v4.0-FM11` の `README.md` と `MANUAL.md`)。
違う所は次のとおり。

- CONFIG.SYS の `VERSION=4.0` を外すと、MS-DOS 4.0 のコマンドが
  "Incorrect DOS version" で止まる。
- 基本のディスクに FORMAT、SYS、EDLIN、BACKUP、DISKCOPY は無い。
  ツール入りのディスクには FORMAT と SYS がある。

## ライセンス
EDR-DOS はディスクの `LICENSE.HTM`、MS-DOS 4.0 のコマンドは `LICENSE` (MIT)。

## 関連文書
- ビルド: [doc/build.md](doc/build.md)
- 内部の作り: [doc/tec_memo.md](doc/tec_memo.md)
