<!--
SPDX-FileCopyrightText: 2018-2021 Jean Pierre Cimalando
SPDX-FileCopyrightText: 2026 Yuma Kakei <yumasansansan@gmail.com>
SPDX-License-Identifier: BSL-1.0 AND GPL-3.0-or-later

このファイルは README.md の日本語版です．README.md は ADLplug から来たファイルを ADLplug-Next のために改めたものです．ADLplug は README.md に独自の表示を付けておらず，README.md は ADLplug のライセンスである Boost Software License 1.0（LICENSES/BSL-1.0.txt）の下にありました．SPDX の行は，著作権者とライセンスを REUSE 仕様の機械可読な形式で示しています．ADLplug の部分は Boost Software License 1.0 の下に，ADLplug-Next による変更は GNU General Public License バージョン 3 またはそれ以降のバージョン（LICENSES/GPL-3.0-or-later.txt）の下にあります．
-->

# ADLplug-Next
1980〜90 年代を彩った YAMAHA の FM 音源チップを再現する，シンセサイザプラグインです．VST3，LV2，AU，AAX の各形式に対応しており，スタンドアロンでも動作します．

[English](README.md) | 日本語

![screenshot](docs/screen.png)

## 紹介

ADLplug-Next と OPNplug-Next は，音源チップ [OPL3](https://ja.wikipedia.org/wiki/YMF262) と [OPN2](https://ja.wikipedia.org/wiki/YM2612) を再現する FM シンセサイザプラグインです．Jean Pierre Cimalando 氏が開発した [ADLplug](https://github.com/jpcima/ADLplug) をもとに，改良を加えたものです．  
チップのエミュレーションと，MIDI からチップを鳴らす処理（ドライバ）は，[libADLMIDI](https://github.com/Wohlstand/libADLMIDI) と [libOPNMIDI](https://github.com/Wohlstand/libOPNMIDI) によるものです．

- [x] ソフトウェアで再現した YMF262／YM2612 チップを，複数同時に制御
- [x] 忠実度の高いエミュレーション（忠実度が高く処理の軽いものから，忠実度がきわめて高い代わりに処理の重いものまで選べます）
- [x] 旋律楽器と打楽器の合成
- [x] チップを増やすことで拡張できる同時発音数
- [x] 新しい音にチップのチャンネルを割り当てる方法の選択（すべてのチャンネルが使われているときに，どの音が譲るかが決まります）
- [x] 同梱の音色コレクション
- [x] パラメータの動的な変更とオートメーションへの対応
- [x] MIDI 規格の厳密な実装
- [x] General MIDI 互換のマルチチャンネル動作
- [x] GM・GS・XG へのリセットとマスターボリュームの設定を行う，システムエクスクルーシブ（特定の機種向けの MIDI メッセージ）への対応
- [x] MIDI ファイル全体を，そのまま合成できる機能

ADLplug-Next: Yuma Kakei（GitHub アカウント: [yumakakei](https://github.com/yumakakei)）  
アップストリーム（もとになったソフト）の ADLplug: 作者 [Jean Pierre Cimalando](https://github.com/jpcima)，貢献者 [Olivier Humbert](https://github.com/trebmuh)，[Christopher Arndt](https://github.com/SpotlightKid)，[Bruce Sutherland](https://github.com/bsutherland)，[David Runge](https://github.com/dvzrv)，[Jérémy Frey](https://github.com/jfrey-xx)

新しい音へのチャンネルの割り当て方を選ぶ機能は，[Vitaly Novichkov（Wohlstand）氏](https://github.com/Wohlstand) が手がけた ADLplug のフォークから取り込んだものです．libADLMIDI と libOPNMIDI も，同氏が開発したライブラリです．

## 開発版ビルド

[![CI](https://github.com/yumakakei/ADLplug-Next/actions/workflows/ci.yml/badge.svg)](https://github.com/yumakakei/ADLplug-Next/actions/workflows/ci.yml)

リポジトリへの push とプルリクエストは，すべて GitHub Actions（GitHub 上で自動的にビルドやテストを行うしくみ）で，Windows，Linux，macOS のそれぞれで，Debug と Release の両方がビルドされます．x86-64（Intel・AMD の 64 ビット CPU）向けのビルドは AVX2 に対応した CPU 用，macOS 向けのビルドは Apple Silicon（M1 以降）用です．

`main` ブランチへの push では，さらに Release ビルドのパッケージ化，AVX-512 に対応した x86-64 CPU 向けの Release ビルド，Windows 向けと macOS 向けのインストーラーの作成，rpm パッケージのビルド，一部のエミュレータコア（音源チップを再現するプログラム）を除いたビルドも行います．すべてのジョブが成功すると，[Nightly](https://github.com/yumakakei/ADLplug-Next/releases/tag/nightly) プレリリース（正式リリース前の最新の開発版）が新しいものに置き換わります．Nightly には，インストーラーと，各システム向けのアーカイブと，Ubuntu 向け，RHEL・AlmaLinux・openSUSE 向けのパッケージが含まれます（[インストール方法](#インストール方法) を参照）．

最初の正式リリースは 2.2.0 になる予定で，それまでは 2.1.N というバージョンを付けています．N は，1.99.N という番号を付けていた最後のビルド（1.99.99）から数えた `main` ブランチのコミット数で，255 を超えると 2.3.N，2.5.N…と続きます．プラグインには，`2.1.N+YYYYMMDD.HHMM.git<hash>` のように，コミットの日時（UTC）とハッシュもあわせて表示されます．マイナーバージョン（真ん中の数）が奇数のものは，開発版を表します．最初のリリースを 2.0.0 にしないのは，LV2 のホスト（プラグインを読み込むソフト）が，マイナーバージョンが 0 のプラグインを実験的なものとして扱うためです．

## インストール方法

[Nightly](https://github.com/yumakakei/ADLplug-Next/releases/tag/nightly) プレリリースのインストーラーとアーカイブファイル（zip，tar.xz など）には，どれも ADLplug-Next と OPNplug-Next の両方のプラグインが入っています．x86-64 向けのビルドは，どれも AVX2（x86-64-v3）に対応した CPU を必要とします．Intel は Haswell（2013 年）以降，AMD は Zen（2017 年）以降の CPU が対応しており，2026 年の時点で，ここ 10 年ほどの CPU であればおおむね動作します．名前に `avx512`，`amd64v4`，`x86_64_v4` を含むビルドは，さらに AVX-512（x86-64-v4）に対応した CPU 向けで，その 512 ビットの幅をすべて使います．AVX-512 に対応しているのは，Intel の Core プロセッサでは Ice Lake，Tiger Lake，Rocket Lake（2019〜2021 年），Intel のサーバー向けプロセッサでは Skylake-SP（2017 年）以降の多く，AMD では Zen 4（2022 年）以降です．ただし，Intel の Core プロセッサでも，Alder Lake（2021 年）から Arrow Lake までは対応していません．AVX-512 に対応していない CPU をお使いの場合や，対応しているかどうか分からない場合は，アーカイブやパッケージは，名前に `avx2`，`amd64v3`，`x86_64_v3` を含むものを使ってください．Windows 向けのインストーラーは，どちらのビルドを入れるかを自動で選びます．ビルドが必要とする命令に対応していない CPU では，DAW などのホスト（プラグインを読み込むソフト）が，プラグインをスキャンする時点でクラッシュしてしまいます．

- Windows 11 以降（x86-64）では，インストーラー（`*-windows-x86_64-setup.exe`）を実行し，入れるプラグインと形式を選んでください．プラグインは `C:\Program Files\Common Files` の下の，ホストが探すフォルダに，スタンドアロンのプログラムは `C:\Program Files\ADLplug-Next` に入り，スタートメニューの「Yuma Kakei」フォルダにショートカットができます．インストーラーは，CPU が AVX-512 に対応していれば AVX-512 向けの，そうでなければ AVX2 向けのビルドを入れ，手で置かれたプラグインのコピーを削除します．プラグインとプログラムが必要とする x64 用の [Microsoft Visual C++ 再頒布可能パッケージ](https://learn.microsoft.com/ja-jp/cpp/windows/latest-supported-vc-redist) も，入っていないか古い場合は入れます．取り除くときは，「設定」の「インストールされているアプリ」から行ってください．zip アーカイブを使う場合は，展開して Microsoft Visual C++ 再頒布可能パッケージを自分で入れ，プラグイン（名前が `.vst3` などで終わるフォルダ）を，フォルダごと次の場所にコピーしてください．
  - `.vst3`: `C:\Program Files\Common Files\VST3`
  - `.lv2`: `C:\Program Files\Common Files\LV2` または `%APPDATA%\LV2`
  - `.aaxplugin`: `C:\Program Files\Common Files\Avid\Audio\Plug-Ins`
- macOS 26 以降（Apple Silicon）では，インストーラー（`*-macos-arm64.pkg`）を開いてください．配布しているファイルは Apple の公証（notarization，Apple によるマルウェアの確認）を受けていないため，最初は macOS に開くのを止められます．そのときは，「システム設定」の「プライバシーとセキュリティ」で「このまま開く」を選んでください．プラグインは `/Library/Audio/Plug-Ins` と `/Library/Application Support/Avid/Audio/Plug-Ins` に，スタンドアロンのプログラムは `/Applications` に，この Mac のすべてのユーザーが使えるように入り，手で置かれたコピーは削除されます．入れるものは「カスタマイズ」ボタンで選べます．zip アーカイブを使う場合は，展開したファイルも同じ理由で macOS に読み込みを止められることがあるので，ターミナルで `xattr -dr com.apple.quarantine <展開したフォルダ>` を実行して，ダウンロードしたときに付いた検疫の属性（インターネットから入手したことを示す印）を取り除き，プラグインを次の場所にコピーしてください．
  - `.vst3`: `~/Library/Audio/Plug-Ins/VST3`
  - `.component`（AU）: `~/Library/Audio/Plug-Ins/Components`
  - `.lv2`: `~/Library/Audio/Plug-Ins/LV2`
  - `.aaxplugin`: `/Library/Application Support/Avid/Audio/Plug-Ins`
- Ubuntu 26.04 以降では，deb パッケージをインストールしてください（例: `sudo apt install ./adlplug-next_*_amd64v3.deb`．AVX-512 向けは `amd64v4`）．
- RHEL 10 以降，AlmaLinux 10 以降，openSUSE では，rpm パッケージをインストールしてください（例: `sudo dnf install ./adlplug-next-*.x86_64_v3.rpm` または `sudo zypper install ./adlplug-next-*.x86_64_v3.rpm`．AVX-512 向けは `x86_64_v4`）．
- その他の Linux（x86-64）では，tar.xz アーカイブを展開し，`.vst3` のフォルダを `~/.vst3` に，`.lv2` のフォルダを `~/.lv2` にコピーしてください．

Linux では，画面の表示に X11 を使います．Wayland の環境でも，Xwayland を通して表示されます．AAX プラグインには PACE 社の署名がないため，Pro Tools Developer でしか読み込むことができません．各インストーラー，アーカイブ，パッケージには，プラグインのライセンスの文書のほか，音色バンク（音色をまとめたデータ）の利用条件を記した `<プラグイン名>-banks.txt`（`ADLplug-Next-banks.txt` など）も入っています．

## ADLplug からの移行

ADLplug-Next と OPNplug-Next は，ADLplug や OPNplug とは別のプラグインです．名前・メーカー名・識別子がそれぞれ異なるので，両方を同時にインストールしておくことができます．
- VST3 プラグインは，ADLplug と OPNplug の VST2・VST3 プラグインとの互換性を保っています．この互換性に対応した DAW などのホストでは，ADLplug や OPNplug を使っていたプロジェクトを，ADLplug-Next や OPNplug-Next でそのまま開くことができます．
- AU（Logic Pro など）と LV2 のホストでは，それぞれ別のプラグインとして扱われます．
- ADLplug-Next や OPNplug-Next の設定がまだない場合は，ADLplug や OPNplug の設定（キーボード配列と，最後に使った音色のディレクトリ）を引き継ぎます．設定は ADLplug-Next／OPNplug-Next の側に保存されるので，ADLplug や OPNplug の設定が書き換えられることはありません．

## リンク集

- [リリース](https://github.com/yumakakei/ADLplug-Next/releases): ADLplug-Next と OPNplug-Next のビルドの配布ページです．[Nightly](https://github.com/yumakakei/ADLplug-Next/releases/tag/nightly) プレリリースも，ここから入手できます．
- [ユーザーガイド](docs/manual/ja/manual.md)（[英語](docs/manual/en/manual.md)）: ADLplug-Next と OPNplug-Next の使い方を説明しています．
- [Issues](https://github.com/yumakakei/ADLplug-Next/issues): 不具合の報告や，改善の提案を受け付けています．
- [貢献の手引き](CONTRIBUTING.ja.md) と [行動規範](CODE_OF_CONDUCT.ja.md): 不具合の報告やプルリクエストについて，このプロジェクトがお願いしていることと，参加するすべての人に守っていただくことです．
- バンクエディタ（音色バンクを作ったり編集したりするソフト）: ADLplug-Next 向けの [OPL3 Bank Editor](https://github.com/Wohlstand/OPL3BankEditor) と，OPNplug-Next 向けの [OPN2 Bank Editor](https://github.com/Wohlstand/OPN2BankEditor)
- アップストリーム（ADLplug-Next のもとになったソフトや，土台にしているライブラリ）:
  - [ADLplug](https://github.com/jpcima/ADLplug): ADLplug-Next のもとになったプラグインです．ユーザーマニュアル（[英語](http://jpcima.sdf1.org/software/documentation/ADLplug/manual/en/manual.html)・[フランス語](http://jpcima.sdf1.org/software/documentation/ADLplug/manual/fr/manual.html)）は ADLplug 1.0 向けに書かれたものです．インストール方法とエミュレータの一覧は古くなっていて，ADLplug-Next で加わった機能も載っていません．
  - [libADLMIDI](https://github.com/Wohlstand/libADLMIDI) と [libOPNMIDI](https://github.com/Wohlstand/libOPNMIDI): チップのエミュレーションとドライバを担うライブラリです．

## FM 音源コアの特徴

エミュレータコア（以下，コア）は，音源チップの動作をソフトウェアで再現するプログラムです．同じチップでも，コアによって音の正確さや処理の重さが異なります．コアは，プラグインのエミュレータメニューで切り替えることができます．

ADLplug-Next は，libADLMIDI と libOPNMIDI が提供するすべてのエミュレータコアに加えて，独自のコアを 1 つビルドします．動作に欠かせないもの以外は，どのコアもビルドオプションで除くことができます（[ビルド方法](#ビルド方法) を参照）．表のコアの名前は，プラグインのエミュレータメニューに表示されるものです．備考は，ライブラリやコアのドキュメントに書かれている説明をもとにしています．

表の*速度*は，Intel Core i7-1360P で 1 つのチップに 9 音を 44.1 kHz で鳴らしたとき，リアルタイムの何倍の速さで処理できたかを表します（`-O3` でビルドしたもの）．たとえば 100× なら，1 秒分の音を 0.01 秒で作ることができます．1 つのインスタンス（DAW に読み込んだプラグイン 1 つ）は，デフォルトで 2 つのチップを動かします．*フルパンニング*に対応したコアでは，音を左右の好きな位置に置くことができますが，対応していないコアでは，左・中央・右のいずれかにしか置けません．OPL2 はモノラルなので，左右の区別がありません．

x86-64 向けのビルドでは，ADLplug-Next OPL3 は処理の大部分を，アセンブリ（CPU の命令をそのまま書いたもの）で書いた版で行います．AVX-512 に対応した CPU では，AVX2 向けのビルドでも AVX-512 向けの版を使い，それ以外の CPU では AVX2 向けの版を使います．表の速度は，AVX2 向けの版で測ったものです．Apple Silicon 向けのビルドでは，同じ処理を C++ で書いた版で行います．この版を i7-1360P 向けにビルドして測ると，107× でした．

低レベル（LLE）のコアは，チップの内部を撮影した写真（ダイ写真）から読み取った回路を，そのまま再現します．最も忠実ですが，処理がとても重く，ほとんどのコンピュータではリアルタイムで演奏できません．DAW で音声ファイルに書き出す（レンダリングする）ときに使ってください．

**ADLplug-Next**

| コア | チップ | 備考 | 速度 | フルパンニング | ビルドオプション |
|------|--------|------|-----:|----------------|------------------|
| DOSBox 0.74-r4111 OPL3（デフォルト） | OPL3（YMF262） | 正確で高速（libADLMIDI の説明） | 346× | あり | `USE_DOSBOX_EMULATOR`，必須 |
| Nuked OPL3 (v 1.8) | OPL3（YMF262） | 非常に正確だが，より多くの CPU パワーを要する（libADLMIDI の説明） | 57× | あり | `USE_NUKED_EMULATOR` |
| Nuked OPL3 Fast (by tgies) | OPL3（YMF262） | Nuked OPL3 を高速化した派生版（フォーク）で，出力はビット単位で同一．Nuked OPL3 1.7.4 の代わりに入っている | 73× | あり | `USE_NUKED_EMULATOR` |
| YMFM OPL3 | OPL3（YMF262） | ビット単位の正確さより，耳で区別できないことを，妥当な速度で目指す（ymfm の説明） | 101× | なし | `USE_YMFM_EMULATOR` |
| Opal OPL3 | OPL3（YMF262） | 不正確（libADLMIDI の説明）．Reality Adlib Tracker の曲のために書かれ，パーカッションモードがない | 109× | あり | `USE_OPAL_EMULATOR` |
| Java 1.0.6 OPL3 | OPL3（YMF262） | 部分的に正確（libADLMIDI の説明） | 76× | あり | `USE_JAVA_EMULATOR` |
| YMF262-LLE OPL3 | OPL3（YMF262） | 低レベル．一般的な CPU には重すぎる（libADLMIDI の説明） | 1.7× | なし | `USE_NUKED_OPL3_LLE_EMULATOR` |
| ADLplug-Next OPL3 | OPL3（YMF262） | ADLplug-Next 独自のコア．YMF262-LLE と 1 サンプルずつ同じ音を，リアルタイムに間に合う速さで作る | 176× | あり | `USE_ADLPLUG_OPL3_EMULATOR` |
| DOSBox 0.74-r4111 OPL2 | OPL2（YM3812） | DOSBox のコアを OPL2 として動かしたもの | 515× | モノラル | `USE_DOSBOX_EMULATOR` |
| MAME OPL2 | OPL2（YM3812） | MAME の YM3812 コア | 214× | モノラル | `USE_MAME_EMULATOR` |
| YMFM OPL2 | OPL2（YM3812） | YMFM OPL3 と同様 | 184× | モノラル | `USE_YMFM_EMULATOR` |
| Nuked OPL2 Lite | OPL2（YM3812） | Nuke.YKT 氏によるもの，バージョン 0.9 beta | 88× | モノラル | `USE_NUKED_EMULATOR` |
| YM3812-LLE OPL2 | OPL2（YM3812） | YMF262-LLE と同様 | 3.5× | モノラル | `USE_NUKED_OPL2_LLE_EMULATOR` |
| ESFMu | ESFM（ESS） | ESS 社の，OPL3 を拡張した互換チップを，Nuked OPL3 をもとに再現したもの．libADLMIDI では OPL3 として鳴らす | 9.7× | あり | `USE_ESFMU_EMULATOR` |
| Nuked CQM | CQM（Creative） | Creative 社による OPL3 の互換チップ．Nuke.YKT 氏によるもの，バージョン 0.9 beta | 22× | なし | `USE_NUKED_EMULATOR` |

**OPNplug-Next**

| コア | チップ | 備考 | 速度 | フルパンニング | ビルドオプション |
|------|--------|------|-----:|----------------|------------------|
| MAME YM2612（デフォルト） | OPN2（YM2612） | 正確で，遅いデバイスでも高速（libOPNMIDI の説明） | 247× | あり | `USE_MAME_EMULATOR`，必須 |
| Nuked OPN2 (2612) | OPN2（YM2612） | 非常に正確だが，非常に高性能な CPU を要する（libOPNMIDI の説明） | 21× | あり | `USE_NUKED_EMULATOR` |
| Nuked OPN2 (3438) | OPN2C（YM3438） | 同じコアを YM3438 として動かしたもの | 21× | あり | `USE_NUKED_EMULATOR` |
| GENS/GS II OPN2 | OPN2（YM2612） | 最も高速だが，非常に古く不正確（libOPNMIDI の説明） | 321× | あり | `USE_GENS_EMULATOR` |
| YMFM OPN2 | OPN2（YM2612） | YMFM OPL3 と同様 | 107× | あり | `USE_YMFM_EMULATOR` |
| YM2612-LLE OPN2 | OPN2（YM2612） | 低レベル．非常に正確だが，遅いマシンではレンダリングにしか使えないほど重い（libOPNMIDI の説明） | 1.4× | なし | `USE_NUKED_OPN2_LLE_EMULATOR` |
| YM3438-LLE OPN2 | OPN2C（YM3438） | YM2612-LLE と同様 | 2.3× | なし | `USE_NUKED_OPN2_LLE_EMULATOR` |
| YMF276-LLE OPN2 | OPN2L（YMF276） | YM2612-LLE と同様 | 2.0× | なし | `USE_NUKED_OPN2_LLE_EMULATOR` |
| MAME YM2608 | OPNA（YM2608） | 正確で，遅いデバイスでも高速（libOPNMIDI の説明） | 175× | あり | `USE_MAME_2608_EMULATOR` |
| Neko Project II Kai OPNA | OPNA（YM2608） | 部分的に正確で，遅いデバイスで高速（libOPNMIDI の説明）．SSG-EG は libOPNMIDI による実験的な追加 | 325× | あり | `USE_NP2_EMULATOR` |
| YMFM OPNA | OPNA（YM2608） | YMFM OPL3 と同様 | 66× | なし | `USE_YMFM_EMULATOR` |
| YM2608-LLE OPNA | OPNA（YM2608） | YM2612-LLE と同様 | 0.3× | なし | `USE_NUKED_OPNA_LLE_EMULATOR` |

### チップのレートとホストのレート

音源チップは，それぞれ固有のレート（1 秒あたりのサンプル数）で動きます．OPL3 は 49716，OPN2 は 53267，OPNA は 55466 です．一方，ホスト（DAW など）は 44100 や 48000 といった独自のレートで音を求めるので，どこかでレートを変換する必要があります．

2 つのレートに公約数がある場合，ADLplug-Next はチップが作ったサンプルをそのまま受け取り，そのレートの組み合わせのために作ったフィルタで変換します．いちばん高い 1 オクターブの音が失われることも，折り返し雑音（エイリアシング）が聞こえる帯域に混ざることもありません．OPL3 では，ホストが求めるどのレートでも，この方法で変換します．

公約数がない場合，このようなフィルタには数百万個の数値が必要になります．53267 は素数なので，どのホストのレートとも公約数を持ちません．この場合は，以前と同じく，libADLMIDI・libOPNMIDI の中の直線補間で変換します．今のところ，OPN2 と OPNA はこの方法で変換しています．

変換の設定は，エミュレータメニューの「Resampling...」から変更できます．プラグイン内蔵のフィルタで変換するか，以前と同じくライブラリの直線補間で変換するかを選べるほか，フィルタの作り方も細かく指定できます．fast，good（デフォルト），best，extreme の各設定はあくまで出発点で，阻止域をどこまで下げるかから，フィルタに持たせる係数の数まで，その中の数値はすべて手で変更できます．プラグインは，どの値にも上限を設けていません．作れないフィルタを指定した場合は，その理由が表示され，代わりにライブラリの補間で音が鳴ります．「Max taps」を上げると，OPN2 と OPNA でもフィルタを作ることができますが，そのぶん数十 MB のメモリを使います．実際の使用量は，設定を適用したあとにウィンドウに表示されます．

変換の設定は，プロジェクトと一緒に保存されます．変更するたびにフィルタを作り直す必要があり，少し時間がかかるので，オートメーションの対象にはしていません．

## ビルド方法

ここからは，ソースコードからプラグインをビルドする方法を説明します．配布されているプラグインを使うだけであれば，[インストール方法](#インストール方法) を参照してください．

ADLplug-Next は，Windows 11 以降（AVX2 に対応した x86-64），Ubuntu 26.04 以降（AVX2 に対応した x86-64），macOS 26 以降（Apple Silicon，M1 以降）に対応しています．Linux では，JUCE（プラグインの開発に使っているフレームワーク）に Wayland 用のバックエンドがないため，X11 上で動作します（Wayland のセッションでは Xwayland を使います）．

次の依存関係（ビルドに必要なソフトウェア）をインストールしてください．
- CMake 3.29 以降と Ninja
- LLVM 22 または 23．具体的には，Clang，LLD，`llvm-ar`，`llvm-ranlib`，Windows ではさらに `llvm-rc` が必要です．プロファイルに基づく最適化（PGO）を行うには，`llvm-profdata` と compiler-rt のプロファイル用ランタイム（`libclang-rt-<version>-dev`）も必要です．これらはすべて同じバージョンでなければならず，configure の時点で確認されます．それ以外のバージョンの LLVM や，GCC，GNU binutils，MSVC の cl.exe や link.exe などでのビルドには対応していません．なお，CI（GitHub Actions による自動ビルド）では LLVM 23 を使っているので，LLVM 23 を推奨します．
- Windows では，MSVC のライブラリと Windows SDK が必要です．どちらも Visual Studio（「C++ によるデスクトップ開発」）に含まれているので，Visual Studio をインストールしてください．Visual Studio 2026 を推奨します．
- Linux では，libstdc++ のヘッダと，ALSA，FreeType，Fontconfig，X11 の `-dev` パッケージが必要です．libstdc++ はシステムの C++ 標準ライブラリで，プラグインもこれを使います．ヘッダは，ライブラリ本体と同じバージョンの GCC のものを入れてください．Ubuntu 26.04 では，`libstdc++-16-dev libasound2-dev libfontconfig1-dev libfreetype-dev libx11-dev libxcomposite-dev libxcursor-dev libxext-dev libxi-dev libxinerama-dev libxrandr-dev libxrender-dev` をインストールしてください．Ubuntu 26.04 の libstdc++ は GCC 16 のものですが，`libstdc++-16-dev` は入っていないことがあります．それより新しい Ubuntu では，`dpkg-query -W -f '${source:Package}\n' libstdc++6` で GCC のバージョンを確かめられます（26.04 では `gcc-16` と表示されます）．
- macOS では，Xcode（SDK を使うため）と，LLVM の Clang と LLD（Xcode に付属する Apple のものではなく，LLVM のもの）が必要です．プラグインは macOS に入っている libc++ を使うので，LLVM に付属する libc++ のヘッダではなく，SDK の libc++ のヘッダでコンパイルしてください．CI での設定方法は，`ci/setup.sh` を参照してください．

### コンパイル

以下のコマンドを実行すると，ADLplug-Next がビルドされます．

```
git clone --recursive https://github.com/yumakakei/ADLplug-Next.git
cd ADLplug-Next
cmake --preset adl-release     # OPNplug-Next をビルドする場合は opn-release を指定してください．*-relwithdebinfo，*-debug はデバッグ向けです．
cmake --build --preset adl-release     # 上と同様です．
```

`CMakePresets.json` のプリセット（あらかじめ用意されたビルドの設定）は，Windows，Linux，macOS のどれでも使えます．プリセットでは，Clang や LLD（`CMAKE_LINKER_TYPE=LLD`）といった LLVM のツールチェーンと，Ninja を指定しています．バージョンは固定していませんが，LLVM 23 を推奨します．また，以下のオプションを同じコマンドラインで渡すと，ビルドの設定を変えることができます（例: `cmake --preset adl-release -DADLplug_GREYZONE_BANKS=ON`）．

プリセットを使わずに configure すると，エラーになります．プリセットには，ADLplug-Next のビルドとテストで使っているコンパイラ，リンカ，ジェネレータ，各種の設定がまとめられており，手で組み立てた設定では，気づかないうちにそれと食い違ってしまうためです．プリセットの一覧は，`cmake --list-presets` で表示できます．どうしても別の設定が必要な場合は，`CMakeUserPresets.json` に独自のプリセットを作り，既存のプリセットを継承してください．

configure の際には，`patches/` にあるパッチがサブモジュールに適用されます．これらのパッチは，同梱しているライブラリや JUCE で見つかった不具合を，ADLplug-Next の側で修正するものです．不具合はそれぞれ元のプロジェクトにも報告しており，元のプロジェクトで修正されたものから順にパッチを削除しています．なお，パッチを適用するとサブモジュールの中身が変わるため，`git status` には変更として表示されます．

ADLplug-Next と OPNplug-Next のどちらをビルドするかは，オプション `ADLplug_CHIP` で切り替えます．
- OPL3 版（ADLplug-Next）をビルドするときは，`ADLplug_CHIP` を `OPL3` に設定します．
- OPN2 版（OPNplug-Next）をビルドするときは，`ADLplug_CHIP` を `OPN2` に設定します．

| ビルドオプション                   | デフォルト                               | 説明                                                             |
| ------------------------------- | -------------------------------------- | ---------------------------------------------------------------- |
| -DADLplug_VST3=ON/OFF           | ON                                     | VST3 プラグインをビルドする                                          |
| -DADLplug_LV2=ON/OFF            | ON                                     | LV2 プラグインをビルドする                                           |
| -DADLplug_AU=ON/OFF             | ON（macOS），OFF（その他）                | AU プラグインをビルドする（Logic Pro 向け，macOS のみ対応）            |
| -DADLplug_AAX=ON/OFF            | ON（Windows，macOS），OFF（その他）       | AAX プラグインをビルドする（Pro Tools で読み込むには PACE 社による署名が必要です） |
| -DADLplug_Standalone=ON/OFF     | ON                                     | スタンドアロンのプログラムをビルドする                                       |
| -DADLplug_ASIO=ON/OFF           | ON（Windows），OFF（その他）              | スタンドアロンプログラムで ASIO を有効にする（Windows のみ対応）         |
| -DADLplug_CHIP=OPL3/OPN2        | OPL3（opn-* プリセットを指定すると，OPN2 に設定されます） | ADLplug-Next（OPL3）をビルドするか，OPNplug-Next（OPN2）をビルドするかを切り替える |
| -DADLplug_GREYZONE_BANKS=ON/OFF | OFF                                    | グレーゾーンのバンクを含める（後述） |
| -DADLplug_ARCH=avx2/avx512/apple-m1/native | x86-64 では avx2，Apple Silicon では apple-m1 | 命令セット（avx2 は AVX2 に対応した x86-64 CPU 向けで，このプロジェクトがビルドする最低ラインです．avx512 は AVX-512 に対応した x86-64 CPU 向けで，その 512 ビットの幅をすべて使います．apple-m1 は Apple M1 以降向けです．native はビルドしたマシンの CPU 専用で，その CPU が AVX-512 に対応していれば，同じく 512 ビットの幅をすべて使います） |
| -DADLplug_PGO=ON/OFF            | ON                                     | Release ビルドで，プロファイルに基づく最適化（PGO）を行う（後述） |
| -DADLplug_SANITIZERS=<list>     | 空                                     | サニタイザ付きでビルドする（address・undefined・vptr・thread・memory・realtime をカンマ区切りで指定，後述） |
| -DADLplug_MSAN_LIBRARIES=<dir>  | 空                                     | memory サニタイザが必要とするライブラリの置き場所（`ci/msan-libraries.sh` がビルドします，後述） |
| -DADLplug_COVERAGE=ON/OFF       | OFF                                    | ADLplug-Next のコードのうち，テストと fuzz のコーパスが届く範囲を数える（`ci/coverage.sh`） |
| -DADLplug_ASSERTIONS=ON/OFF     | OFF                                    | ビルドの種類（Debug・Release など）にかかわらず，アサーション（内部の整合性のチェック）を有効にする |
| -DADLplug_WERROR=ON/OFF         | OFF（プリセットでは ON に設定されています）  | ADLplug-Next のコードの警告をエラーとして扱う |
| -DADLplug_BUILD_TOOLS=ON/OFF    | OFF                                    | 開発者向けのツールをビルドする（VST3 プラグインを読み込んで音を書き出すツールと，OPL3 では，各エミュレータコアの出力が低レベルのコアとどれだけ違うかを測るツール） |
| -DADLplug_BUILD_TESTS=ON/OFF    | OFF                                    | テストをビルドし，CTest（CMake のテストを実行するツール）に登録する |
| -DADLplug_BUILD_FUZZERS=ON/OFF  | OFF                                    | fuzz（自動で作った入力で不具合を探すテスト）の対象を，libFuzzer 付きでビルドする（Linux のみ，後述） |
| -DADLplug_FUZZ_FULL_COVERAGE=ON/OFF | OFF                                | libFuzzer が探索に使う計測を，ライブラリにすべて付ける（fuzz の対象だけをビルドしてください．このビルドのプラグインは読み込めません） |
| -DADLplug_INSTALL_VST3DIR=<dir> | lib/vst3                               | VST3 プラグインの，インストール先ディレクトリ（Linux） |
| -DADLplug_INSTALL_LV2DIR=<dir>  | lib/lv2                                | LV2 プラグインの，インストール先ディレクトリ（Linux） |

`ADLplug_PGO` を有効にすると，Release ビルドでは，コンパイルの前に学習（プロファイルの取得）を行います．まず，ビルドディレクトリの `pgo/instrumented` に，オフラインレンダラと，プロファイル（どの処理がよく使われるかを計測したデータ）を取るためのコードを埋め込んだ VST3 プラグインをビルドします．次に，ビルドに含まれるすべてのエミュレータコアでレンダリングを行い，得られたプロファイルを使ってプラグインをコンパイルします．プロファイルを作り直すのは，プラグインに変更があったときだけです．`llvm-profdata` と LLVM の compiler-rt のプロファイル用ランタイム（apt.llvm.org では `libclang-rt-<version>-dev` パッケージに含まれています）のほか，ビルドしたプラグインを実行できるマシンが必要です．AVX2 や AVX-512 のない CPU で AVX2 版や AVX-512 版をビルドする場合や，ビルドを早く終わらせたい場合は，無効にしてください．

`ADLplug_SANITIZERS` を指定すると，ADLplug-Next のコード，JUCE，ライブラリのすべてを，指定したサニタイザ（実行中の誤りを検出するしくみ）付きでビルドします．プログラムは，未定義の動作が見つかった時点で止まります．`adl-sanitize`・`opn-sanitize` のプリセットでは，address・undefined・vptr のサニタイザと，RelWithDebInfo を指定しています（例: `cmake --preset adl-sanitize`）．vptr は，オブジェクトが，コードの想定しているクラスのものかどうかを確かめる検査で，undefined には含まれていません．Windows の Clang には vptr がないため，Windows では vptr を除いてビルドします．誤りを見つけるためのビルドで，動作が数倍遅くなるため，演奏には向いていません．

`adl-tsan`・`opn-tsan` のプリセットでは，address の代わりに thread を，undefined と組み合わせて指定しています．プラグインは，複数のスレッド（同時に進む処理の流れ）の上で動きます．ホストが音声を要求してくるスレッド，エディタが動いているスレッド，そしてプラグインが自分で動かすワーカーのスレッドです．thread のサニタイザは，これらのスレッドを見張り，2 つのスレッドが順序を決めるしくみなしに同じメモリを読み書きしていないか，互いに待ち合って止まってしまうような順序でロック（ほかのスレッドを待たせるしくみ）を取っていないか，プログラムの終了時にまだ動いているスレッドがないかを調べます．address と thread は，どちらもメモリ全体の状態を独自の方法で記録するため，同時には指定できません．そのため，プリセットを分けています．CI では，どちらのプラグインも，両方の組み合わせでビルドしています．このプリセットには vptr を含めていません．vptr の検査と thread のランタイムは LLVM の内部で互いに競合するため（2019 年から google/sanitizers の issue 1106 として知られています），両方を指定すると，プラグインの問題ではなく LLVM の競合が報告されてしまうからです．両方を指定した場合は，vptr を除いた旨を表示してビルドします．vptr の検査は，address のビルドが受け持ちます．なお，Windows の Clang には thread がないため，これは Linux と macOS 向けのビルドです．Windows で configure すると，その旨を表示して止まります．

`adl-msan`・`opn-msan` のプリセットでは，memory と undefined を指定しています．memory のサニタイザは，ほかのどのサニタイザも検出しない誤り，つまり**一度も書き込まれていない値の読み込み**を見つけます．このサニタイザに見えるのは，自分で計測（instrument）したコードだけです．計測していないライブラリが書き込んだメモリは「書き込まれていない」と見なしてしまうため，C++ 標準ライブラリも，このサニタイザ付きでビルドしたものを使う必要があります．そのようなライブラリを配布しているシステムはないので，`ci/msan-libraries.sh` が，使っているコンパイラと同じバージョンの LLVM のソースから，libc++・libc++abi と，それに合わせた libFuzzer をビルドします．ビルドしたライブラリの置き場所は，`ADLplug_MSAN_LIBRARIES` で指定します．名前が `-msan` で終わるプリセットでは `ci/build.sh` がこのスクリプトを呼び出すので，事前の準備は必要ありません．Clang の memory サニタイザは Linux にしかなく，address や thread とは同時に指定できません．このサニタイザで動かすのは，プラグインではなく fuzz の対象です．プラグインはホストに読み込まれて動くため，計測されていないホストが渡してくる値が，すべて誤りとして報告されてしまうからです．

`adl-rtsan`・`opn-rtsan` のプリセットでは，realtime サニタイザを指定しています．このサニタイザは，ほかのサニタイザとは見るところが違います．コードの誤りではなく，**一瞬でも待てば音が途切れてしまう場所で動かしてよいコードか**を調べます．`processBlock` と，そこから呼ばれる関数には `[[clang::nonblocking]]` という印が付いており，その中ではロックの取得，メモリの確保と解放，ファイルの読み込み，例外が許されません．サニタイザは，そうした呼び出しを最初に見つけた時点で報告します．Clang では，realtime をほかのどのサニタイザとも（undefined とさえ）同時に指定できないため，専用のプリセットにしています．fuzz の対象もありません（libFuzzer ともリンクできません）．その代わり，印の付いたコードはテストで動かして検査します．この印は，サニタイザなしのビルドでは何の負担にもならないので，常に付けたままにしています．検査されているかどうかに関わらず，その場所が守るべき約束を表しているからです．なお，Windows の Clang には realtime サニタイザはありません．

`ADLplug_COVERAGE` を有効にすると，ADLplug-Next のコードのうち，**どこまでが実行されたか**を数えます．このプロジェクトのソースは，すべて実行された箇所を数えられるようにコンパイルされます（JUCE やライブラリは対象外です）．`ci/coverage.sh` は，単体テスト，プラグインを通した描画，各 fuzz 対象での種入力と回帰入力の再生を実行し，その結果をまとめて報告します．`adl-coverage`・`opn-coverage` のプリセットでこれを指定しています．ビルドは Debug です．最適化でほかの行とまとめられてしまった行は，実行されたかどうかを判断できないためです．このカバレッジは CI の関門としては使っておらず，数字が低くても失敗にはなりません．大事なのは報告の最後の部分で，**どのテストもどの入力も届いていないファイル**が並ぶので，次のテストや fuzz 対象をどこに向けるべきかが分かります．スクリプトが書き出す HTML のページでは，ファイルの各行が実行されたかどうかを確かめることもできます．

エミュレータコアは，デフォルトですべてビルドされます．コアを除くには，[FM 音源コアの特徴](#fm-音源コアの特徴) の表の「ビルドオプション」の列にあるオプションを OFF にしてください（例: `-DUSE_OPAL_EMULATOR=OFF`）．`USE_NUKED_EMULATOR` のように，1 つのオプションで複数のコアをまとめて除くものもあります．また，libADLMIDI と libOPNMIDI の両方に同じ名前のオプションがあるものもありますが，影響するのはビルドするプラグインの側（ADLplug-Next なら libADLMIDI）だけです．`USE_DOSBOX_EMULATOR`（ADLplug-Next）と `USE_MAME_EMULATOR`（OPNplug-Next）は，プラグインがデフォルトで鳴らし，音色の計測にも使うコアなので，OFF にすることはできません（configure の時点でエラーになります）．

ビルドから除いたコアを使って保存したプロジェクトは，そのビルドでは，同じチップのデフォルトのコアで鳴ります．プロジェクトにはコアの選択がそのまま保存されているので，そのコアを含むビルドで開けば，再びそのコアで鳴ります．

### 音色バンク

プラグインに入っている音色バンク（音色をまとめたデータ）は，ビルドの際に，`tools/bankgen` が `thirdparty/` のサブモジュール（取り込んでいる外部のリポジトリ）のファイルから作ります．
- ADLplug-Next には，libADLMIDI の `banks-no-grey.ini` の一覧に従って，libADLMIDI に含まれるバンクを WOPLX ファイル（libADLMIDI のバンクの形式）から取り込みます．同じファイルは 1 度しか取り込みません．
- OPNplug-Next には，`resources/opn2/banks.ini` の一覧にあるバンクを取り込みます．取り込むのは libOPNMIDI の WOPN バンクと，OPN2 Bank Editor に付属するサンプルの GYB・GEMS バンクで，GYB・GEMS バンクは OPN2 Bank Editor で読み込んだときと同じように変換されます．

libADLMIDI には，作者の明示的な許可を得ずに作られ，法的な位置付けがはっきりしない「グレーゾーン」のバンクがあり，その代わりになるバンクも用意されています．`-DADLplug_GREYZONE_BANKS=ON` を指定しない限り，グレーゾーンのバンクは含めずにビルドされます．指定した場合，ADLplug-Next は libADLMIDI の `banks.ini` を代わりに使い，OPNplug-Next は，一覧（`resources/opn2/banks.ini`）でグレーゾーンとされているバンク，つまりゲームなどのソフトウェアから取り出された，利用条件のわからない楽器のバンクも取り込みます．Releases で配布しているバイナリは，グレーゾーンのバンクを含めずにビルドしています．

各バンクには，作者や利用条件など，元のファイルに書かれている情報がそのまま含まれています．バンクの情報は，プラグインの画面で，バンクを読み込むメニューから「Bank information...」を選ぶと表示できます．また，ビルドすると，すべてのバンクの情報がビルドディレクトリの `banks/<プラグイン名>-banks.txt` に書き出されます．

### テスト

テストを実行するには，テストと開発者向けのツールを有効にして configure（CMake による構成）し，ビルドしたあとで CTest を実行します．

```
cmake --preset adl-debug -DADLplug_BUILD_TESTS=ON -DADLplug_BUILD_TOOLS=ON
cmake --build --preset adl-debug
ctest --preset adl-debug
```

- ユニットテスト（`tests/unit`）では，ADLplug-Next の共通の処理と，プラグインに入っているバンクを確認します．このうち `unit.output_path_accuracy` は，チップが作ったサンプルがホストに渡るまでの経路をたどり，一つ一つのサンプルを，倍の精度で求めた正確な値と比べます．コンパイラがどのような順序で演算しても，倍精度（64 ビットの浮動小数点数）の演算で許される誤差の範囲に収まっていなければなりません．`bankgen.greyzone` は，グレーゾーンのバンクも含めてバンクを生成し，GYB・GEMS バンクの変換など，グレーゾーンのバンクでしか使われない処理を確認します．
- レンダリングテストでは，VST3 プラグインを `tools/render` に読み込んで決まった MIDI のシーケンスを演奏させ，音が出ることを確認します．このほか，次のことも確認します．
  - エディタを開いたり，保存した状態を復元したりしても，出力が変わらないこと
  - プラグインを準備（prepare）し直しても，パラメータと状態が保たれること
  - VST3 プラグインが，アップストリームの ADLplug と同じパラメータ ID を使っていること
  - Release ビルドで，すべてのエミュレータコアが音を出すこと
  - 一部のコアを除いたビルドで，除いたコアを指定すると，代わりのコアが鳴ること
- fuzz のテスト（`fuzz/`）では，プラグインの外から来る入力を扱う処理に，過去に不具合を起こした入力に加えて，ほかの入力も与えます．
  - バンクと楽器のファイルについては，libADLMIDI・libOPNMIDI・OPN2 Bank Editor に付属するバンクと楽器も与え，読み込んで保存し直したファイルが同じ内容で読み込めることを確認します．
  - ホストから来る MIDI については，プロジェクトが持つチップの設定とあわせて与え，すべてのエミュレータコアで音が鳴ること，出てくるサンプルがすべて有限の値であることを確認します．
  - ホストがプロジェクトに保存した状態については，どんな状態を与えても，そのあとでプラグインが書き出すのは自分の状態であり，それを開いて保存し直しても変わらないことを確認します．
  - プラグインが読み込まれている間にホストが行う操作については，バッファに入れる MIDI，パラメータに書き込むオートメーション，要求するブロックを与えます．出てくるサンプルがすべて有限の値であること，そしてプラグインが数えているチャンネルごとの発音数が，そのチャンネルで鳴っているとプラグインが考えている音の数と一致することを確認します．
  - プラグインが行う楽器の長さの測定は，ホストに音の終わりを伝えるためのものです．返ってくる数がすべて有限であること，実際に鳴らして聴いた時間より長い時間を申告しないことを確認します．
  - エディタがバンクについて送るメッセージ（楽器の読み込み・作成・削除，バンクの削除，楽器とバンクの名前の変更，プログラムの選択）については，次のことを確認します．プログラムを持つ枠がプラグインの表示できるバンクであること，同じバンクが 2 つの枠にないこと，中の楽器が空でないときだけプログラムが使用中とされること，プラグインがエディタに伝える内容がプラグインの持っている内容と一致すること，そしてプラグインを準備し直しても保存される状態が変わらないことです．
  - 小さな読み取り処理として，プラグインが内部に持つバンクのパック，バンクファイルの名前を収める固定長の欄，設定ファイルを扱います．パックに「ある」とされるバンクを実際に読み出して名前で見つけられること，欄に収めた名前を読み戻してもう一度収めても変わらないこと，設定ファイルの値が保存と読み込みを経ても変わらないことを確認します．
- どの fuzz の対象にも，fuzz のツールが作るよりはるかに大きい入力（64 MiB のゼロ，`0xff`，擬似乱数のバイト列）を与えます．外から来る入力の大きさは，プラグインの側では選べないからです（バンクファイルはそのままの大きさで渡されますし，ホストはプロジェクトの状態をまとめて渡します）．この入力はプログラムの中で作るので（`--made`），その大きさのファイルはリポジトリに置いていません．
- configure の時点で [pluginval](https://github.com/Tracktion/pluginval) や [lv2lint](https://www.ventosus.ch/lv2lint/)（プラグインの検証ツール）が `PATH` にあれば，これらのツールで VST3・LV2 プラグインも検証します．

これらの fuzz の対象は，[libFuzzer](https://llvm.org/docs/LibFuzzer.html) 付きでビルドすることもできます．libFuzzer は，入力を自動で作り出し，それまでどの入力も通らなかったコードに届いた入力を残していく fuzz のツールです．Linux で，サニタイザと組み合わせて使います（Windows 版の LLVM の libFuzzer は，プラグインとリンクできません）．ADLplug-Next の場合は，次のようにします．

```
cmake --preset adl-sanitize -DADLplug_BUILD_FUZZERS=ON
cmake --build --preset adl-sanitize --target ADLplug_fuzz_bank_file
mkdir -p corpus
build/adl-sanitize/fuzz/ADLplug_fuzz_bank_file -dict=fuzz/dict/wopl.dict corpus thirdparty/libADLMIDI/fm_banks/wopl_files
```

長時間回すときに `-DADLplug_FUZZ_FULL_COVERAGE=ON` も指定すると，libFuzzer が探索に使う計測を，ライブラリのすべてに付けることができます．ただし，その場合は fuzz の対象だけをビルドしてください．計測の一つが fuzz の対象にしかないシンボルを必要とするため，このビルドのプラグインは読み込めないからです．このプロジェクトの毎日の fuzz も，この形でビルドしています．

fuzz は，不具合を起こす入力が見つかるか，止められるまで動き続けます（`-max_total_time=<秒数>` で時間を区切ることもできます）．見つかった入力は，`crash-<ハッシュ>` という名前のファイルに書き出されます．このファイルは，修正と一緒に `fuzz/regressions/opl3/<対象名>`（OPNplug-Next では `opn2`）に追加してください．以後，テストのたびにその入力が再生されるようになります．

残りの 6 つの対象は，MIDI を鳴らす `ADLplug_fuzz_midi_synth`，ホストがプロジェクトに保存した状態を読み込む `ADLplug_fuzz_state`，ホストと同じようにプラグインを動かす `ADLplug_fuzz_host`，エディタがバンクについて送るメッセージを再現する `ADLplug_fuzz_bank_manager`，楽器の長さを測る `ADLplug_fuzz_measurement`，そしてバンクのパック，名前の欄，設定ファイルを読み込む `ADLplug_fuzz_parsers` です．測定以外の対象の種の入力は CMake が書き出すので（MIDI はビルドしたコアごとに 1 つずつ，読み取り処理はビルドで作ったパックそのもの），ビルドディレクトリから渡します．測定の種の入力は，`fuzz/seeds/` にあります．

```
cmake --build --preset adl-sanitize --target ADLplug_fuzz_midi_synth
build/adl-sanitize/fuzz/ADLplug_fuzz_midi_synth -dict=fuzz/dict/midi.dict corpus build/adl-sanitize/fuzz/seeds/midi_synth
cmake --build --preset adl-sanitize --target ADLplug_fuzz_state
build/adl-sanitize/fuzz/ADLplug_fuzz_state -dict=fuzz/dict/state.dict corpus build/adl-sanitize/fuzz/seeds/state
cmake --build --preset adl-sanitize --target ADLplug_fuzz_host
build/adl-sanitize/fuzz/ADLplug_fuzz_host -dict=fuzz/dict/host.dict corpus build/adl-sanitize/fuzz/seeds/host
cmake --build --preset adl-sanitize --target ADLplug_fuzz_bank_manager
build/adl-sanitize/fuzz/ADLplug_fuzz_bank_manager -dict=fuzz/dict/bank_manager.dict corpus build/adl-sanitize/fuzz/seeds/bank_manager
cmake --build --preset adl-sanitize --target ADLplug_fuzz_measurement
build/adl-sanitize/fuzz/ADLplug_fuzz_measurement -dict=fuzz/dict/measurement.dict corpus fuzz/seeds/opl3/measurement
cmake --build --preset adl-sanitize --target ADLplug_fuzz_parsers
build/adl-sanitize/fuzz/ADLplug_fuzz_parsers -dict=fuzz/dict/parsers.dict corpus build/adl-sanitize/fuzz/seeds/parsers
```

楽器 1 つを測るのに 100 秒ぶんの音を鳴らすので，測定の対象は push ごとの 1 分間の fuzz からは外し，毎日の fuzz で回しています．入力の再生テストは，ほかの対象と同じく，すべての環境で実行されます．

エディタのテストはウィンドウを開くので，Linux では，ウィンドウマネージャ（ウィンドウを管理するソフト）が動いている X11 の画面が必要です．通常のデスクトップ環境であれば，Xwayland 上で動作します．ウィンドウマネージャがないと，lv2lint は，エディタで起きる X のエラーで止まってしまいます．

### ビルドしたプラグインのインストール

Linux では，ビルドしたプラグインなどを `cmake --install` でインストールできます．インストール先は `--prefix` で指定します．

```
sudo cmake --install build/adl-release --prefix /usr/local
```

プラグインは，インストール先の `lib/vst3` と `lib/lv2` に置かれます（上の例では `/usr/local/lib/vst3` と `/usr/local/lib/lv2`）．RHEL や openSUSE のようにライブラリを `lib64` に置くシステムでは，LV2 のホストが `lib64/lv2` を探すので，`-DADLplug_INSTALL_LV2DIR=lib64/lv2` を指定して configure してください．Windows と macOS では，`build/<プリセット名>/ADLplug_artefacts/Release` にできたプラグインを，[インストール方法](#インストール方法) の説明に従ってコピーしてください．

### 変更履歴

**2.2.0**

ADLplug-Next の最初の正式リリースです．1.99.N と 2.1.N という番号の開発版ビルドを経て，上流の ADLplug から次のように変わりました．

- ADLplug-Next と OPNplug-Next は，ADLplug や OPNplug とは別のプラグインになりました．名前・メーカー名・識別子が異なるので，両方を同時にインストールしておくことができます．VST3 プラグインは，対応したホストであれば，ADLplug や OPNplug の VST2・VST3 プラグインで保存したプロジェクトをそのまま開けます．また，自分の設定がまだないときは，ADLplug や OPNplug の設定を引き継ぎます（[ADLplug からの移行](#adlplug-からの移行) を参照）．
- 対応する形式は，VST3，LV2，AU（macOS），AAX（PACE 社の署名がないため，読み込めるのは Pro Tools Developer だけ），スタンドアロンです．Windows では ASIO も使えます．VST2，JACK 用のスタンドアロンとその Non Session Manager への対応，32 ビット版はなくなりました．
- 対応するシステムは，Windows 11 以降，Apple Silicon の macOS 26 以降，Linux です．Linux 向けには，Ubuntu 26.04 以降と，RHEL・AlmaLinux 10 以降・openSUSE のパッケージがあります．x86-64 向けのビルドは AVX2 に対応した CPU を必要とし，AVX-512 に対応した CPU 向けのビルドも用意しています．
- libADLMIDI と libOPNMIDI のエミュレータコアを，チップの内部の写真から回路を再現した低レベルのコアも含めて，すべてビルドするようになりました．ADLplug-Next 独自のコア ADLplug-Next OPL3 も加わりました．YMF262-LLE と 1 サンプルずつ同じ音を出しながら，リアルタイムで鳴らせる速さがあります（[FM 音源コアの特徴](#fm-音源コアの特徴) を参照）．デフォルトのコア以外はビルドから外すことができ，外したコアで保存したプロジェクトは，そのビルドの同じチップのデフォルトのコアで鳴ります．
- チップが出すサンプルを，プラグイン独自のフィルタでホストのレートに変換するようになりました．設定はエミュレータのメニューの「Resampling...」にあり，プロジェクトに保存されます（[チップのレートとホストのレート](#チップのレートとホストのレート) を参照）．音は，チップからホストまで，スタンドアロンではオーディオデバイスまで，倍精度で扱います．
- 新しい音にチップのチャンネルを割り当てる方法を，チップの設定で選べるようになりました．すべてのチャンネルが使われているときに，どの音が譲るかが，これで決まります．
- GM・GS・XG へのリセットとマスターボリュームの設定を行うシステムエクスクルーシブが，効くようになりました．以前は何も起きませんでした．
- 音色バンクは，プラグインのビルド時に，最新の libADLMIDI と libOPNMIDI のものから作るようになりました．OPNplug-Next には，OPN2 Bank Editor の例にある GYB と GEMS のバンクも入っています．グレーゾーンのバンクは，ビルドで指定しない限り含めません（[音色バンク](#音色バンク) を参照）．「Bank information...」では，作者や利用条件など，各バンクの元のファイルにある情報を見ることができます．バンクが持つ MT-32 の既定値，音量モデル，127 を超えるドラムのキーも，保たれるようになりました．
- 次の不具合を直しました．DOSBox のコアで，リズムモードのドラムが，パンの設定にかかわらず左右両方から，ほかの音より大きく鳴っていました．ドラムのチャンネルでプログラムチェンジをしても，キットが選ばれませんでした．同じ音程の音を重ねて鳴らしていると，パニックでも止まらない音がありました．楽器のリズムモードが 6 か 7 のとき，保存したプロジェクトから失われていました．ライブラリが受け付けなかったチップの数が，そのまま残っていました．
- fuzzing（でたらめな入力を与えて不具合を探すテスト）とサニタイザ（実行中の誤りを見つける仕組み）が見つけた多くの不具合を直しました．バンク，楽器，プロジェクト，設定ファイルの読み込みのほか，エミュレータコアと JUCE のものもあり，そちらはパッチで直して，それぞれのプロジェクトに報告しています．
- エディタとスタンドアロンが，特に Windows で速く開くようになりました．
- LV2 のホストは，1.99.N のバンドルを 2.2.0 より新しいものとして扱います．1.99.N のバンドルを手でインストールした場合は，削除してください．

ここから下は，ADLplug-Next のもとになったコミットまでの，上流の ADLplug の変更履歴です．「dev」は，上流が 1.0.2 のリリースのあとに行い，リリースしなかった変更です．

**dev**

- 一部のプラグインホストで，状態の再読み込みがうまくいかない問題を修正
- 必要なプラットフォームで，pthread をリンクするよう変更
- Windows で，ユーザーインターフェースが CPU を 100% 使う問題を修正

**1.0.2**

- Bruce Sutherland 氏によるユーザーマニュアルの英訳を追加
- KSL の編集の挙動を，減衰量に対して線形になるよう変更
- システムの libfmt とリンクするビルドオプションを追加
- char 型が符号なしの環境でも，リソースシステムが動くよう修正

**1.0.1**

- Wohlstand 氏による OPN 用の XG バンクを，新しい打楽器を加えて更新
- 状態を扱う仕組みを，部分的に作り直し
- Audio Unit 版を初めて追加（まだ検証には通らない）

**1.0.0**

- Robson Cozendey 氏による Java OPL3 エミュレータを追加
- Reality Adlib Tracker の Opal OPL3 エミュレータを追加
- キーをすぐに離したときに，打楽器が鳴らない問題を修正
- 仮想キーボードで，ドラムセット全体を演奏できるよう変更
- 旋律楽器のチャンネルで打楽器を，打楽器のチャンネルで旋律楽器を選べないよう変更
- コンボボックスの上でスクロールホイールを回して，プログラムを切り替えられるよう変更
- 段階的な値をとるコントロールで，スクロールホイールの刻みを 1 に制限
- ノブとスライダーに，正確な値を表示
- リズムモードのチャンネルを使うバンクファイルに対応
- 伸ばしている音が多いときの，チャンネル管理を効率化
- ホールドペダルを使い，チャンネルプレッシャーが高いときに，まれに起きる致命的なエラーを修正
- 再ビルドを速くするため，独自のリソースシステムを実装
- ユーザーインターフェースを細かく変更

**1.0.0.beta.5**

- 新しいチップとして，Neko Project II Kai のエミュレーションによる YM2608（OPNA）を追加
- 新しいエミュレータとして，MAME YM2608 を追加
- OPN2 と OPNA の音色に合わせて，チップのレートを選べるよう変更
- プログラムの選択，パートの選択，バンク名の保存・復元に対応
- Non セッション管理の機能 `optional-gui`，`switch` を追加
- ホストに見せるパラメータを減らし，ホストでの動作を軽くするよう変更
- 画面上での，OPN のレベルの扱いの誤りを修正
- Steinberg SDK の代わりに VeSTige を使って，VST2 版をビルドできるよう変更
- JACK スタンドアロンに，コマンドラインのフラグ `--version` を追加
- JACK スタンドアロンに，ウィンドウアイコンを追加
- macOS のスタンドアロンを，アプリ（.app）としてビルドするよう変更

**1.0.0.beta.4**

- マスターボリュームのコントロールを追加
- SBI 形式の音色の読み込みに対応
- Non セッションマネージャに対応
- 初期化の順序の誤りで，状態の読み込みのフォールバック（代わりの読み込み方法）が失敗することがある問題を修正
- 一部のホストで，エディタを閉じて開き直したあとの状態を修正
- 旋律楽器か打楽器のバンクを含まない，保存したバンクを再読み込みできるよう修正
- バンク全体を削除する機能を追加
- 音色のディレクトリを，次に使うときまで記憶するよう変更
- OPN2 のバンクコレクションを更新

**1.0.0.beta.3**

- バンクとプログラムの追加・削除・名前の変更に対応
- Unicode 文字を含む拡張キーマップに対応
- シンセサイザの準備より前に状態が復元されたとき，起動時にクラッシュする問題を修正
- OPN2 のソフトパンニングに対応
- MIDI のプログラムチェンジを受け取ったあと，パラメータが同期されないことがある問題を修正

**1.0.0.beta.2**

- JACK 専用のスタンドアロンに，システムの出力へ自動で接続するコマンドラインのフラグ `-a` を追加
- freedesktop のショートカットとアイコンを追加
- QWERTY 以外のキーボード配列に対応
- キーボードのオクターブの設定に対応
- MIDI 入力で演奏された鍵盤を，強調表示するよう変更
- プログラムの選択が，MIDI のプログラムチェンジに追従するよう変更
- GNU の標準のインストール先ディレクトリへのインストールに対応
- [Open Source Music FM Synthesizer Challenge](https://web.archive.org/web/20200108204535/https://fmchallenge.osamc.de/fmsynths/) に選ばれました！ :tada:

**1.0.0.beta.1**

- OPN2 の合成に，別のプラグインとして対応
- プラグインの状態が不完全に保存される問題を修正
- ファイル選択画面での，OPN2 バンクファイルの拡張子を修正

**1.0.0.alpha.3**

- バッファサイズが大きいときの，MIDI のレイテンシ（遅延）を補正
- 4 オペレータのチャンネルマップの管理の誤りを修正
- 長く何も鳴らなかったあとに，チャンネルの割り当てが悪くなることがある問題を修正
- 内部のタイミングの精度を改善
- 現在の状態の保存・復元に対応
- 多数の内蔵バンクを追加
- ユーザーインターフェースを，さまざまな点で改善

## ライセンス

ADLplug-Next は，全体として **GNU General Public License v3**（GPLv3）で配布しています（`LICENSE` を参照）．ADLplug-Next は，いくつかの異なる自由ソフトウェアライセンスのコードを組み合わせてできており，全体には，その中で最も制約の強いライセンスが適用されます．

ADLplug-Next のために書いたコード（新しいファイルと，ADLplug から受け継いだファイルに加えた変更）のライセンスは，**GPLv3-or-later**（GPLv3，またはそれ以降のバージョン）です．このコードの著作権者は Yuma Kakei（GitHub では yumakakei）です．

元の ADLplug のために開発された部分は，引き続き，その作者から **Boost Software License 1.0**（`LICENSES/BSL-1.0.txt` を参照）のもとで利用できます．`sources/` にある Boost の表示は，このライセンスを指しています．Boost Software License は GPL と両立するので，ADLplug から受け継いだ部分は，表示をそのまま残せば，ADLplug-Next の一部として再配布できます．

すべてのファイルについて，著作権者とライセンスを [REUSE 仕様](https://reuse.software/spec-3.3/) の形式（機械で読み取ることができる形式）で記しています．ふつうはファイルの先頭のコメントに書き，画像やフォントのようにコメントを書けないファイルについては，`REUSE.toml` に書いています．ADLplug から受け継いだファイルには元の表示を残し，ADLplug の部分と ADLplug-Next で変更した部分を，ヘッダで区別しています．ライセンスの全文は `LICENSES/` にあり，CI では，すべてのファイルを `reuse lint` で確認しています．

配布しているバイナリ（ビルド済みのプラグインやプログラム）のライセンスは，GPLv3-or-later ではなく GPLv3 です．理由は次のとおりです．
- 同梱の ASIO SDK と AAX SDK は，GPLv3 では利用できますが，GPLv3-or-later では利用できません．
- JUCE は，2 つのライセンス（デュアルライセンス）のうち，**AGPLv3** を選んで使っています．

GPLv3 の第 13 条は，GPLv3 の著作物と AGPLv3 の著作物を組み合わせることを明示的に認めており，その場合，組み合わせたものには，ネットワーク越しのやり取りに関する AGPLv3 の条項が適用されます．オーディオプラグインでは実際上の影響はありませんが，そのため，バイナリを「GPLv3 のみ」と表現することはできません．

| ファイル | ライセンス |
| -------- | ---------- |
| `sources/`，`tools/`（ADLplug-Next のコード） | GNU GPL v3 以降 |
| `sources/`（元の ADLplug の部分） | Boost Software License 1.0（以下に記すものを除く） |
| `thirdparty/JUCE` | GNU AGPL v3（または商用ライセンス） |
| `thirdparty/JUCE`（同梱の ASIO SDK） | Steinberg ASIO License **または GNU GPL v3** |
| `thirdparty/JUCE`（同梱の AAX SDK） | Avid AAX SDK License **または GNU GPL v3** |
| `thirdparty/JUCE`（同梱の VST3 SDK） | MIT |
| `thirdparty/libADLMIDI` | GNU LGPL v2.1+，GNU GPL v2+，GNU GPL v3+，MIT，BSD，Boost |
| `thirdparty/libOPNMIDI` | GNU LGPL v2.1+，GNU GPL v2+，GNU GPL v3+，MIT |
| `thirdparty/simpleini` | MIT |
| `thirdparty/MediaPerch` | GNU GPL v3 以降（リサンプラだけをビルドしています） |
| `thirdparty/OPN2BankEditor` | GNU GPL v3+（サンプルのバンクだけを取り込んでいます） |
| `sources/opl3/adl/measurer` | GNU GPL v3+ |
| `sources/opn2/adl/measurer` | GNU GPL v3+ |
| `patches/libADLMIDI`，`patches/libOPNMIDI` | それぞれが変更するコードと同じライセンス（各パッチの先頭に書いてあります） |
| `patches/JUCE` | 変更する側のコードと同じ GNU AGPL v3 |
| `sources/opl3/ui/components/opl3_waves.cc` | GNU LGPL v2.1+ |
| `sources/opl3/core/ymf262_logic.h` | GNU GPL v2+ と GNU LGPL v2.1+（このファイルが倣ったコードのライセンス） |
| `resources/opn2/LICENSE-DMXOPN2.txt` | MIT（DMXOPN2 バンクのライセンス） |
| ビルドで生成される音色バンク | それぞれの利用条件（[音色バンク](#音色バンク) を参照） |
| `resources/ui/fonts` | SIL Open Font License 1.1（Liberation，名前を変更） |
| `resources/ui/noto-emoji` | Apache License 2.0 |
| `resources/ui/cores/ESFMu.png` | GNU LGPL v2.1+（ESFMu のリポジトリにあるロゴ） |
| `docs/manual` | Free Art License 1.3 または CC BY-SA 4.0 |

ASIO は，Steinberg Media Technologies GmbH の商標およびソフトウェアです．AAX は，Avid Technology, Inc. の商標です．
