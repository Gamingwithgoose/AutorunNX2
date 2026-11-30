@echo off
setlocal
cd /d "%~dp0"

echo ========================================
echo          NX2 Log Splitter
echo ========================================
echo.

if not exist "logs\" (
    echo ERROR: Logs folder not found.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -Command ^
    "$dir = Join-Path (Get-Location) 'logs';" ^
    "Get-ChildItem $dir -File | Where-Object { $_.Name -notmatch '-part-\d+' -and $_.Extension -in '.log','.txt' } | ForEach-Object {" ^
    "    $name = $_.BaseName;" ^
    "    Get-ChildItem $dir -Filter ($name + '-part-*.txt') | Remove-Item -Force;" ^
    "    if ($_.Length -gt 400000) {" ^
    "        Write-Host ('Splitting: ' + $_.Name);" ^
    "        $lines = Get-Content $_.FullName;" ^
    "        $part = 0;" ^
    "        for ($i = 0; $i -lt $lines.Count; $i += 2000) {" ^
    "            $end = [Math]::Min($i + 1999, $lines.Count - 1);" ^
    "            $out = Join-Path $dir ($name + '-part-' + $part + '.txt');" ^
    "            $lines[$i..$end] | Set-Content -LiteralPath $out -Encoding UTF8;" ^
    "            Write-Host ('Created: ' + $out);" ^
    "            $part++;" ^
    "        }" ^
    "    } else { Write-Host ('Skipping small file: ' + $_.Name); }" ^
    "}"

echo.
echo Exit code: %ERRORLEVEL%
echo Finished processing logs.
pause