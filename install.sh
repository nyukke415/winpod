#!/usr/bin/env bash
# winpod を ~/.local/bin に入れ、アプリメニューに項目を登録する
#   ./install.sh                         インストール (LINE の項目「LINE (winpod)」を登録)
#   ./install.sh --app <名前> [表示名] [--separate]
#                                        LINE以外のアプリの項目を登録 (~/.config/winpod/apps/<名前>.conf を使う)。
#                                        既定はLINEと同じWindowsを使う (先に winpod add <名前> で入れておく)。
#                                        --separate を付けると、そのアプリ専用のWindows (~/.local/share/winpod-<名前>) を使う
#   ./install.sh --uninstall             ランチャーとメニュー項目を削除 (VMのデータは残す)
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
APP_DIR="$DATA/applications"
ICON_DIR="$DATA/icons/hicolor/scalable/apps"

refresh() { command -v update-desktop-database >/dev/null && update-desktop-database "$APP_DIR" 2>/dev/null || true; }

if [[ "${1:-}" == "--uninstall" ]]; then
  rm -f "$BIN_DIR/winpod" "$ICON_DIR/winpod.svg"
  for f in "$APP_DIR"/winpod-*.desktop; do [[ -L $f ]] || rm -f "$f"; done   # 自分で管理しているリンクは残す
  refresh
  echo "ランチャーとメニュー項目を削除しました。VM(Windowsとデータ)も消す場合は先に 'winpod reset' を実行するか、"
  echo "$DATA/winpod (LINE以外のアプリは $DATA/winpod-<名前>) を削除してください。"
  exit 0
fi

# メニュー項目を作る: desktop_entry <アプリ名> <表示名> <説明> <追加の環境変数(空可)> <カテゴリ>
desktop_entry() {
  local app="$1" name="$2" comment="$3" envs="$4" cats="$5" exe="$BIN_DIR/winpod"
  # 自分で管理している項目 (設定リポジトリなどへのシンボリックリンク) は書き換えない
  if [[ -L $APP_DIR/winpod-$app.desktop ]]; then
    echo "メニュー項目は自分で管理しているものを使います: $APP_DIR/winpod-$app.desktop"; return 0
  fi
  [[ -n $envs ]] && exe="env $envs $BIN_DIR/winpod"
  cat >"$APP_DIR/winpod-$app.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=$name
Comment=$comment
Exec=$exe run
Icon=winpod
Terminal=false
Categories=$cats
StartupWMClass=winpod-$app
Actions=CameraOn;CameraOff;Stop;Shutdown;Doctor;

[Desktop Action CameraOn]
Name=カメラをWindowsで使う (通話用)
Exec=$exe camera on

[Desktop Action CameraOff]
Name=カメラをLinuxに戻す
Exec=$exe camera off

[Desktop Action Stop]
Name=一時停止 (次回は数秒で再開)
Exec=$exe stop

[Desktop Action Shutdown]
Name=Windowsをシャットダウン
Exec=$exe shutdown

[Desktop Action Doctor]
Name=診断 (ターミナル)
Exec=$exe doctor
Terminal=true
DESKTOP
  echo "メニューに登録しました: $APP_DIR/winpod-$app.desktop"
}

mkdir -p "$BIN_DIR" "$APP_DIR" "$ICON_DIR"

if [[ "${1:-}" == "--app" ]]; then
  app="${2:?アプリ名を指定してください (例: ./install.sh --app notepad メモ帳)}"
  label="$app"; separate=0
  for a in "${@:3}"; do [[ $a == --separate ]] && separate=1 || label="$a"; done
  if (( separate )); then
    desktop_entry "$app" "$label (winpod)" "Windowsアプリを仮想マシンで動かす (winpod)" \
      "WINPOD_APP=$app WINPOD_HOME=$DATA/winpod-$app" "Utility;"
    echo "初回は次のコマンドで、このアプリ専用のWindowsとアプリを入れてください:"
    echo "  WINPOD_APP=$app WINPOD_HOME=$DATA/winpod-$app winpod install"
  else
    desktop_entry "$app" "$label (winpod)" "Windowsアプリを仮想マシンで動かす (winpod)" "WINPOD_APP=$app" "Utility;"
    echo "まだなら、次のコマンドでアプリをWindowsに入れてください:"
    echo "  winpod add $app"
  fi
  refresh
  exit 0
fi

install -m 755 "$SRC_DIR/winpod" "$BIN_DIR/winpod"
install -m 644 "$SRC_DIR/winpod.svg" "$ICON_DIR/winpod.svg"
desktop_entry line "LINE (winpod)" "Windows版LINEを仮想マシンで動かす (winpod)" "" "Network;InstantMessaging;Chat;"

# 旧名 linevm で入れたランチャーとメニュー項目を片付ける (VMのデータは winpod が初回起動時に引き継ぐ)
if [[ -e $BIN_DIR/linevm || -e $APP_DIR/linevm.desktop ]]; then
  rm -f "$BIN_DIR/linevm" "$APP_DIR/linevm.desktop" "$ICON_DIR/linevm.svg"
  echo "旧名 linevm のランチャーを削除しました (データと設定は winpod がそのまま引き継ぎます)"
fi
refresh

echo "インストールしました: $BIN_DIR/winpod"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo "※ $BIN_DIR が PATH に入っていません。~/.bashrc 等に追加してください:"
     echo "   export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac
echo
echo "次のステップ:"
echo "  1. winpod doctor     # 必要なものの確認"
echo "  2. winpod install    # Windows と LINE を自動でインストール (ISOのダウンロードを含め数十分)"
echo "  3. アプリメニューの「LINE (winpod)」または 'winpod' で起動"
