@echo off
chcp 936 >nul
setlocal
title The Magister 简体中文汉化补丁 v1.0
cd /d "%~dp0"
set "WANT=383FEBB5FD7A6B4DAA5B57B52AEAB868872CF115A5CE775FF7A70D2442DE19C3"
echo.
echo === The Magister 简体中文汉化补丁 v1.0：生成汉化版 data.win ===
echo.
if not exist "xdelta3decode.exe" goto missing
if not exist "data.win.vcdiff" goto missing
if not exist "data.win" goto nosrc
rem The decode-only xdelta3 program does not check which file it is given as the source, so the
rem copy of data.win must be exactly the Steam original before anything is done with it.
powershell -NoProfile -Command "$h = Get-FileHash -Algorithm SHA256 -LiteralPath 'data.win'; if ($h.Hash -eq '4EC1F44B8EFA3018FA74185AED3A4A51649415C838B32C9FB751C6ADE985D55A') { exit 0 } elseif ($h.Hash -eq '%WANT%') { exit 2 } else { exit 3 }"
if errorlevel 9009 goto nops
if errorlevel 3 goto othersrc
if errorlevel 2 goto already
if errorlevel 1 goto nops
if exist "data.win.生成中" del /f /q "data.win.生成中"
"xdelta3decode.exe" -d -q -s "data.win" "data.win.vcdiff" "data.win.生成中"
if errorlevel 1 goto badsrc
if not exist "data.win.生成中" goto badsrc
powershell -NoProfile -Command "$h = Get-FileHash -Algorithm SHA256 -LiteralPath 'data.win.生成中'; if ($h.Hash -eq '%WANT%') { exit 0 } else { exit 2 }"
if errorlevel 9009 goto nohash
if errorlevel 3 goto nohash
if errorlevel 2 goto badout
if errorlevel 1 goto nohash
move /y "data.win" "data.win.原版备份" >nul
if errorlevel 1 goto badmove1
move /y "data.win.生成中" "data.win" >nul
if errorlevel 1 goto badmove2
echo 完成。
echo 本文件夹里的 data.win 现在是简体中文版；你复制来的原版留作 data.win.原版备份。
echo.
echo 下一步（要替换的只有这一个文件）：
echo   1. 先退出游戏。
echo   2. 把本文件夹里的 data.win 复制到游戏目录，覆盖原来的那个。游戏目录一般是
echo      Steam\steamapps\common\The Magister
echo   3. 照常从 Steam 启动游戏。
echo.
pause
exit /b 0

:missing
echo [错误] 本文件夹里缺少 xdelta3decode.exe 或 data.win.vcdiff，压缩包可能没有解压完整。
echo 请重新完整解压。没有改动任何文件。
echo.
pause
exit /b 1

:nosrc
echo 还没有找到 data.win。请先把游戏目录里的 data.win 复制到本文件夹，再双击本文件。
echo 游戏目录一般是  Steam\steamapps\common\The Magister  。
echo 没有改动任何文件。
echo.
pause
exit /b 1

:othersrc
echo [失败] 你复制来的 data.win 不是本补丁对应的 Steam 英文原版。
echo 常见原因：游戏目录里已经装着一份汉化，或者游戏版本不同。
echo 请先在 Steam 里对游戏“验证游戏文件完整性”，再把游戏目录里新的 data.win 复制到本文件夹。
echo 你复制来的 data.win 没有被改动。
echo.
pause
exit /b 1

:already
echo 本文件夹里的 data.win 已经是简体中文版（上次生成好的）。
echo 直接把它复制到游戏目录即可。想重新生成，请先把游戏目录里的原版 data.win 复制到本文件夹。
echo 没有改动任何文件。
echo.
pause
exit /b 1

:nops
echo [错误] 无法运行 PowerShell 做 SHA-256 核对（很少见），所以没有继续。没有改动任何文件。
echo.
pause
exit /b 1

:badsrc
if exist "data.win.生成中" del /f /q "data.win.生成中"
echo [失败] 差异没能套用，data.win.vcdiff 可能不完整或已损坏。请重新完整解压本补丁；仍然不行，
echo        就重新下载。你复制来的 data.win 没有被改动。
echo.
pause
exit /b 1

:nohash
echo [错误] 无法运行 PowerShell 做最后一步 SHA-256 核对（很少见）。xdelta3 已经套用成功并自行
echo        校验过，结果在 data.win.生成中；愿意跳过 SHA-256 核对的话，把它改名为 data.win 即可。
echo 你复制来的 data.win 没有被改动。
echo.
pause
exit /b 1

:badout
if exist "data.win.生成中" del /f /q "data.win.生成中"
echo [失败] 生成结果的 SHA-256 和本补丁登记的不一致，data.win.vcdiff 可能损坏或被改动过。
echo 请重新下载、解压本补丁后再试。你复制来的 data.win 没有被改动。
echo.
pause
exit /b 1

:badmove1
if exist "data.win.生成中" del /f /q "data.win.生成中"
echo [错误] 无法重命名本文件夹里的文件。请关闭正在使用本文件夹里文件的程序后重试。
echo 本文件夹里的 data.win 仍是你复制来的原版，没有被改动。
echo.
pause
exit /b 1

:badmove2
echo [错误] 无法重命名本文件夹里的文件。data.win.生成中 就是汉化版，把它改名为 data.win 即可。
echo.
pause
exit /b 1
