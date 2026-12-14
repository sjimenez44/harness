#!/usr/bin/env bash
set -euo pipefail

TARGET_DIR=""
OWNER=""
REPO=""
PROJECT_NUMBER=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --target)
      TARGET_DIR="${2:-}"
      shift 2
      ;;
    --owner)
      OWNER="${2:-}"
      shift 2
      ;;
    --repo)
      REPO="${2:-}"
      shift 2
      ;;
    --project)
      PROJECT_NUMBER="${2:-}"
      shift 2
      ;;
    *)
      echo "Parametro desconocido: $1"
      exit 1
      ;;
  esac
done

if [[ -n "$TARGET_DIR" && -f "$TARGET_DIR/AGENTS.md" ]]; then
  AGENTS_FILE="$TARGET_DIR/AGENTS.md"
  if [[ -z "$OWNER" ]]; then
    VAL="$(sed -n 's/.*\*\*Owner \/ Org:\*\* `\([^`]*\)`.*/\1/p' "$AGENTS_FILE" | head -n 1)"
    if [[ -n "$VAL" && "$VAL" != "<TU_ORG_O_USUARIO>" ]]; then OWNER="$VAL"; fi
  fi
  if [[ -z "$REPO" ]]; then
    VAL="$(sed -n 's/.*\*\*Repositorio:\*\* `\([^`]*\)`.*/\1/p' "$AGENTS_FILE" | head -n 1)"
    if [[ -n "$VAL" && "$VAL" != "<NOMBRE_REPO>" ]]; then REPO="$VAL"; fi
  fi
  if [[ -z "$PROJECT_NUMBER" ]]; then
    VAL="$(sed -n 's/.*\*\*Project Board Number:\*\* `\([^`]*\)`.*/\1/p' "$AGENTS_FILE" | head -n 1)"
    if [[ -n "$VAL" && "$VAL" != "<NUMERO_DEL_PROJECT>" ]]; then PROJECT_NUMBER="$VAL"; fi
  fi
fi

if [[ -z "$OWNER" ]]; then
  read -r -p "Owner u Org de GitHub: " OWNER
fi
if [[ -z "$REPO" ]]; then
  read -r -p "Nombre del repositorio: " REPO
fi

echo "[1/4] Verificando autenticacion de GitHub CLI..."
gh auth status >/dev/null

echo "[2/4] Configurando etiquetas estandar en $OWNER/$REPO..."
gh label create "in-progress" --repo "$OWNER/$REPO" --color "FBCA04" --description "Enjambre ejecutando tarea activamente" --force >/dev/null
gh label create "blocked"     --repo "$OWNER/$REPO" --color "D93F0B" --description "Bloqueado por dependencia de otro Issue" --force >/dev/null
gh label create "ready"       --repo "$OWNER/$REPO" --color "0E8A16" --description "Issue listo para ser tomado por un enjambre" --force >/dev/null
gh label create "in-review"   --repo "$OWNER/$REPO" --color "1D76DB" --description "PR abierto en revision" --force >/dev/null
gh label create "allow-large-pr" --repo "$OWNER/$REPO" --color "5319E7" --description "Excepcion autorizada para PRs de mas de 250 lineas" --force >/dev/null

echo "[3/4] Configurando GitHub Project Board y columnas Status..."
if [[ -z "$PROJECT_NUMBER" ]]; then
  PROJECT_NUMBER="$(gh project create --owner "$OWNER" --title "$REPO Swarm Board" --format json --jq ".number")"
  echo "  Project creado: #$PROJECT_NUMBER"
  if [[ -n "$TARGET_DIR" && -f "$TARGET_DIR/AGENTS.md" ]]; then
    if sed --version >/dev/null 2>&1; then
      sed -i "s|<NUMERO_DEL_PROJECT>|$PROJECT_NUMBER|g" "$TARGET_DIR/AGENTS.md"
    else
      sed -i '' "s|<NUMERO_DEL_PROJECT>|$PROJECT_NUMBER|g" "$TARGET_DIR/AGENTS.md"
    fi
  fi
fi

STATUS_FIELD_ID="$(gh project field-list "$PROJECT_NUMBER" --owner "$OWNER" --format json --jq '.fields[] | select(.name == "Status") | .id' | head -n 1)"
if [[ -z "$STATUS_FIELD_ID" ]]; then
  echo "Error: no se encontro el campo 'Status' en el Project #$PROJECT_NUMBER."
  exit 1
fi

MUTATION='mutation($fieldId: ID!) {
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
}'

gh api graphql -f query="$MUTATION" -f fieldId="$STATUS_FIELD_ID" >/dev/null
echo "  Columnas Status configuradas: Backlog | Ready | In Progress | In Review | Done"

if [[ -n "$TARGET_DIR" && -d "$TARGET_DIR/.git" ]]; then
  echo "[4/4] Sincronizando origin/HEAD local (si existe remoto)..."
  git -C "$TARGET_DIR" remote set-head origin -a >/dev/null 2>&1 || true
else
  echo "[4/4] Setup de GitHub completado."
fi

echo "[OK] Repositorio $OWNER/$REPO y Project #$PROJECT_NUMBER listos."
