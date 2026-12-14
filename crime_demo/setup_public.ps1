param([string]$BinDir = (Join-Path $PSScriptRoot 'bin'))
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Security
$path=Join-Path (Split-Path $PSScriptRoot) 'database_accounts.json'
$raw=Get-Content -LiteralPath $path -Raw
$config=$raw.Substring(0,$raw.IndexOf('}')+1) | ConvertFrom-Json
if(!$config.public_demo){throw 'Missing public_demo configuration'}
$bytes=[Text.Encoding]::UTF8.GetBytes($config.public_demo)
try{
 $sealed=[Security.Cryptography.ProtectedData]::Protect($bytes,$null,[Security.Cryptography.DataProtectionScope]::CurrentUser)
 [IO.File]::WriteAllBytes((Join-Path $BinDir 'public.db'),$sealed)
}finally{[array]::Clear($bytes,0,$bytes.Length)}
