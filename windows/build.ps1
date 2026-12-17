# Builds Blip'n Blop on Windows with Visual Studio (MSVC, x64, Release) and installs it.
# Requires Visual Studio 2022 or 2026, or its Build Tools, with "Desktop development with C++".
# Usage: powershell -ExecutionPolicy Bypass -File windows\build.ps1 [-Prefix <install folder>]
param([string]$Prefix = (Join-Path $PSScriptRoot 'BlipnBlop'))
$ErrorActionPreference = 'Stop'

$repo  = Split-Path $PSScriptRoot -Parent
$src   = Join-Path $repo 'vc-projects\Blip_n_Blop_3'
$deps  = Join-Path $PSScriptRoot 'deps'
$build = Join-Path $PSScriptRoot 'build'

# CMake: from PATH, otherwise the one bundled with Visual Studio
$cmake = (Get-Command cmake -ErrorAction SilentlyContinue).Source
if (-not $cmake) {
  $vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio\Installer\vswhere.exe'
  if (Test-Path $vswhere) {
    $cmake = & $vswhere -latest -products * -find 'Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe' |
      Select-Object -First 1
  }
}
if (-not $cmake) { throw 'CMake not found: install Visual Studio with "Desktop development with C++".' }

# SDL2 and SDL2_mixer: official Visual C++ development builds, checked against their SHA-256
$packages = @(
  @{ Name = 'SDL2-2.32.10'
     Url  = 'https://github.com/libsdl-org/SDL/releases/download/release-2.32.10/SDL2-devel-2.32.10-VC.zip'
     Hash = 'AF347939395A58B365846AAEA27391E69F9EC9D4DD650D6AC40802159B418A6E' },
  @{ Name = 'SDL2_mixer-2.8.2'
     Url  = 'https://github.com/libsdl-org/SDL_mixer/releases/download/release-2.8.2/SDL2_mixer-devel-2.8.2-VC.zip'
     Hash = '13D7DEF40E7E3400C930C0D45DF5B14E70C5CA75817232812F24B6E85577B37B' }
)
New-Item -ItemType Directory -Force -Path $deps | Out-Null
foreach ($p in $packages) {
  if (Test-Path (Join-Path $deps $p.Name)) { continue }
  Write-Host "== Downloading $($p.Name)"
  $zip = Join-Path $deps "$($p.Name).zip"
  Invoke-WebRequest -Uri $p.Url -OutFile $zip -UseBasicParsing
  if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $p.Hash) { Remove-Item $zip; throw "Checksum mismatch: $($p.Name)" }
  Expand-Archive -Path $zip -DestinationPath $deps -Force
  Remove-Item $zip
}

# The code includes <SDL2/SDL.h> and <SDL2/SDL_mixer.h>
$inc = Join-Path $deps 'include\SDL2'
New-Item -ItemType Directory -Force -Path $inc | Out-Null
Copy-Item (Join-Path $deps 'SDL2-2.32.10\include\*.h') $inc -Force
Copy-Item (Join-Path $deps 'SDL2_mixer-2.8.2\include\*.h') $inc -Force

function Invoke-CMake([string]$what, [string[]]$cmakeArgs) {
  Write-Host "== $what"
  $ErrorActionPreference = 'Continue'   # CMake writes its warnings to stderr
  & $cmake @cmakeArgs 2>&1 | ForEach-Object { "$_" }
  if ($LASTEXITCODE -ne 0) { throw "$what failed (exit code $LASTEXITCODE)" }
}

Invoke-CMake 'Configure' @('-S', $src, '-B', $build, '-A', 'x64',
  '-DCMAKE_POLICY_VERSION_MINIMUM=3.5', "-DCMAKE_PROJECT_INCLUDE=$PSScriptRoot\msvc-overrides.cmake")
Invoke-CMake 'Build' @('--build', $build, '--config', 'Release', '--parallel')
Invoke-CMake 'Install' @('--install', $build, '--config', 'Release', '--prefix', $Prefix)

Write-Host "== Done: $(Join-Path $Prefix 'blipblop.exe')"
