# Copyright (c) 2026 Enrique Rocha (@soyenriquerocha)
# SPDX-License-Identifier: MIT
# Motion Architect - instalador para Windows (PowerShell 5.1 o 7+). Todo corre local.
#   .\install.ps1             instala todo (pregunta antes de usar winget)
#   .\install.ps1 -Yes        sin preguntas
#   .\install.ps1 -NoSkills   solo dependencias y estudio de Remotion
# Si PowerShell bloquea el script:
#   powershell -ExecutionPolicy Bypass -File .\install.ps1
[CmdletBinding()]
param(
  [Alias('y')][switch]$Yes,
  [switch]$NoSkills
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch { }

$RepoDir   = $PSScriptRoot
$StudioDir = Join-Path $RepoDir 'studio'
$UserHome  = [Environment]::GetFolderPath('UserProfile')

function Say($msg)  { Write-Host "> $msg" -ForegroundColor Yellow }
function Ok($msg)   { Write-Host "  [ok] $msg" -ForegroundColor Green }
function Warn($msg) { Write-Host "  [!]  $msg" -ForegroundColor DarkYellow }
function Fail($msg) { Write-Host "  [x]  $msg" -ForegroundColor Red }
function Has($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }
function Confirm-Step($question) {
  if ($Yes) { return $true }
  $r = Read-Host "  $question [s/N]"
  return ($r -match '^[sSyY]$')
}
function Update-SessionPath {
  # winget modifica el PATH del registro; esta sesión no lo ve hasta recargarlo.
  $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
  $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
  $env:Path = (@($machine, $user) | Where-Object { $_ }) -join ';'
}
function Find-Python {
  # En Windows "python3" casi nunca existe, y "python" puede ser el alias vacío de
  # Microsoft Store. Por eso se prueba ejecutándolo, no solo buscándolo en el PATH.
  foreach ($candidate in @(@('python'), @('py', '-3'), @('python3'))) {
    $exe = $candidate[0]
    if (-not (Has $exe)) { continue }
    $rest = @($candidate | Select-Object -Skip 1)
    try {
      $out = & $exe @rest -c "import sys; print(sys.version_info[0])" 2>$null
      if ($LASTEXITCODE -eq 0 -and "$out".Trim() -eq '3') { return ,$candidate }
    } catch { }
  }
  return $null
}
function Invoke-Python {
  param([string[]]$Py, [string[]]$PyArgs)
  $exe  = $Py[0]
  $rest = @($Py | Select-Object -Skip 1)
  & $exe @rest @PyArgs *> $null
  return ($LASTEXITCODE -eq 0)
}

Write-Host ""
Write-Host "  Motion Architect  " -ForegroundColor Yellow -NoNewline
Write-Host "motion graphics con Claude + Remotion, todo local" -ForegroundColor DarkGray
Write-Host ""

# -- 1. Dependencias del sistema ---------------------------------------------
Say "Revisando dependencias del sistema"
$wingetIds = @{
  'node'   = 'OpenJS.NodeJS.LTS'
  'ffmpeg' = 'Gyan.FFmpeg'
  'yt-dlp' = 'yt-dlp.yt-dlp'
  'python' = 'Python.Python.3.12'
}
function Get-Missing {
  $missing = @()
  if (Has 'node') {
    $major = [int](& node -p "process.versions.node.split('.')[0]")
    if ($major -ge 18) { Ok "node $(& node -v)" } else { Fail "node $(& node -v) - se necesita 18 o más"; $missing += 'node' }
  } else { Fail "node no encontrado"; $missing += 'node' }
  foreach ($bin in @('ffmpeg', 'yt-dlp')) {
    if (Has $bin) { Ok $bin } else { Fail "$bin no encontrado"; $missing += $bin }
  }
  $script:Py = Find-Python
  if ($script:Py) { Ok "python ($($script:Py -join ' '))" } else { Fail "python 3 no encontrado"; $missing += 'python' }
  return ,$missing
}

$Py = $null
$missing = Get-Missing
if ($missing.Count -gt 0) {
  if (-not (Has 'winget')) {
    Fail "Faltan: $($missing -join ', ')."
    Write-Host "    Instálalos (o instala winget, 'App Installer' en Microsoft Store) y vuelve a correr .\install.ps1"
    exit 1
  }
  if (-not (Confirm-Step "¿Instalo con winget: $($missing -join ', ')?")) {
    Fail "Faltan: $($missing -join ', '). Instálalos y vuelve a correr .\install.ps1"
    exit 1
  }
  foreach ($m in $missing) {
    & winget install --id $wingetIds[$m] --exact --source winget --accept-package-agreements --accept-source-agreements
  }
  Update-SessionPath
  Say "Revisando de nuevo"
  $missing = Get-Missing
  if ($missing.Count -gt 0) {
    Fail "Siguen sin aparecer en el PATH: $($missing -join ', ')."
    Write-Host "    Abre una terminal nueva y vuelve a correr .\install.ps1"
    exit 1
  }
}

# -- 2. Estudio de Remotion ---------------------------------------------------
Say "Preparando el estudio de animación"
Push-Location $StudioDir
try {
  # npm.cmd/npx.cmd explícitos: npm.ps1 falla si la política de ejecución es Restricted.
  & npm.cmd install --no-fund --no-audit --loglevel=error
  if ($LASTEXITCODE -ne 0) { Fail "npm install falló en $StudioDir"; exit 1 }
  Ok "estudio listo"
  & npx.cmd tsc --noEmit
  if ($LASTEXITCODE -eq 0) { Ok "TypeScript compila" } else { Fail "TypeScript no compila"; exit 1 }
} finally { Pop-Location }

# -- 3. Agente en Claude Code -------------------------------------------------
if (-not $NoSkills) {
  if (-not (Has 'claude')) {
    Warn "No encontré el CLI 'claude'. Instala Claude Code (https://claude.com/claude-code) y vuelve a correr."
    Warn "Mientras tanto, el estudio ya funciona: cd studio; npm run studio"
  } else {
    Say "Instalando el agente Motion Architect"
    $markets = (& claude plugin marketplace list 2>$null | Out-String)
    if ($markets -match '(?m)(^|\s)motion-architect\s*$') {
      & claude plugin marketplace update motion-architect *> $null
    } else {
      & claude plugin marketplace add "$RepoDir" *> $null
    }
    $plugins = (& claude plugin list 2>$null | Out-String)
    if ($plugins -match 'motion-architect@motion-architect') {
      & claude plugin update motion-architect@motion-architect *> $null
      Ok "agente al día"
    } else {
      & claude plugin install motion-architect@motion-architect *> $null
      if ($LASTEXITCODE -eq 0) { Ok "agente instalado (/motion)" }
      else { Fail "no se pudo instalar el agente. Dentro de Claude Code: /plugin marketplace add $RepoDir" }
    }
    $engine = Join-Path $RepoDir 'skills\motion-architect\engine'
    if (Invoke-Python -Py $Py -PyArgs @((Join-Path $engine 'vision\setup.py'), '--check')) { Ok "motor de visión listo" }
    else { Warn "motor de visión: revisa que ffmpeg y yt-dlp estén instalados" }
    if (Invoke-Python -Py $Py -PyArgs @((Join-Path $engine 'design\scripts\search.py'), 'minimal', '--domain', 'color', '-n', '1')) { Ok "motor de diseño listo" }
    else { Warn "motor de diseño: revisa python" }
  }
}

# -- 4. Ubicación del estudio -------------------------------------------------
# El agente busca studio/ en el directorio actual, en $MOTION_ARCHITECT_HOME o en ~/motion-architect.
# En Windows no se crea un symlink (pide permisos de administrador): se guarda la variable de usuario.
$defaultHome = Join-Path $UserHome 'motion-architect'
if ($RepoDir -ne $defaultHome) {
  [Environment]::SetEnvironmentVariable('MOTION_ARCHITECT_HOME', $RepoDir, 'User')
  $env:MOTION_ARCHITECT_HOME = $RepoDir
  Ok "MOTION_ARCHITECT_HOME = $RepoDir (variable de usuario)"
}

# -- 5. Transcripción (opcional) ----------------------------------------------
$envFile = Join-Path $UserHome '.config\motion-architect\.env'
if ((Test-Path $envFile) -and (Select-String -Path $envFile -Pattern '^(GROQ|OPENAI)_API_KEY=.+' -Quiet)) {
  Ok "transcripción de videos activada"
} else {
  Write-Host "  - Opcional: para transcribir videos sin subtítulos, agrega GROQ_API_KEY u OPENAI_API_KEY en $envFile" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "  Listo." -ForegroundColor Yellow
Write-Host ""
Write-Host "  1. Cierra esta terminal y reinicia Claude Code para que cargue el plugin y el PATH nuevo."
Write-Host "  2. Abre Claude Code en esta carpeta:   cd `"$RepoDir`"; claude"
Write-Host "  3. Pídele algo:   /motion un reel vertical de 15 s anunciando mi app, estilo cinematic"
Write-Host "  4. Preview en vivo: cd studio; npm run studio   ->  http://localhost:3000"
Write-Host ""
