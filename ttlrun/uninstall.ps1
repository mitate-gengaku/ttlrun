<#
  ttlrun:// の登録を解除する。
  実行: powershell -ExecutionPolicy Bypass -File .\uninstall.ps1
#>
$key = 'HKCU:\Software\Classes\ttlrun'
if (Test-Path $key) {
    Remove-Item -Path $key -Recurse -Force
    Write-Host "登録を解除しました: ttlrun://"
} else {
    Write-Host "登録されていません。"
}
