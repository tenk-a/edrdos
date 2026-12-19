# thirdparty

ビルドに使う外部のツールは Open Watcom v2 (`wmake` `wcc` `wasm`) と
JWasm (v2.21 で作っている)。`cmds\build.bat` は PATH にあるものを使う。

fm-7-11-misc の `cmds\setup.bat` は、無いものをそちらの `thirdparty\` に入れ、
`cmds\env.bat` がそれを PATH に入れる (fm-7-11-misc の `doc/build_msdos.md`)。
