<#
  ttlrun://<ホスト名> で起動され、login.ttl にホスト名を渡して実行する。
  例: ttlrun://server01  →  ttpmacro.exe "login.ttl" "server01"
#>
param([Parameter(Position = 0)][string]$Url)

# ===== 設定 =====
# ttpmacro.exe のフルパス（空なら標準的なインストール先を自動検出）
$TtpmacroPath = ''

# 接続を許可するホスト（ワイルドカード * 可、大文字小文字は区別しない）
$AllowedHosts = @(
    'server01'
    'server02'
    '*.intra.example.co.jp'
    '192.168.10.*'
)
# ================

$ErrorActionPreference = 'Stop'
$MacroPath = Join-Path $PSScriptRoot 'login.ttl'
$LogDir    = Join-Path $env:LOCALAPPDATA 'ttlrun'

function Write-Log([string]$Message) {
    if (-not (Test-Path $LogDir)) { New-Item -ItemType Directory -Path $LogDir -Force | Out-Null }
    '{0:yyyy-MM-dd HH:mm:ss} {1}' -f (Get-Date), $Message |
        Add-Content -Path (Join-Path $LogDir 'ttlrun.log') -Encoding UTF8
}

function Stop-WithError([string]$Message) {
    Write-Log "ERROR: $Message"
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show($Message, 'ttlrun', 'OK', 'Error') | Out-Null
    exit 1
}

Write-Log "called: $Url"

# --- URL からホスト名を取り出す（ttlrun://server01 / ttlrun://server01/） ---
if ($Url -notmatch '^ttlrun:(//)?(?<host>[^/?#]*)/?$') {
    Stop-WithError "不正なURLです: $Url"
}
$hostName = $Matches['host']

# --- 文字種チェック（英数字・ドット・ハイフンのみ。Tera Term オプションの注入を防ぐ） ---
if ($hostName -notmatch '^[A-Za-z0-9](?:[A-Za-z0-9.-]{0,252}[A-Za-z0-9])?$') {
    Stop-WithError "不正なホスト名です: $hostName"
}

# --- 許可リストチェック ---
if (-not ($AllowedHosts | Where-Object { $hostName -like $_ })) {
    Stop-WithError "許可されていないホストです: $hostName"
}

# --- ttpmacro.exe を探す ---
if (-not $TtpmacroPath) {
    $TtpmacroPath = @(
        "$env:ProgramFiles\teraterm5\ttpmacro.exe",
        "${env:ProgramFiles(x86)}\teraterm5\ttpmacro.exe",
        "${env:ProgramFiles(x86)}\teraterm\ttpmacro.exe",
        "$env:ProgramFiles\teraterm\ttpmacro.exe"
    ) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
}
if (-not $TtpmacroPath -or -not (Test-Path -LiteralPath $TtpmacroPath)) {
    Stop-WithError 'ttpmacro.exe が見つかりません。run-ttl.ps1 の $TtpmacroPath を設定してください。'
}

# --- 実行（マクロ内では param2 = ホスト名） ---
Write-Log "run: $hostName"
Start-Process -FilePath $TtpmacroPath `
              -ArgumentList ('"{0}" "{1}"' -f $MacroPath, $hostName) `
              -WorkingDirectory $PSScriptRoot
