# ttlrun — Webページのボタンから Tera Term の login.ttl を実行する

```
[自社サイトのボタン] → ttlrun://server01
   → run-ttl.ps1 がホスト名を検証
   → ttpmacro.exe login.ttl server01   （マクロ内では param2 = server01）
```

## ファイル

| ファイル | 役割 |
|---|---|
| `run-ttl.ps1` | 本体。先頭に設定（許可ホスト・ttpmacro.exe の場所） |
| `login.ttl` | Tera Term マクロ |
| `install.ps1` | `ttlrun://` を登録（最初に1回。管理者不要） |
| `uninstall.ps1` | 登録解除 |
| `set-autolaunch-policy.ps1` | 自社サイトだけ確認ダイアログを省略（管理者・任意） |
| `sample.html` | 自社サイトに置くボタンの見本 |

実行に必要なのは `run-ttl.ps1` と `login.ttl` の2つ。必ず同じフォルダに置いてください。

## セットアップ

1. フォルダを `C:\tools\ttlrun\` などに置く
2. `run-ttl.ps1` 先頭の `$AllowedHosts` に接続先を書く
3. 登録する
   ```
   powershell -ExecutionPolicy Bypass -File C:\tools\ttlrun\install.ps1
   ```
4. テスト: `Win + R` → `ttlrun://server01`
5. 自社サイトに `<a href="ttlrun://server01">…</a>` を置く

※ フォルダを移動したら install.ps1 を再実行してください。

## 確認ダイアログを自社サイトだけ省略する（任意）

管理者 PowerShell で：

```
powershell -ExecutionPolicy Bypass -File .\set-autolaunch-policy.ps1 -Origins 'https://intra.example.co.jp'
```

他サイトから呼ばれた場合は従来どおりダイアログが出ます。
ドメイン環境ならグループポリシーの「AutoLaunchProtocolsFromOrigins」で配布する方が確実です。
値: `[{"protocol":"ttlrun","allowed_origins":["https://intra.example.co.jp"]}]`

## セキュリティ

- `ttlrun://` はどのサイトからでも呼べるため、**接続先は許可リスト方式**
  （自由入力だと偽サーバーへ接続させてパスワードを入力させる攻撃が可能になる）
- ホスト名は英数字・ドット・ハイフンのみ（Tera Term オプションの注入を防ぐ）

## ログ

`%LOCALAPPDATA%\ttlrun\ttlrun.log`（エラー時はメッセージボックスも表示）
