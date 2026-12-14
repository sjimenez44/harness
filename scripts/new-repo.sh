#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

TARGET_DIR=""
OWNER=""
REPO=""
BASE_BRANCH="main"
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
    --base-branch)
      BASE_BRANCH="${2:-main}"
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

if [[ -z "$TARGET_DIR" ]]; then
  read -r -p "Ruta destino para el nuevo repo: " TARGET_DIR
fi
if [[ -z "$TARGET_DIR" ]]; then
  echo "Error: --target es obligatorio."
  exit 1
fi

if [[ -z "$OWNER" ]]; then
  read -r -p "Owner u Org de GitHub (<TU_ORG_O_USUARIO>): " OWNER
fi
if [[ -z "$REPO" ]]; then
  DEFAULT_REPO="$(basename "$TARGET_DIR")"
  read -r -p "Nombre del repositorio [$DEFAULT_REPO]: " REPO_INPUT
  REPO="${REPO_INPUT:-$DEFAULT_REPO}"
fi
if [[ -z "$PROJECT_NUMBER" ]]; then
  read -r -p "Numero del GitHub Project Board (vacio si lo creara setup-github): " PROJECT_NUMBER
fi

mkdir -p "$TARGET_DIR"
RESOLVED_TARGET="$(cd "$TARGET_DIR" && pwd)"

echo "[1/4] Copiando plantilla a $RESOLVED_TARGET (excluyendo .git, scripts y provision-repo.yml)..."
tar -C "$TEMPLATE_ROOT" --exclude=".git" --exclude="scripts" --exclude=".github/workflows/provision-repo.yml" -cf - . | tar -C "$RESOLVED_TARGET" -xf -

echo "[2/4] Actualizando placeholders en AGENTS.md, CODEOWNERS y ci.yml..."
replace_literal() {
  local file="$1"
  local search="$2"
  local replace="$3"
  if [[ -f "$file" && -n "$replace" ]]; then
    local escaped
    escaped="$(printf '%s' "$replace" | sed 's/[&/\]/\\&/g')"
    if sed --version >/dev/null 2>&1; then
      sed -i "s|$search|$escaped|g" "$file"
    else
      sed -i '' "s|$search|$escaped|g" "$file"
    fi
  fi
}

AGENTS_FILE="$RESOLVED_TARGET/AGENTS.md"
replace_literal "$AGENTS_FILE" "<TU_ORG_O_USUARIO>" "$OWNER"
replace_literal "$AGENTS_FILE" "<NOMBRE_REPO>" "$REPO"
replace_literal "$AGENTS_FILE" "**Rama Base:** \`main\`" "**Rama Base:** \`$BASE_BRANCH\`"
replace_literal "$AGENTS_FILE" "<NUMERO_DEL_PROJECT>" "$PROJECT_NUMBER"

CODEOWNERS_FILE="$RESOLVED_TARGET/.github/CODEOWNERS"
replace_literal "$CODEOWNERS_FILE" "<TU_ORG_O_USUARIO>" "$OWNER"

CI_FILE="$RESOLVED_TARGET/.github/workflows/ci.yml"
PR_MERGED_FILE="$RESOLVED_TARGET/.github/workflows/pr-merged.yml"
if [[ "$BASE_BRANCH" != "main" ]]; then
  replace_literal "$CI_FILE" "      - main" "      - $BASE_BRANCH"
  replace_literal "$PR_MERGED_FILE" "      - main" "      - $BASE_BRANCH"
fi

echo "[3/4] Inicializando Git y hooks en $RESOLVED_TARGET..."
if [[ ! -d "$RESOLVED_TARGET/.git" ]]; then
  git -C "$RESOLVED_TARGET" init -b "$BASE_BRANCH" >/dev/null
fi
git -C "$RESOLVED_TARGET" config core.hooksPath .githooks
chmod +x "$RESOLVED_TARGET/.githooks/pre-push"

echo "[4/4] Listo. Siguiente paso recomendado:"
echo "  1. Configura los comandos de lint/test/build en $RESOLVED_TARGET/Makefile"
echo "  2. Ejecuta: ./scripts/setup-github.sh --target \"$RESOLVED_TARGET\""
