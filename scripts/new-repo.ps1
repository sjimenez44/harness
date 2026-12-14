param(
    [string]$TargetDir,
    [string]$Owner,
    [string]$Repo,
    [string]$BaseBranch = "main",
    [string]$ProjectNumber
)

$ErrorActionPreference = "Stop"

$TemplateRoot = Split-Path -Parent $PSScriptRoot

if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    $TargetDir = Read-Host "Ruta destino para el nuevo repo"
}
if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    throw "TargetDir es obligatorio."
}

if ([string]::IsNullOrWhiteSpace($Owner)) {
    $Owner = Read-Host "Owner u Org de GitHub (<TU_ORG_O_USUARIO>)"
}
if ([string]::IsNullOrWhiteSpace($Repo)) {
    $DefaultRepo = Split-Path -Leaf $TargetDir
    $RepoInput = Read-Host "Nombre del repositorio [$DefaultRepo]"
    $Repo = if ([string]::IsNullOrWhiteSpace($RepoInput)) { $DefaultRepo } else { $RepoInput }
}
if ([string]::IsNullOrWhiteSpace($BaseBranch)) {
    $BaseBranch = "main"
}
if ([string]::IsNullOrWhiteSpace($ProjectNumber)) {
    $ProjectInput = Read-Host "Numero del GitHub Project Board (deja vacio si lo creara setup-github)"
    $ProjectNumber = $ProjectInput
}

if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
}
$ResolvedTarget = (Resolve-Path -LiteralPath $TargetDir).Path

Write-Host "[1/4] Copiando plantilla a $ResolvedTarget (excluyendo .git, scripts y provision-repo.yml)..."
$Entries = Get-ChildItem -LiteralPath $TemplateRoot -Force | Where-Object {
    $_.Name -ne ".git" -and $_.Name -ne "scripts"
}
foreach ($Entry in $Entries) {
    $DestPath = Join-Path $ResolvedTarget $Entry.Name
    Copy-Item -LiteralPath $Entry.FullName -Destination $DestPath -Recurse -Force
}
$ProvisionWorkflow = Join-Path $ResolvedTarget ".github\workflows\provision-repo.yml"
if (Test-Path -LiteralPath $ProvisionWorkflow) {
    Remove-Item -LiteralPath $ProvisionWorkflow -Force
}

Write-Host "[2/4] Actualizando placeholders en AGENTS.md, CODEOWNERS y ci.yml..."
$AgentsFile = Join-Path $ResolvedTarget "AGENTS.md"
if (Test-Path -LiteralPath $AgentsFile) {
    $Content = Get-Content -LiteralPath $AgentsFile -Raw -Encoding UTF8
    if (-not [string]::IsNullOrWhiteSpace($Owner)) {
        $Content = $Content.Replace("<TU_ORG_O_USUARIO>", $Owner)
    }
    if (-not [string]::IsNullOrWhiteSpace($Repo)) {
        $Content = $Content.Replace("<NOMBRE_REPO>", $Repo)
    }
    $Content = $Content.Replace("**Rama Base:** ``main``", "**Rama Base:** ``$BaseBranch``")
    if (-not [string]::IsNullOrWhiteSpace($ProjectNumber)) {
        $Content = $Content.Replace("<NUMERO_DEL_PROJECT>", $ProjectNumber)
    }
    [System.IO.File]::WriteAllText($AgentsFile, $Content, [System.Text.UTF8Encoding]::new($false))
}

$CodeownersFile = Join-Path $ResolvedTarget ".github\CODEOWNERS"
if ((Test-Path -LiteralPath $CodeownersFile) -and (-not [string]::IsNullOrWhiteSpace($Owner))) {
    $CoContent = Get-Content -LiteralPath $CodeownersFile -Raw -Encoding UTF8
    $CoContent = $CoContent.Replace("<TU_ORG_O_USUARIO>", $Owner)
    [System.IO.File]::WriteAllText($CodeownersFile, $CoContent, [System.Text.UTF8Encoding]::new($false))
}

$CiFile = Join-Path $ResolvedTarget ".github\workflows\ci.yml"
if ((Test-Path -LiteralPath $CiFile) -and ($BaseBranch -ne "main")) {
    $CiContent = Get-Content -LiteralPath $CiFile -Raw -Encoding UTF8
    $CiContent = $CiContent.Replace("      - main", "      - $BaseBranch")
    [System.IO.File]::WriteAllText($CiFile, $CiContent, [System.Text.UTF8Encoding]::new($false))
}

$PrMergedFile = Join-Path $ResolvedTarget ".github\workflows\pr-merged.yml"
if ((Test-Path -LiteralPath $PrMergedFile) -and ($BaseBranch -ne "main")) {
    $PmContent = Get-Content -LiteralPath $PrMergedFile -Raw -Encoding UTF8
    $PmContent = $PmContent.Replace("      - main", "      - $BaseBranch")
    [System.IO.File]::WriteAllText($PrMergedFile, $PmContent, [System.Text.UTF8Encoding]::new($false))
}

Write-Host "[3/4] Inicializando Git y hooks en $ResolvedTarget..."
Push-Location $ResolvedTarget
try {
    if (-not (Test-Path -LiteralPath (Join-Path $ResolvedTarget ".git"))) {
        git init -b $BaseBranch | Out-Null
    }
    git config core.hooksPath .githooks
} finally {
    Pop-Location
}

Write-Host "[4/4] Listo. Siguiente paso recomendado:"
Write-Host "  1. Configura los comandos de lint/test/build en $ResolvedTarget\Makefile"
Write-Host "  2. Ejecuta: ./scripts/setup-github.ps1 -TargetDir `"$ResolvedTarget`""
