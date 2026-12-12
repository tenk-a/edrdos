# FM-11 Enhanced DR-DOS のビルド

DOS 本体はこのリポジトリの上位 (`drbio` `drdos` `command`) を無改造で
ビルドする。ここにあるのはビルド手順とディスクイメージの組み立てだけ。

fm-7-11-misc (github.com/tenk-a/fm-7-11-misc) の `86/edrdos` に置いて作る。
ツールの入れ方と、全部をまとめて作る手順 (`cmds\all.bat`) は、
fm-7-11-misc の `doc/build.md`。

## ツール
- Windows の PowerShell、git、NASM、MinGW-w64 の g++ (PATH に置く)。
- Open Watcom v2 (`wmake` `wcc` `wasm`) と JWasm: DOS 本体のビルドに使う。
  無ければ fm-7-11-misc の `cmds\setup.bat` が入れ、
  `cmds\env.bat` を呼ぶと PATH に入る。
- fm-7-11-misc の `86/fm11bios` (ステージ 0、BIOS シム、
  EDR-DOS 用のブートセクタ `edrboot.asm`、FMDW.SYS など、mkfm11dos)。
  build.ps1 がその `bld\build.ps1` を呼ぶ。
- ホスト側のツール `mkdwdisk.exe` は fm-7-11-misc の `cmds/` にあるものを使う
  (`tools/mkdwdisk` を作って `tools\init.bat`)。
- ディスクに入れるもの。先に作っておく:
  fm-7-11-misc の `tools/dskimg` (FM-11 用)、
  `machine/fm-11/romsave` (`bld\build_dos.bat`)、
  `86/MS-DOS` のビルド結果 (MS-DOS 4.0 のコマンド、MEMO.TXT、AUTOEXEC.BAT)、
  `86/VZ-Misc` でビルドした VZ Editor (`bin/`) と `86/VZEditor` の
  定義ファイル。`86/kkfep`、`86/infozip` (ZIP、UNZIP) は、あれば入る。

## ビルド
```
cmds\build.bat          このフォルダ (fm11) で
cmds\build.bat -All2d   ほかの 2D のディスクイメージも
```
- `diskimage/` にディスクイメージを作る。シムを変えたときも、
  これを流すだけで新しいシムのイメージになる。
- `-NoBios` でシムを、`-NoKernel` で DOS 本体を作り直さない。
- カーネルは `COMPRESSED=0` (79 KB)。理由は `tec_memo.md`。

## フォルダ
- `cmds/build.bat`、`build.ps1` ビルドとディスクイメージ作り
- `src/` ソース: `memf.asm` (空きメモリを表示する MEMF.COM、測定用)、
  `image/<名前>/` 各イメージ用の CONFIG.SYS や README.TXT の元
- `build/` 途中の作業
- `bin/image/<イメージ名>/` 各ディスクイメージに詰める前のファイル
- `diskimage/` ディスクイメージ。中身は `diskimage/README.md`
- `thirdparty/` ビルドに使う外部のツール (Open Watcom v2、JWasm)
