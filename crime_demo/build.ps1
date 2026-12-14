param([string]$MySqlRoot = 'E:\MySQL\Server')
$ErrorActionPreference = 'Stop'
$projectRoot = $PSScriptRoot
$buildDir = Join-Path $projectRoot 'build'
$binDir = Join-Path $projectRoot 'bin'
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
if (-not (Test-Path -LiteralPath $vswhere)) { throw '未找到Visual Studio Installer，请安装MSVC C++构建工具。' }
$vsPath = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (-not $vsPath) { throw '未找到MSVC x64 C++工具链。' }
$vcvars = Join-Path $vsPath 'VC\Auxiliary\Build\vcvars64.bat'
if (-not (Test-Path -LiteralPath (Join-Path $MySqlRoot 'include\mysql.h'))) { throw '未找到MySQL C API头文件，请通过-MySqlRoot指定安装目录。' }
New-Item -ItemType Directory -Path $buildDir,$binDir -Force | Out-Null
$compile = @"
@echo off
chcp 65001 >nul
call "$vcvars" >nul
if errorlevel 1 exit /b 1
cl /nologo /std:c++17 /EHsc /W4 /utf-8 /MD /O2 /I"$MySqlRoot\include" "$projectRoot\src\main.cpp" /Fo"$buildDir\main.obj" /Fe"$binDir\crime_demo.exe" /link /LIBPATH:"$MySqlRoot\lib" libmysql.lib Ws2_32.lib BCrypt.lib
exit /b %errorlevel%
"@
$commandPath = Join-Path $buildDir 'compile.cmd'
[System.IO.File]::WriteAllText($commandPath,($compile -replace "`r?`n","`r`n"),[System.Text.UTF8Encoding]::new($false))
& $env:ComSpec /d /c "`"$commandPath`""
if ($LASTEXITCODE -ne 0) { throw 'C++编译失败。' }
Copy-Item -LiteralPath (Join-Path $MySqlRoot 'lib\libmysql.dll') -Destination $binDir -Force
foreach ($folder in @('bin','lib','lib\private')) {
    $candidate = Join-Path $MySqlRoot $folder
    if (Test-Path -LiteralPath $candidate) {
        Get-ChildItem -LiteralPath $candidate -Filter '*.dll' | Where-Object { $_.Name -match '^lib(ssl|crypto)' } | ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $binDir -Force }
    }
}
Copy-Item -LiteralPath (Join-Path $projectRoot 'web') -Destination $binDir -Recurse -Force
Write-Host "构建完成：$binDir\crime_demo.exe"
Write-Host '双击start.bat，然后打开 http://127.0.0.1:8088'
& (Join-Path $PSScriptRoot "setup_public.ps1") -BinDir $binDir
