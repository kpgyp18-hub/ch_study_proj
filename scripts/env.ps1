$root = Split-Path -Parent $PSScriptRoot
$flutterRoot = Join-Path $root 'flutter'
$sdkRoot = Join-Path $root 'android-sdk'
$jdkDir = Get-ChildItem -Path $root -Directory | Where-Object { $_.Name -like 'jdk-17*' } | Select-Object -First 1

$env:JAVA_HOME = $jdkDir.FullName
$env:ANDROID_HOME = $sdkRoot
$env:ANDROID_SDK_ROOT = $sdkRoot
$env:PATH = "C:\Windows\System32\WindowsPowerShell\v1.0;C:\Program Files\Git\cmd;$($env:JAVA_HOME)\bin;$flutterRoot\bin;$sdkRoot\platform-tools;$sdkRoot\cmdline-tools\latest\bin;$env:PATH"

Write-Host 'Environment loaded for this shell:'
Write-Host "JAVA_HOME=$env:JAVA_HOME"
Write-Host "ANDROID_SDK_ROOT=$env:ANDROID_SDK_ROOT"
Write-Host "FLUTTER_ROOT=$flutterRoot"
