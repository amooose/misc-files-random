@echo off
setlocal EnableExtensions DisableDelayedExpansion
title RFG Co-op Update
rem Double-click to update. --check compares only. --restore swaps back the last DLL.
rem --quiet skips the final keypress and is suitable for use from a launcher.
set "RFG_UPDATE_DIR=%~dp0"
set "RFG_ACTION=update"
set "RFG_WAIT=1"
if /i "%~1"=="--check" set "RFG_ACTION=check"
if /i "%~1"=="--restore" set "RFG_ACTION=restore"
if /i "%~1"=="--quiet" set "RFG_WAIT="
if /i "%~2"=="--quiet" set "RFG_WAIT="
echo RFG Co-op  -  amooose/misc-files-random
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command ^
  "$ErrorActionPreference='Stop'; $ProgressPreference='SilentlyContinue';" ^
  "$dir=$env:RFG_UPDATE_DIR; $dll=Join-Path $dir 'dinput8.dll'; $backup=$dll+'.rfgcoop.bak'; $temp=$null;" ^
  "function Get-BlobId([byte[]]$bytes) {" ^
  "  $header=[Text.Encoding]::ASCII.GetBytes('blob '+$bytes.Length+[char]0);" ^
  "  $hash=[Security.Cryptography.SHA1]::Create();" ^
  "  try { [void]$hash.TransformBlock($header,0,$header.Length,$header,0); [void]$hash.TransformFinalBlock($bytes,0,$bytes.Length); return [BitConverter]::ToString($hash.Hash).Replace('-','').ToLowerInvariant() } finally { $hash.Dispose() }" ^
  "};" ^
  "function Assert-CoopDll([byte[]]$bytes) {" ^
  "  if ($bytes.Length -lt 65536 -or $bytes.Length -gt 16777216 -or $bytes[0] -ne 77 -or $bytes[1] -ne 90) { throw 'Unexpected DLL size or format.' };" ^
  "  $offset=[BitConverter]::ToInt32($bytes,60);" ^
  "  if ($offset -lt 64 -or $offset -gt $bytes.Length-26 -or [BitConverter]::ToUInt32($bytes,$offset) -ne 17744 -or [BitConverter]::ToUInt16($bytes,$offset+4) -ne 332 -or !([BitConverter]::ToUInt16($bytes,$offset+22) -band 8192)) { throw 'Expected a 32-bit Windows DLL.' };" ^
  "  $text=[Text.Encoding]::ASCII.GetString($bytes);" ^
  "  if (!$text.Contains('rfgcoop.ini') -or !$text.Contains('DirectInput8Create')) { throw 'Unrecognized dinput8.dll. Back up any other mod before installing RFG Co-op.' }" ^
  "};" ^
  "function Read-CoopDll($path) {" ^
  "  $file=Get-Item -LiteralPath $path -Force;" ^
  "  if ($file.Length -gt 16777216 -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Unexpected file or link. Update cancelled.' };" ^
  "  $data=[IO.File]::ReadAllBytes($path); Assert-CoopDll $data; return ,$data" ^
  "};" ^
  "function Assert-GameClosed { if (Get-Process -Name rfg -ErrorAction SilentlyContinue) { throw 'Close Red Faction Guerrilla before updating.' } };" ^
  "try {" ^
  "  if (![IO.File]::Exists($dll)) { throw 'Place Update-Coop.bat beside the installed co-op dinput8.dll.' };" ^
  "  $local=Get-BlobId (Read-CoopDll $dll);" ^
  "  if ($env:RFG_ACTION -eq 'restore') {" ^
  "    if (![IO.File]::Exists($backup)) { throw 'No previous co-op DLL found.' };" ^
  "    $data=Read-CoopDll $backup; $wanted=Get-BlobId $data" ^
  "  } else {" ^
  "    Write-Host 'Checking GitHub for the latest DLL...';" ^
  "    [Net.ServicePointManager]::SecurityProtocol=[Net.SecurityProtocolType]::Tls12;" ^
  "    $api='https://api.github.com/repos/amooose/misc-files-random';" ^
  "    $options=@{UseBasicParsing=$true; TimeoutSec=30; UserAgent='RFG-Coop-Updater'; Headers=@{Accept='application/vnd.github+json';'Cache-Control'='no-cache'}};" ^
  "    $listing=Invoke-RestMethod -Uri ($api+'/contents/RFG-Coop?ref=main') @options;" ^
  "    $entry=@($listing | Where-Object { $_.path -ceq 'RFG-Coop/dinput8.dll' -and $_.type -eq 'file' });" ^
  "    if ($entry.Count -ne 1 -or $entry[0].sha -cnotmatch '^[0-9a-f]{40}$' -or $entry[0].size -lt 65536 -or $entry[0].size -gt 16777216) { throw 'GitHub returned no valid co-op release.' };" ^
  "    $wanted=$entry[0].sha;" ^
  "    if ($local -eq $wanted) { Write-Host 'Already up to date.'; exit 0 };" ^
  "    if ($env:RFG_ACTION -eq 'check') { Write-Host 'An update is available.'; exit 0 };" ^
  "    Assert-GameClosed; Write-Host 'Downloading the new co-op DLL...';" ^
  "    $blob=Invoke-RestMethod -Uri ($api+'/git/blobs/'+$wanted) @options;" ^
  "    if ($blob.encoding -ne 'base64' -or $blob.sha -ne $wanted) { throw 'Invalid GitHub download.' };" ^
  "    $data=[Convert]::FromBase64String($blob.content);" ^
  "    if ($data.Length -ne $entry[0].size) { throw 'Download size mismatch.' }" ^
  "  };" ^
  "  Assert-GameClosed; Assert-CoopDll $data;" ^
  "  if ([IO.File]::Exists($backup)) { $null=Read-CoopDll $backup };" ^
  "  $candidate=Join-Path $dir ([IO.Path]::GetRandomFileName());" ^
  "  $stream=[IO.File]::Open($candidate,'CreateNew','Write','None'); $temp=$candidate;" ^
  "  try { $stream.Write($data,0,$data.Length) } finally { $stream.Dispose() };" ^
  "  if ((Get-BlobId (Read-CoopDll $temp)) -ne $wanted) { throw 'File verification failed.' };" ^
  "  if ((Get-BlobId (Read-CoopDll $dll)) -ne $local) { throw 'Installed DLL changed during update. Try again.' };" ^
  "  Assert-GameClosed; [IO.File]::Replace($temp,$dll,$backup); $temp=$null;" ^
  "  Write-Host ('Installed co-op DLL '+$wanted.Substring(0,10)+'. Previous DLL saved as dinput8.dll.rfgcoop.bak.')" ^
  "} catch { Write-Host ('Update stopped. '+$_.Exception.Message) -ForegroundColor Red; exit 1 } finally { if ($temp -and [IO.File]::Exists($temp)) { [IO.File]::Delete($temp) } }"
set "RFG_RESULT=%ERRORLEVEL%"
if defined RFG_WAIT pause
exit /b %RFG_RESULT%
