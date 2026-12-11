@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
title Antigravity CLI 1.5.29 Eligibility Patcher (One-Click Install)
color 0B
pushd "%~dp0" >nul 2>&1

set "TARGET=%USERPROFILE%\.gemini\bin\antigravity.exe"

echo ===================================================
echo   Antigravity CLI 1.5.29 一键安装工具 (Windows x64)
echo ===================================================
echo.

if not exist "%TARGET%" (
    echo [ERROR] 找不到 antigravity.exe，请确保已安装 Antigravity CLI 1.5.29。
    pause
    exit /b 1
)

echo [提示] 正在检查文件状态并安装补丁，请不要关闭窗口...
echo.

"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -Command ^
    "$ErrorActionPreference = 'Stop';" ^
    "$src = [System.Environment]::ExpandEnvironmentVariables('%TARGET%');" ^
    "$bak = $src + '.bak';" ^
    "$offsetA = 0x03BBEB68;" ^
    "$offsetB = 0x03BBEE80;" ^
    "$srcStream = $null; $outStream = $null; $sha = $null; $tmp = $null; $ownTemp = $false; $result = 1;" ^
    "try {" ^
    "    Write-Host '[1/4] 正在校验文件特征...';" ^
    "    $srcStream = [System.IO.File]::Open($src, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::Read);" ^
    "    $sha = [System.Security.Cryptography.SHA256]::Create();" ^
    "    $actualHash = [BitConverter]::ToString($sha.ComputeHash($srcStream)).Replace('-', '');" ^
    "    Write-Host ('当前文件 SHA-256: ' + $actualHash);" ^
    "    $srcStream.Position = $offsetA;" ^
    "    if ($srcStream.ReadByte() -ne 0x48 -or $srcStream.ReadByte() -ne 0x85 -or $srcStream.ReadByte() -ne 0xC0) { throw '偏移 A 特征不匹配，可能已经是补丁版或版本错误。' };" ^
    "    $srcStream.Position = $offsetB;" ^
    "    if ($srcStream.ReadByte() -ne 0x48 -or $srcStream.ReadByte() -ne 0x85 -or $srcStream.ReadByte() -ne 0xC0) { throw '偏移 B 特征不匹配，可能已经是补丁版或版本错误。' };" ^
    "    Write-Host '✅ 原版特征校验通过。';" ^
    "    Write-Host '[2/4] 正在关闭后台进程并备份...';" ^
    "    Stop-Process -Name antigravity -ErrorAction SilentlyContinue; Stop-Process -Name agy -ErrorAction SilentlyContinue; Start-Sleep -Milliseconds 500;" ^
    "    if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $src -Destination $bak -Force; };" ^
    "    Write-Host '[3/4] 正在生成补丁并校验完整性...';" ^
    "    $tmp = Join-Path (Split-Path $src) ('.antigravity-patched-' + [Guid]::NewGuid().ToString('N') + '.tmp');" ^
    "    $outStream = [System.IO.File]::Open($tmp, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::ReadWrite, [System.IO.FileShare]::None);" ^
    "    $ownTemp = $true;" ^
    "    $srcStream.Position = 0; $srcStream.CopyTo($outStream);" ^
    "    [byte[]]$replacement = 0x31,0xC0,0x90;" ^
    "    $outStream.Position = $offsetA; $outStream.Write($replacement, 0, 3);" ^
    "    $outStream.Position = $offsetB; $outStream.Write($replacement, 0, 3);" ^
    "    $outStream.Flush($true);" ^
    "    $outStream.Dispose(); $outStream = $null; $srcStream.Dispose(); $srcStream = $null;" ^
    "    Write-Host '[4/4] 正在覆盖原文件...';" ^
    "    $rollback = $src + '.rollback-' + [Guid]::NewGuid().ToString('N') + '.bak';" ^
    "    [System.IO.File]::Replace($tmp, $src, $rollback);" ^
    "    $ownTemp = $false;" ^
    "    Write-Host '✅ 安装成功！现在您可以直接使用 antigravity 命令了。' -ForegroundColor Green;" ^
    "    $result = 0;" ^
    "} catch {" ^
    "    Write-Host ('[错误] ' + $_.Exception.Message) -ForegroundColor Red;" ^
    "} finally {" ^
    "    if ($null -ne $outStream) { $outStream.Dispose() };" ^
    "    if ($null -ne $srcStream) { $srcStream.Dispose() };" ^
    "    if ($null -ne $sha) { $sha.Dispose() };" ^
    "    if ($ownTemp -and $null -ne $tmp) { try { Remove-Item -LiteralPath $tmp -Force -ErrorAction Stop } catch {} };" ^
    "};" ^
    "exit $result"

set "RESULT=%ERRORLEVEL%"
popd
echo.
if not "%RESULT%"=="0" ( echo [失败] 安装未完成，请检查原文件及备份状态。 ) else ( echo [完成] 你现在可以在命令行进行测试了。 )
pause
exit /b %RESULT%