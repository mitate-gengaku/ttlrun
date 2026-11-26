<#
  ttlrun:// を現在のユーザーに登録する（管理者権限不要）。
  実行: powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
$ErrorActionPreference = 'Stop'

$runner = Join-Path $PSScriptRoot 'run-ttl.ps1'
if (-not (Test-Path $runner)) { throw "run-ttl.ps1 が見つかりません: $runner" }

# ダウンロード由来のブロックを解除
Get-ChildItem -Path $PSScriptRoot -Recurse -File | Unblock-File

$key    = 'HKCU:\Software\Classes\ttlrun'
$cmdKey = "$key\shell\open\command"

New-Item -Path $key -Force | Out-Null
Set-ItemProperty -Path $key -Name '(default)' -Value 'URL:ttlrun Protocol'
New-ItemProperty -Path $key -Name 'URL Protocol' -Value '' -PropertyType String -Force | Out-Null

New-Item -Path $cmdKey -Force | Out-Null
$cmd = 'powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}" "%1"' -f $runner
Set-ItemProperty -Path $cmdKey -Name '(default)' -Value $cmd

Write-Host "登録しました: ttlrun://"
Write-Host "  コマンド: $cmd"
Write-Host "テスト: Win+R で ttlrun://server01 を実行してください。"
