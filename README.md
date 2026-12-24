# winpod — WindowsアプリをLinuxアプリのように使うランチャー

Linuxで、Windowsのアプリを**ふつうのLinuxアプリのように**使うためのツールです。
Wineではなく、QEMU/KVM の仮想マシンで本物のWindowsを動かし、その中でアプリを動かします。
いちばんの対象は **Windows版の公式LINEクライアント** で、設定なしでLINEが使えるようになっています（ほかのアプリは「LINE以外のアプリで使う」を参照）。

## winpod でできること

**コマンド1つで、LINEが使える状態まで全自動**
- `winpod install` だけで、Windowsのダウンロード・インストール、LINEのインストール、リモート接続・音声・日本語入力・軽量化などの設定まで、無人で行います
- 途中でWindowsの画面を操作する必要はありません（必要なのはLINEへのログインだけです）

**LINEがLinuxのアプリとして溶け込む**
- **LINEだけのウィンドウが1枚**出ます。Windowsのデスクトップやタスクバーは見えません
- 移動・サイズ変更・最大化・最小化・画面端へのスナップ・Dockのアイコン・Alt+Tabは、ふつうのLinuxアプリと同じです
- ウィンドウの大きさを変えると、中のLINEもぴったりの大きさに組み直されます（狭くしても表示が切れません）
- **通知が来ると、DockのLINEのアイコンが目立つ**（Windowsでタスクバーのアイコンがオレンジになるのと同じ合図）。LINEのウィンドウに戻ると元に戻ります
- 別のウィンドウで作業している間も、LINEの通知音が鳴ります
- タッチパッドのスクロールの向き（ナチュラルスクロール）がLinuxと同じになります
- 通話でカメラを使えます: メニューのLINEの右クリック（Dockのアイコンの右クリック）の「カメラをWindowsで使う」か `winpod camera on` でカメラをUSBごとWindowsに渡し、「カメラをLinuxに戻す」か `winpod camera off` でLinuxに戻します（結果は通知で出ます）（渡している間はLinuxのアプリでは使えません。最初の1回だけ、表示されるsudoのコマンドで権限を付けます）
- Windowsが「応答不可」を自動でオンにしないようにします（LINEはWindowsの中で画面いっぱいに出ているので「全画面のアプリ」とみなされ、そのままだと通知が止まり、LINEで通知をオンにすることもできません）
- Windowsの色（ダーク / ライト）をLinuxの設定に合わせます。LINEの設定でダークを選べるようになります
- LINEの中で最小化や閉じるを押しても、すぐに表示し直すので「どこかに消える」ことがありません

**Linuxの機器や入力をそのまま使う**
- **通話**：Linuxのマイク・スピーカーをそのまま使います。使うマイクを指定することもできます（`winpod mics`）
- **クリップボード共有**：Linux側とコピー＆ペーストできます。**スクリーンショットなどの画像もそのままLINEに貼れます**（FreeRDPだけではPNG画像が空になって貼れないため、winpodが補っています）
- **ファイルの受け渡し**：設定したLinuxのフォルダ（例：`~/Downloads`）が、LINEの「ファイルを選択」や保存先からそのまま見えます。送りたいファイルを選んだり、受け取ったファイルをLinux側に保存したりできます
- **日本語入力**：`winpod google-ime` で、**Linuxで使っているMozcの設定・ユーザー辞書・学習結果をそのままWindowsに移せます**。キーの割り当ても同じになります
- Linuxの日本語配列と同じ「Shift+0 で ~」や、fcitx5 と同じ「左Shift単独押しで日本語入力を切り替え」なども、設定で選べます

**速い・軽い**
- `winpod stop` で一時停止すると、次は**約3秒で再開**します（Windowsの起動もLINEの起動も待ちません）。普通に起動しても約25秒です
- Windowsは画面なしで動き、メモリは**3GB**程度で動きます。ウィジェット・Copilot・休止状態など、LINEに不要な機能は止めてあります
- SSDへの書き込みを減らす設定（ページファイルの無効化）も選べます

**つまずきやすい所は対策済み**
自分でWindowsのVMを作ってLINEを入れるだけでは、次のような問題にぶつかります。winpod はこれらを自動で回避します。
- RemoteApp（アプリのウィンドウだけを出す機能）は、GNOMEでは最小化・最大化・スナップで固まりやすい → LINE専用の1枚のウィンドウ方式にした
- Windows 11 の新しいIMEは、変換候補の窓が黒いまま固まる → 安定した方式のIMEに切り替える
- Windows Update のあとに、仮想マシンのセキュアブートが原因で起動しなくなる → 通常起動ではセキュアブートを使わない
- LINEのマイクの使用許可が、通常の設定だけでは出ない（LINEはパッケージアプリとしても登録されるため）→ 両方に許可を出す
- Linuxでコピーした画像（PNG）は、ディストリ版のFreeRDPではWindowsに空のデータとして渡り、貼り付けられない → コピーされた画像をPNGとBMPの両方で出し直す（Linuxのアプリは今まで通りPNGで受け取る）
- Windowsの中ではLINEがいつも前面にあるため、Linuxで別のウィンドウを使っていてもLINEが「見られている」と判断し、通知音を鳴らさない → LINEのウィンドウから離れている間は、Windowsの中でもLINEを前面から外す
- SDL版の FreeRDP は 右Shift+Enter で全画面、右Shift+D で切断などのショートカットを持ち、LINEの改行（Shift+Enter）や大文字の入力とぶつかる → winpod が開くウィンドウでだけ無効にする（`~/.config/freerdp` の設定は変えない）
- 一時停止から再開すると、Windowsの時計が遅れる → 接続のたびに自動で時刻を合わせる

**安全・手軽**
- root不要（`kvm` グループに入っていればよい）。すべて自分のホームディレクトリの中で完結します
- RDP は `127.0.0.1` にだけ開き、Windowsのパスワードはインストールごとにランダムに作ります

> LINE（LY Corporation）・Microsoft とは無関係の非公式ツールです。LINE本体には手を加えず、公式インストーラで入れた公式クライアントをそのまま動かします。

## 仕組み

```mermaid
flowchart LR
  subgraph L["Linux"]
    W["FreeRDP のウィンドウ<br>（＝ LINE の画面）"]
    D["マイク・スピーカー<br>クリップボード・共有フォルダ"]
    H["winpod の補助<br>（画像の貼り付け・通知・フォーカス）"]
  end
  subgraph V["Windows（QEMU/KVM、画面なし）"]
    A["LINE<br>（いつも画面いっぱい）"]
    S["winpod-shell.ps1（常駐）<br>LINE を画面に合わせる・閉じても再表示する"]
  end
  W <-->|"RDP（127.0.0.1 だけ）"| A
  D --- W
  H <-->|共有フォルダ| S
```

- Windowsは画面なしで起動し、リモートデスクトップ（RDP）は `127.0.0.1` にだけ開きます
- Linux側のウィンドウの大きさを変えると、Windows側の画面サイズも自動で合わせ、LINEをぴったりに広げます
- Windows側の常駐スクリプトは、`winpod run` のたびに最新版へ自動で更新されます

## 対応環境

**必須**
- Linux（x86_64）で、KVM（`/dev/kvm`）が使えること
- デスクトップ環境（Wayland または X11）と、PipeWire または PulseAudio（音声とマイク）

**おすすめ: SDL版の FreeRDP（`freerdp-sdl`）**
X11版の FreeRDP（`freerdp3-x11`）でも動きますが、次の機能が使えません。

| 機能 | SDL版 FreeRDP | X11版 FreeRDP |
|---|---|---|
| LINEの表示・通話・クリップボード・ファイルの受け渡し | ○ | ○ |
| 別のウィンドウで作業している間の通知音 | ○ | ×（ウィンドウを離れたことを検知できない） |
| 通知でDockのアイコンを目立たせる | ○ | × |
| Wayland の GNOME で、最大化したウィンドウを引っ張って元の大きさに戻す | ○ | × |

- Dockのアイコンを目立たせる機能は、Unity LauncherEntry に対応した Dock（Ubuntu Dock、Dash to Dock、Dash to Panel、KDE Plasma のタスクマネージャーなど）で使えます
- コピーした画像をLINEに貼る機能は、X11 のデスクトップか、Wayland では XWayland が動いている環境で使えます

**動作を確認した環境**
- Ubuntu 26.04 LTS（GNOME 50、Wayland）、QEMU 10.2、FreeRDP 3.32（SDL版）
- 日本語版のWindows 11 と、日本語(JIS)キーボードで使っています。英語配列のキーボードやほかのタイムゾーンは設定で選べますが（「設定」を参照）、十分には試していません
- ほかのディストリやデスクトップ環境では試していません

## 必要なもの

### マシンの要件

winpod はPCの中でもう1台Windowsを動かすので、それなりのスペックが要ります。下は、LINEを動かしたときの実測をもとにした目安です（最低ラインのマシンで実際に試したわけではありません）。

| | 最低 | おすすめ |
|---|---|---|
| CPU | 仮想化支援（Intel VT-x / AMD-V）のある x86_64、4コア | 4コア8スレッド以上 |
| メモリ | **8GB**（VMが約3GB + Linuxのデスクトップやブラウザ） | **16GB以上** |
| ディスク | 空き 30GB（ISO 約5GB + 仮想ディスク 約20GB + 一時停止中の保存分 約3GB） | SSD に空き 40GB以上 |
| ネット | 初回のインストールで約5GBをダウンロード | |

- **メモリ4GBのマシンでは使えません。** VMだけで約3GBを使い、Linux側に残るメモリが足りなくなります。`WINPOD_RAM` で減らすこともできますが、2GBではWindowsとLINEが重くなり、安定しません
- VMの中のWindowsは、メモリ3GB・CPU 4つで動かしています（`WINPOD_RAM`・`WINPOD_CPUS` で変えられます）。実際に使うメモリは、割り当てた量より少し多くなります（3GBなら約3.2GB）
- HDD でも動きますが、起動と一時停止・再開がかなり遅くなります（一時停止のたびに、メモリの中身 約3GBをディスクに書くため）
- Windows側の画面はCPUで描くので、専用のGPU（グラフィックボード）は要りません

### そのほかに必要なもの

- `/dev/kvm` が使えること（下の `kvm` グループへの追加）
- **Windows 11 のライセンス**（下の「Windowsのライセンスについて」を参照）

Debian / Ubuntu の場合（ほかのディストリでは、同じものをそのディストリのパッケージで入れてください）:

```bash
sudo apt install qemu-system-x86 qemu-utils ovmf swtpm swtpm-tools xorriso socat curl freerdp-sdl python3-xlib python3-gi gir1.2-gdkpixbuf-2.0 wl-clipboard
```

```bash
sudo usermod -aG kvm "$USER"
```

`kvm` グループに追加した場合は、一度ログアウトしてログインし直してください。

- `freerdp-sdl` の代わりに `freerdp3-x11` でも動きます（使えない機能は「対応環境」を参照）
- `python3-xlib`・`python3-gi`・`gir1.2-gdkpixbuf-2.0`・`wl-clipboard` は、コピーした画像をLINEに貼る機能と、通知でDockのアイコンを目立たせる機能に使います。無くてもLINEは使えます

## インストール

このリポジトリを clone（またはダウンロードして展開）し、そのフォルダで実行します。

```bash
./install.sh
```

```bash
winpod doctor
```

```bash
winpod install
```

`winpod install` を実行すると、Windows のISOをダウンロードし、Windowsのインストール、LINEのインストール、設定までを自動で行います。進み具合を見られるように、インストール中だけWindowsの画面が表示されます。終わるとWindowsは自動で停止します。

インストールが終わったら、アプリメニューの「LINE (winpod)」、または次のコマンドで起動します。

```bash
winpod
```

初回はLINEにログインしてください。「自動ログイン」にチェックを入れておくと、次からはログイン不要です。

## 使い方

| コマンド | 内容 |
|---|---|
| `winpod` / `winpod run` | LINEのウィンドウを開く（Windowsが止まっていれば起動する） |
| `winpod stop` | Windowsを一時停止する（メモリの中身を保存。次の `winpod` で数秒で再開） |
| `winpod shutdown` | Windowsをシャットダウンする |
| `winpod status` | 状態を表示 |
| `winpod doctor` | 必要なものが揃っているか診断 |
| `winpod install` | Windows と LINE を自動でインストール |
| `winpod setup` | ISOのダウンロード・仮想ディスクの作成・無人インストールの準備だけを行う（`install` の前半） |
| `winpod fetch` | Windows のISOのダウンロードだけを行う |
| `winpod reset` | VMを削除して作り直す（ISOは残す） |
| `winpod desktop` | Windowsのデスクトップ全体を開く（トラブル調査や、アプリの設定を調べるとき用） |
| `winpod screenshot` | VMの画面をPNGに保存（トラブル調査用） |
| `winpod mics` | マイクの一覧（使うマイクを `WINPOD_MIC_DEVICE` で選ぶ用） |
| `winpod add <名前>` | このWindowsにアプリを追加で入れる（「LINE以外のアプリで使う」を参照） |
| `winpod google-ime` | Google日本語入力を入れ、Linux側のMozcの設定・辞書を移す（Googleの利用規約に同意して使うソフトです） |
| `winpod tune` | 時刻合わせと軽量化の設定（古いVM向け。新しく作ったVMには最初から入っています） |
| `winpod log` | ログを表示（`winpod log focus` でフォーカスの出入りと日本語入力の状態、`winpod log status` でWindows側の状態） |

- LINEのウィンドウを閉じても、Windowsの中ではLINEが動き続けます（通知を受け取るには、ウィンドウを開いたままにしてください）
- `WINPOD_SHARE_FOLDERS` に書いたフォルダは、Windowsの「PC」の中に「（フォルダ名） (\\tsclient)」として出ます。LINEでファイルを送るときや保存するときに選んでください
- Linuxのファイラーからのドラッグ＆ドロップや、ファイルのコピー＆貼り付けでは送れません（リモートデスクトップの仕組み上、LINEが受け付けないため）
- PCを終了するときは `winpod stop` でWindowsを一時停止してください。次に `winpod` を実行すると、Windowsの起動を待たずに数秒で戻ります

## 設定

`~/.config/winpod/config` に `KEY=VALUE` の形で書きます（環境変数でも指定できます）。

```bash
WINPOD_APP=line               # 動かすアプリ（「LINE以外のアプリで使う」を参照）
WINPOD_RAM=3072               # VMのメモリ(MB)
WINPOD_CPUS=4                 # VMのCPU数
WINPOD_DISK_GB=64             # 仮想ディスクの大きさ(GB)
WINPOD_WINDOW_SIZE=1000x900   # 最初に開くウィンドウの大きさ
WINPOD_MIC_DEVICE=alsa_input.usb-...   # 使うマイク（空ならLinuxの既定。一覧は winpod mics）
WINPOD_SPEAKER_DEVICE=alsa_output...   # 使うスピーカー（空ならLinuxの既定）
WINPOD_ECHO_CANCEL=off        # on で、通話で、スピーカーの音をマイクが拾って相手に返す（ハウリング）のを Linux 側で取り除く（PipeWire の echo-cancel。下の注意を参照）
WINPOD_SCROLL_LOCAL=on        # スクロールの向きを Linux と同じにする（FreeRDP の設定 UseLocalMouseScrollDirection を書く）
WINPOD_KEYBOARD=auto          # キーボード配列: jp / us / Windowsの配列ID（例 0x00000407）/ auto（Linuxの設定から）
WINPOD_TIMEZONE=auto          # Windowsのタイムゾーン名（例 "Tokyo Standard Time"）/ auto（Linuxの設定から。インストール時だけ使う）
WINPOD_LANG=ja-JP             # Windowsの言語と地域（ISOの言語と同じにする）
WINPOD_WIN_THEME=auto         # Windowsの色: auto（Linux＝GNOMEの color-scheme に合わせる）/ dark / light / keep（変えない）。次の winpod で反映
WINPOD_WIN_AUTO_DND=off       # off: 「応答不可」を自動でオンにする条件（全画面・ゲーム・画面の複製・更新後1時間）を切る / keep: 変えない
WINPOD_WIN_PAGEFILE=off       # Windowsのページファイルを無効にする（SSDへの書き込みを減らす。変更後は winpod tune）
WINPOD_SHIFT0_TILDE=on        # Shift+0 で「~」（Linuxの日本語配列と同じ）
WINPOD_IME_TOGGLE_KEYS=lshift-tap,ctrl-colon   # 日本語入力オン/オフの追加キー（左Shift単独押し / Ctrl+:）
WINPOD_SHARE_FOLDERS=~/Downloads,~/Pictures   # Windowsに見せるフォルダ（カンマ区切り。「名前=パス」で表示名も指定可。次の winpod で反映）
WINPOD_CLIP_IMAGE=on          # コピーした画像をLINEに貼れるようにする（既定で有効。python3-xlib と python3-gi が必要）
WINPOD_MOZC_KEYS=on           # 日本語入力中の Ctrl+. / Ctrl+, をカタカナ / 英数 変換にする（Mozcでこの割り当てを使っている人向け）
WINPOD_ISO=/path/to/Win11_Japanese_x64.iso   # 手元のISOを使う
WINPOD_PRODUCT_KEY=XXXXX-XXXXX-XXXXX-XXXXX-XXXXX
WINPOD_IMAGE_NAME="Windows 11 Pro"           # 複数エディション入りISOのとき
```

## LINE以外のアプリで使う（試験的）

winpod は、LINE以外のWindowsアプリにも使えます（LINE以外での動作はまだ十分に試していません）。アプリの情報は「プロファイル」という設定ファイルに書きます（LINEのプロファイルは winpod に組み込まれています）。

使い方は2通りあります。

| | 1つのWindowsで切り替える（おすすめ） | アプリごとにWindowsを分ける |
|---|---|---|
| 入れ方 | `winpod add <名前>` | `WINPOD_HOME` を変えて `winpod install` |
| 同時に表示できるアプリ | 1つ（切り替えると、前のアプリは最小化されて後ろで動き続ける） | Windowsの数だけ |
| 追加で必要なもの | ほぼ無し（アプリの分のディスクだけ） | Windowsのインストール（30分ほど）、ディスク 約20GB、同時に動かすぶんのメモリ（3GB程度）、評価版でなければWindowsのライセンス |

winpod は「Windowsの画面そのもの」をアプリのウィンドウとして見せる仕組みなので、1つのWindowsから同時に表示できるアプリは1つだけです。ふだんは切り替えて使い、どうしても2つを並べて使いたいときだけWindowsを分けてください。

### 1つのWindowsで切り替える（例：メモ帳を `notepad` という名前で使う）

1. [`apps/example.conf`](apps/example.conf) を `~/.config/winpod/apps/notepad.conf` にコピーし、インストーラのURL・起動するプログラム・プロセス名などを書き換えます（書き方は下の「プロファイルの書き方」）
2. 今のWindowsにアプリを入れます。ウィンドウに案内の窓が出たら「OK」、続くWindowsの確認画面で「はい」を押してください

```bash
winpod add notepad
```

3. アプリメニューとDockに出します（任意）

```bash
./install.sh --app notepad メモ帳
```

4. メニューから起動するか、次のコマンドで切り替えます。LINEに戻すときは、LINEのメニュー項目か `winpod` で戻ります

```bash
WINPOD_APP=notepad winpod
```

- 切り替えると、前のアプリ（LINEなど）は閉じずに最小化され、Windowsの中で動き続けます。LINEの通知も届き、DockのLINEのアイコンが目立ちます
- `winpod stop` や `winpod shutdown` は、どのアプリから実行しても、Windows全体が一時停止・シャットダウンします

### アプリごとにWindowsを分ける

プロファイルを書いたら（上の手順1）、`WINPOD_HOME` に別の場所を指定してインストールします。

```bash
WINPOD_APP=notepad WINPOD_HOME=~/.local/share/winpod-notepad winpod install
```

```bash
./install.sh --app notepad メモ帳 --separate
```

起動やほかのコマンドも、同じく `WINPOD_APP` と `WINPOD_HOME` を付けて実行します（メニュー項目からなら付けなくて大丈夫です）。ISO（約5GB）は、`WINPOD_ISO=~/.local/share/winpod/windows11-ja.iso` のように指定すれば、LINEのものを使い回せます。

### プロファイルの書き方

プロファイルは `KEY="値"` の形のテキストファイルです。項目の説明は [`apps/example.conf`](apps/example.conf) にもあります。

| 項目 | 必須 | 内容 | 調べ方 |
|---|---|---|---|
| `APP_NAME` | ○ | 表示名（ウィンドウのタイトルやメッセージに使う） | 好きな名前 |
| `APP_LAUNCHER` | ○ | 起動するプログラムのパス。`%LOCALAPPDATA%` などWindowsの環境変数が使える | アプリのショートカットを右クリック →「プロパティ」の「リンク先」 |
| `APP_PROCESS` | ○ | プロセス名（`.exe` を除く。複数ならカンマ区切り） | Windowsのタスク マネージャーの「詳細」タブの名前 |
| `APP_INSTALLER_URL` |  | インストーラのダウンロードURL（Windowsに最初から入っているアプリなら空） | アプリの公式サイトのダウンロードリンク。ダウンローダーではなく、インストーラ本体のURLが確実 |
| `APP_INSTALLER_ARGS` |  | 無人インストールの引数 | インストーラの種類による。NSIS製は `/S`、Inno Setup製は `/VERYSILENT /SUPPRESSMSGBOXES`、MSI（URLが `.msi`）は `/qn`（自動で `msiexec /i` で実行します）。公式の説明があればそれに従う |
| `APP_WINDOW_TITLE` |  | 画面に合わせるメインのウィンドウのタイトル。空なら、タイトルのあるウィンドウのうち一番大きいもの | ポップアップまで画面いっぱいになってしまうときに、メインのウィンドウのタイトルを書く |
| `APP_FIT` |  | `always` / `once` / `off`（下を参照） | |
| `APP_APPX` |  | ストアアプリ（パッケージアプリ）としても登録されるアプリの、マイク・カメラの許可を出すパッケージ名（例：`*LINE*`） | PowerShell で `Get-AppxPackage` の一覧に出る名前 |
| `APP_STOP_PROCESSES` |  | `winpod google-ime` の後に再起動するプロセス（空なら `APP_PROCESS`） | |

値を調べるには、`winpod desktop` でWindowsのデスクトップ全体を開くと、タスク マネージャーやエクスプローラーを使えて便利です。無人インストールがうまくいかなかったときは、インストーラがWindowsのデスクトップに置かれるので、`winpod desktop` から手動でインストールできます。

### ウィンドウの合わせ方

- ウィンドウの合わせ方は、プロファイルの `APP_FIT` で選べます。`always`（いつも画面いっぱい。LINEの既定）、`once`（最初に1回だけ合わせ、後は自分で動かす）、`off`（合わせない）

## Windowsのライセンスについて

- 既定では、Microsoftが無償で公開している **Windows 11 Enterprise LTSC 評価版（日本語）** を使います。ただしこの評価版は**すでに期限切れ**で、Windowsが約1時間ごとに自動でシャットダウンします。お試し用と考えてください
- 常用するには、**Windows 11 Pro** のライセンスを用意し、Microsoft公式サイトの日本語ISOとプロダクトキーを上の設定に書いてから `winpod install` を実行してください
- **Windows 11 Home は使えません**（リモートデスクトップで接続される側になれないため）

## データの場所

| 場所 | 中身 |
|---|---|
| `~/.local/share/winpod/` | 仮想ディスク・ISOなど（ここを消すとVMごと消えます） |
| `/run/user/<ユーザー番号>/winpod/` | ログと、Windows側の状態（メモリ上に置くので、SSDに書き込まず、ログアウトや再起動で消えます） |
| `~/.local/share/winpod/winpass` | VM内のWindowsアカウントのパスワード（インストールごとにランダム生成、本人のみ読み取り可） |
| `~/.local/share/winpod/share/` | Windowsから `\\tsclient\winpod` として見えるフォルダ（常駐スクリプトの更新用） |
| `~/.config/winpod/config` | 設定 |
| `~/.config/winpod/apps/` | LINE以外のアプリのプロファイル |

## うまく動かないとき

- **ウィンドウが枠だけ・真っ黒**：もう一度 `winpod` を実行して接続し直してください
- **Windowsが起動しない**：`winpod screenshot` で画面を確認できます。`winpod log` でログも見られます
- **音が出ない・マイクが使えない**：LINEの 設定 → 通話 で、スピーカーとマイクが「リモート オーディオ」になっているか確認してください
- **LINEの音が小さい**：Windows側の音量はすべて最大になっています。Linuxの「設定」→「サウンド」で、出力の音量と、アプリごとの音量の「FreeRDP」を上げてください。通話中にほかの音が小さくなるWindowsの機能は、winpod が切ってあります
- **LINEで貼り付けや右クリックのメニューが効かない**：Linuxのファイラーでファイルをコピーした直後だと、クリップボードの中身がLINEの受け付けない形になっています。文字や画像をコピーし直してください
- **Windows Update のあとに起動しなくなった**：通常起動ではセキュアブートを使わない設定にしてあるので、`winpod shutdown` のあと `winpod` で起動し直してください（`winpod stop` は一時停止なので、起動し直しにはなりません）
- **キーボードの記号がずれる**：`WINPOD_KEYBOARD` で配列（`jp` / `us` など）を指定して、`winpod` でウィンドウを開き直してください

## セキュリティについて

- RDP は `127.0.0.1` にだけ開くため、ネットワークの外からは接続できません
- VM内のWindowsアカウントのパスワードはインストールごとにランダムに作られ、本人だけが読めるファイルに保存されます（同じPCの別のユーザーから接続されないようにするため）。FreeRDPにはコマンドの引数ではなく、本人しか読めない環境変数で渡します
- Windowsとの共有フォルダは、既定では `~/.local/share/winpod/share/` だけです。`WINPOD_SHARE_FOLDERS` に書いたフォルダは、Windows（とLINE）から読み書きできるようになります。ホーム全体ではなく、必要なフォルダだけを書いてください

## アンインストール

```bash
winpod shutdown
```

```bash
./install.sh --uninstall
```

これでコマンドとメニュー項目が消えます。Windowsとそのデータ（仮想ディスクなど）も消す場合は、`~/.local/share/winpod`（LINE以外のアプリは `~/.local/share/winpod-<名前>`）を削除してください。設定は `~/.config/winpod` にあります。

## ライセンス

[MIT License](LICENSE)

## 通話のハウリング（WINPOD_ECHO_CANCEL）
ノートPCの内蔵マイクとスピーカーで通話すると、相手の声をマイクが拾って返し、ハウリングすることがあります。`WINPOD_ECHO_CANCEL=on` にすると、Linux 側（PipeWire の echo-cancel）でエコーを取り除いてから Windows に送ります。

注意: マイクとスピーカーが別々の時計（PipeWire のドライバー）で動いていると、エコー除去の突き合わせがずれて音が大きく割れます（`pw-top` でエコー除去の行の ERR が増え続けます）。
同じサウンドカードのマイクとスピーカーなら、WirePlumber の設定で両方に同じ `node.group` を付けると同じ時計で動きます。例（`~/.config/wireplumber/wireplumber.conf.d/51-audio-group.conf`。`pci-0000_00_1f.3` は `wpctl status` と `pw-cli i <番号>` の node.name で調べて置き換える）:

```
monitor.alsa.rules = [
  {
    matches = [ { node.name = "~alsa_(input|output)\\.pci-0000_00_1f\\.3\\..*" } ]
    actions = { update-props = { node.group = "internal-audio" } }
  }
]
```

書いたら `systemctl --user restart wireplumber` し、LINE を開き直します。
