<#
  Chrome / Edge のポリシー AutoLaunchProtocolsFromOrigins を設定し、
  指定した自社サイトから ttlrun:// を呼んだときだけ確認ダイアログを省略する。
  他のサイトから呼ばれた場合は従来どおりダイアログが出る。

  ※ 管理者権限で実行すること。
  ※ 既存の AutoLaunchProtocolsFromOrigins の値は上書きされる。

  設定: powershell -ExecutionPolicy Bypass -File .\set-autolaunch-policy.ps1 -Origins 'https://intra.example.co.jp'
  解除: powershell -ExecutionPolicy Bypass -File .\set-autolaunch-policy.ps1 -Remove
#>
param(
    [string[]]$Origins,
    [switch]$Remove
)
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) { throw '管理者として実行してください。' }

$policyKeys = @(
    'HKLM:\SOFTWARE\Policies\Microsoft\Edge',
    'HKLM:\SOFTWARE\Policies\Google\Chrome'
)
$valueName = 'AutoLaunchProtocolsFromOrigins'

if ($Remove) {
    foreach ($k in $policyKeys) {
        if (Test-Path $k) { Remove-ItemProperty -Path $k -Name $valueName -ErrorAction SilentlyContinue }
    }
    Write-Host 'ポリシーを削除しました。ブラウザを再起動してください。'
    return
}

if (-not $Origins) { throw '-Origins に自社サイトのオリジン（例: https://intra.example.co.jp）を指定してください。' }

$json = ConvertTo-Json -Compress -Depth 3 -InputObject @(
    [ordered]@{ protocol = 'ttlrun'; allowed_origins = @($Origins) }
)

foreach ($k in $policyKeys) {
    if (-not (Test-Path $k)) { New-Item -Path $k -Force | Out-Null }
    New-ItemProperty -Path $k -Name $valueName -Value $json -PropertyType String -Force | Out-Null
    Write-Host "設定: $k\$valueName = $json"
}
Write-Host 'ブラウザを再起動し、edge://policy または chrome://policy で反映を確認してください。'
