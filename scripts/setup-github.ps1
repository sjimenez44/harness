param(
    [string]$TargetDir,
    [string]$Owner,
    [string]$Repo,
    [string]$ProjectNumber
)

$ErrorActionPreference = "Stop"

if (-not [string]::IsNullOrWhiteSpace($TargetDir)) {
    $AgentsFile = Join-Path $TargetDir "AGENTS.md"
    if (Test-Path -LiteralPath $AgentsFile) {
        $AgentsContent = Get-Content -LiteralPath $AgentsFile -Raw -Encoding UTF8
        if ([string]::IsNullOrWhiteSpace($Owner) -and ($AgentsContent -match '\*\*Owner / Org:\*\*\s+`([^`]+)`')) {
            $Val = $Matches[1]
            if ($Val -ne "<TU_ORG_O_USUARIO>") { $Owner = $Val }
        }
        if ([string]::IsNullOrWhiteSpace($Repo) -and ($AgentsContent -match '\*\*Repositorio:\*\*\s+`([^`]+)`')) {
            $Val = $Matches[1]
            if ($Val -ne "<NOMBRE_REPO>") { $Repo = $Val }
        }
        if ([string]::IsNullOrWhiteSpace($ProjectNumber) -and ($AgentsContent -match '\*\*Project Board Number:\*\*\s+`([^`]+)`')) {
            $Val = $Matches[1]
            if ($Val -ne "<NUMERO_DEL_PROJECT>") { $ProjectNumber = $Val }
        }
    }
}

if ([string]::IsNullOrWhiteSpace($Owner)) {
    $Owner = Read-Host "Owner u Org de GitHub"
}
if ([string]::IsNullOrWhiteSpace($Repo)) {
    $Repo = Read-Host "Nombre del repositorio"
}

Write-Host "[1/4] Verificando autenticacion de GitHub CLI..."
gh auth status | Out-Null

Write-Host "[2/4] Configurando etiquetas estandar en $Owner/$Repo..."
$Labels = @(
    @{ Name = "in-progress"; Color = "FBCA04"; Desc = "Enjambre ejecutando tarea activamente" },
    @{ Name = "blocked";     Color = "D93F0B"; Desc = "Bloqueado por dependencia de otro Issue" },
    @{ Name = "ready";       Color = "0E8A16"; Desc = "Issue listo para ser tomado por un enjambre" },
    @{ Name = "in-review";   Color = "1D76DB"; Desc = "PR abierto en revision" },
    @{ Name = "allow-large-pr"; Color = "5319E7"; Desc = "Excepcion autorizada para PRs de mas de 250 lineas" }
)
foreach ($L in $Labels) {
    gh label create $L.Name --repo "$Owner/$Repo" --color $L.Color --description $L.Desc --force | Out-Null
}

Write-Host "[3/4] Configurando GitHub Project Board y columnas Status..."
if ([string]::IsNullOrWhiteSpace($ProjectNumber)) {
    $CreatedJson = gh project create --owner $Owner --title "$Repo Swarm Board" --format json | ConvertFrom-Json
    $ProjectNumber = [string]$CreatedJson.number
    Write-Host "  Project creado: #$ProjectNumber"

    if (-not [string]::IsNullOrWhiteSpace($TargetDir)) {
        $AgentsFile = Join-Path $TargetDir "AGENTS.md"
        if (Test-Path -LiteralPath $AgentsFile) {
            $AgentsContent = Get-Content -LiteralPath $AgentsFile -Raw -Encoding UTF8
            $AgentsContent = $AgentsContent.Replace("<NUMERO_DEL_PROJECT>", $ProjectNumber)
            [System.IO.File]::WriteAllText($AgentsFile, $AgentsContent, [System.Text.UTF8Encoding]::new($false))
        }
    }
}

$FieldsJson = gh project field-list $ProjectNumber --owner $Owner --format json | ConvertFrom-Json
$StatusField = $FieldsJson.fields | Where-Object { $_.name -eq "Status" } | Select-Object -First 1
if (-not $StatusField) {
    throw "No se encontro el campo 'Status' en el Project #$ProjectNumber."
}

$Mutation = @'
mutation($fieldId: ID!) {
  updateProjectV2Field(input: {
    fieldId: $fieldId,
    singleSelectOptions: [
      { name: "Backlog", color: GRAY, description: "Tareas pendientes de refinamiento" },
      { name: "Ready", color: GREEN, description: "Listo para ser tomado por un enjambre" },
      { name: "In Progress", color: YELLOW, description: "Enjambre ejecutando tarea activamente" },
      { name: "In Review", color: BLUE, description: "PR abierto en revision" },
      { name: "Done", color: PURPLE, description: "Completado y mergeado" }
    ]
  }) {
    projectV2Field {
      ... on ProjectV2SingleSelectField {
        id
        name
      }
    }
  }
}
'@

gh api graphql -f query="$Mutation" -f fieldId="$($StatusField.id)" | Out-Null
Write-Host "  Columnas Status configuradas: Backlog | Ready | In Progress | In Review | Done"

if (-not [string]::IsNullOrWhiteSpace($TargetDir) -and (Test-Path -LiteralPath (Join-Path $TargetDir ".git"))) {
    Write-Host "[4/4] Sincronizando origin/HEAD local (si existe remoto)..."
    git -C $TargetDir remote set-head origin -a 2>$null
} else {
    Write-Host "[4/4] Setup de GitHub completado."
}

Write-Host "[OK] Repositorio $Owner/$Repo y Project #$ProjectNumber listos."
