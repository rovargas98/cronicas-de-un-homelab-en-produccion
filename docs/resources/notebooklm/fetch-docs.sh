#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# fetch-docs.sh — Generador de corpus consolidado en Markdown para NotebookLM
# Destino: ./sources/*.md + ./reference/*-llms.txt + ./MANIFEST.json
# Requisitos: git, curl, python3, pandoc
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_DIR="${1:-$SCRIPT_DIR}"
SOURCES_DIR="$OUT_DIR/sources"
REF_DIR="$OUT_DIR/reference"
WORK_DIR="$(mktemp -d "${TMPDIR:-/tmp}/notebooklm-docs.XXXXXX")"

# Versiones / refs fijadas
AUTHELIA_REPO="https://github.com/authelia/authelia.git"
AUTHELIA_REF="v4.39.28"
AUTHELIA_LLMS_URL="https://www.authelia.com/llms.txt"

DOCKER_LLMS_URL="https://docs.docker.com/llms.txt"
DOCKER_LLMS_FULL_URL="https://docs.docker.com/llms-full.txt"

IMMICH_REPO="https://github.com/immich-app/immich.git"
IMMICH_REF="v3.4.3"

JELLYFIN_REPO="https://github.com/jellyfin/jellyfin.org.git"
JELLYFIN_REF="master"

RESTIC_REPO="https://github.com/restic/restic.git"
RESTIC_REF="v0.20.0"

REST_SERVER_REPO="https://github.com/restic/rest-server.git"
REST_SERVER_REF="v0.15.0"
REST_SERVER_README_URL="https://raw.githubusercontent.com/restic/rest-server/${REST_SERVER_REF}/README.md"

cleanup() {
  rm -rf "$WORK_DIR"
}
trap cleanup EXIT

for bin in git curl python3 pandoc; do
  command -v "$bin" >/dev/null 2>&1 || {
    echo "[ERROR] Falta dependencia requerida: $bin" >&2
    exit 1
  }
done

mkdir -p "$SOURCES_DIR" "$REF_DIR" "$WORK_DIR/docker" "$WORK_DIR/restic/rest-server"

# ------------------------------------------------------------------------------
# Validación anti-HTML_FALLBACK
# Descarga una URL y verifica que no devuelva una página HTML de fallback/error.
# ------------------------------------------------------------------------------
safe_curl() {
  local url="$1"
  local dest="$2"
  local label="${3:-$url}"
  mkdir -p "$(dirname "$dest")"

  local http_code
  http_code="$(curl -sSL --max-time 25 -w "%{http_code}" "$url" -o "$dest")" || {
    echo "[HTML_FALLBACK/NET_ERR] Fallo de red descargando $label" >&2
    rm -f "$dest"
    return 1
  }

  if [[ "$http_code" -lt 200 || "$http_code" -ge 300 ]]; then
    echo "[HTML_FALLBACK/HTTP_${http_code}] Descartado: $label" >&2
    rm -f "$dest"
    return 1
  fi

  if head -c 512 "$dest" | grep -qiE '^\s*(<!doctype\s+html|<html[\s>])'; then
    echo "[HTML_FALLBACK] Detectado HTML en lugar de Markdown/texto en: $label (descartado)" >&2
    rm -f "$dest"
    return 1
  fi
  return 0
}

# ------------------------------------------------------------------------------
# Comprobación explícita de rutas requeridas en un repo
# ------------------------------------------------------------------------------
verify_required_paths() {
  local base_dir="$1"
  local label="$2"
  shift 2
  local missing=0
  echo "==> Verificando rutas críticas en $label..."
  for rel in "$@"; do
    if [[ -e "$base_dir/$rel" ]]; then
      echo "    [OK] $rel"
    else
      echo "    [MISSING] $rel" >&2
      missing=$((missing + 1))
    fi
  done
  if [[ "$missing" -gt 0 ]]; then
    echo "[WARN] $label: faltan $missing rutas verificadas en la ref elegida." >&2
  fi
}

# ==============================================================================
# 1. AUTHELIA (v4.39.28 + índice llms.txt de referencia)
# ==============================================================================
echo "==> [1/5] Descargando Authelia ($AUTHELIA_REF)..."
safe_curl "$AUTHELIA_LLMS_URL" "$REF_DIR/authelia-llms.txt" "Authelia llms.txt"

git clone --quiet --depth 1 --branch "$AUTHELIA_REF" --filter=blob:none --sparse \
  "$AUTHELIA_REPO" "$WORK_DIR/authelia"
git -C "$WORK_DIR/authelia" sparse-checkout set --no-cone \
  /docs/content/configuration/prologue/ \
  /docs/content/configuration/methods/ \
  /docs/content/configuration/security/ \
  /docs/content/configuration/second-factor/ \
  /docs/content/configuration/identity-providers/ \
  /docs/content/integration/proxies/ \
  /docs/content/integration/openid-connect/introduction.md \
  /docs/content/integration/openid-connect/openid-connect-1.0-claims.md \
  /docs/content/integration/openid-connect/clients/immich/ \
  /docs/content/integration/openid-connect/clients/jellyfin/ \
  /docs/content/reference/guides/webauthn.md

AUTHELIA_SHA="$(git -C "$WORK_DIR/authelia" rev-parse HEAD)"
verify_required_paths "$WORK_DIR/authelia" "Authelia@$AUTHELIA_REF" \
  "docs/content/configuration/security/access-control.md" \
  "docs/content/configuration/second-factor/webauthn.md" \
  "docs/content/configuration/second-factor/time-based-one-time-password.md" \
  "docs/content/integration/proxies/caddy.md" \
  "docs/content/integration/openid-connect/clients/immich/index.md" \
  "docs/content/integration/openid-connect/clients/jellyfin/index.md"

# ==============================================================================
# 2. DOCKER ENGINE & COMPOSE (llms.txt de referencia + descarga selectiva .md)
# Nota: llms-full.txt solo se usa en /tmp para descubrir URLs .md y NO se guarda
#       en la carpeta final para evitar ruido/duplicación en NotebookLM.
# ==============================================================================
echo "==> [2/5] Descargando Docker Engine & Compose (Markdown oficial)..."
safe_curl "$DOCKER_LLMS_URL" "$REF_DIR/docker-llms.txt" "Docker llms.txt"
safe_curl "$DOCKER_LLMS_FULL_URL" "$WORK_DIR/docker-llms-full.tmp" "Docker llms-full.txt (índice temporal)"

DOCKER_OK=0
DOCKER_SKIPPED=0
while IFS= read -r url; do
  [[ -z "$url" ]] && continue
  rel="${url#https://docs.docker.com/}"
  if safe_curl "$url" "$WORK_DIR/docker/$rel" "$url"; then
    DOCKER_OK=$((DOCKER_OK + 1))
  else
    DOCKER_SKIPPED=$((DOCKER_SKIPPED + 1))
  fi
done < <(
  grep -E '^Markdown: https://docs\.docker\.com/(reference/compose-file|compose/how-tos/(networking|use-secrets)|engine/security|engine/network)' \
    "$WORK_DIR/docker-llms-full.tmp" \
  | awk '{print $2}' \
  | sort -u
)
echo "    Docker .md válidos: $DOCKER_OK | descartados: $DOCKER_SKIPPED"

# ==============================================================================
# 3. IMMICH (v3.4.3)
# ==============================================================================
echo "==> [3/5] Descargando Immich ($IMMICH_REF)..."
git clone --quiet --depth 1 --branch "$IMMICH_REF" --filter=blob:none --sparse \
  "$IMMICH_REPO" "$WORK_DIR/immich"
git -C "$WORK_DIR/immich" sparse-checkout set --no-cone \
  /docs/docs/overview/quick-start.mdx \
  /docs/docs/install/docker-compose.mdx \
  /docs/docs/install/environment-variables.md \
  /docs/docs/install/config-file.md \
  /docs/docs/install/post-install.mdx \
  /docs/docs/install/requirements.md \
  /docs/docs/features/ml-hardware-acceleration.md \
  /docs/docs/features/hardware-transcoding.md \
  /docs/docs/features/libraries.md \
  /docs/docs/guides/custom-locations.md \
  /docs/docs/guides/external-library.md \
  /docs/docs/guides/docker-help.md \
  /docs/docs/guides/remote-machine-learning.md \
  /docs/docs/administration/oauth.md \
  /docs/docs/administration/backup-and-restore.md \
  /docs/docs/administration/reverse-proxy.md \
  /docs/docs/partials/

IMMICH_SHA="$(git -C "$WORK_DIR/immich" rev-parse HEAD)"
verify_required_paths "$WORK_DIR/immich" "Immich@$IMMICH_REF" \
  "docs/docs/overview/quick-start.mdx" \
  "docs/docs/install/docker-compose.mdx" \
  "docs/docs/install/environment-variables.md" \
  "docs/docs/features/ml-hardware-acceleration.md" \
  "docs/docs/guides/custom-locations.md" \
  "docs/docs/guides/external-library.md" \
  "docs/docs/partials/_docker-compose-install-steps.mdx"

# ==============================================================================
# 4. JELLYFIN (jellyfin/jellyfin.org@master)
# ==============================================================================
echo "==> [4/5] Descargando Jellyfin ($JELLYFIN_REF)..."
git clone --quiet --depth 1 --branch "$JELLYFIN_REF" --filter=blob:none --sparse \
  "$JELLYFIN_REPO" "$WORK_DIR/jellyfin"
git -C "$WORK_DIR/jellyfin" sparse-checkout set --no-cone \
  /docs/general/installation/container.md \
  /docs/general/installation/_container-docker-compose.md \
  /docs/general/installation/_container-docker-cli.md \
  /docs/general/administration/storage.md \
  /docs/general/administration/configuration.md \
  /docs/general/post-install/transcoding/ \
  /docs/general/post-install/networking/8_reverse-proxy/

JELLYFIN_SHA="$(git -C "$WORK_DIR/jellyfin" rev-parse HEAD)"
verify_required_paths "$WORK_DIR/jellyfin" "Jellyfin@$JELLYFIN_REF" \
  "docs/general/installation/container.md" \
  "docs/general/installation/_container-docker-compose.md" \
  "docs/general/administration/storage.md" \
  "docs/general/post-install/transcoding/hardware-acceleration/intel.md"

# ==============================================================================
# 5. RESTIC (v0.20.0 .rst -> .md) + REST-SERVER (v0.15.0 README.md)
# ==============================================================================
echo "==> [5/5] Descargando Restic ($RESTIC_REF) y rest-server ($REST_SERVER_REF)..."
git clone --quiet --depth 1 --branch "$RESTIC_REF" --filter=blob:none --sparse \
  "$RESTIC_REPO" "$WORK_DIR/restic/restic-cli"
git -C "$WORK_DIR/restic/restic-cli" sparse-checkout set --no-cone \
  /doc/030_preparing_a_new_repo.rst \
  /doc/040_backup.rst \
  /doc/045_working_with_repos.rst \
  /doc/050_restore.rst \
  /doc/060_forget.rst \
  /doc/070_encryption.rst \
  /doc/075_scripting.rst \
  /doc/REST_backend.rst \
  /doc/manual_rest.rst \
  /doc/cache.rst

RESTIC_SHA="$(git -C "$WORK_DIR/restic/restic-cli" rev-parse HEAD)"
safe_curl "$REST_SERVER_README_URL" "$WORK_DIR/restic/rest-server/README.md" "rest-server README.md"

# ==============================================================================
# 6. CONSOLIDACIÓN, NORMALIZACIÓN MDX/RST Y GENERACIÓN DE MANIFEST.json
# ==============================================================================
echo "==> Consolidando archivos para NotebookLM y generando MANIFEST.json..."

WORK_DIR="$WORK_DIR" \
OUT_DIR="$OUT_DIR" \
SOURCES_DIR="$SOURCES_DIR" \
REF_DIR="$REF_DIR" \
AUTHELIA_REF="$AUTHELIA_REF" AUTHELIA_SHA="$AUTHELIA_SHA" \
IMMICH_REF="$IMMICH_REF" IMMICH_SHA="$IMMICH_SHA" \
JELLYFIN_REF="$JELLYFIN_REF" JELLYFIN_SHA="$JELLYFIN_SHA" \
RESTIC_REF="$RESTIC_REF" RESTIC_SHA="$RESTIC_SHA" \
REST_SERVER_REF="$REST_SERVER_REF" \
DOCKER_OK="$DOCKER_OK" DOCKER_SKIPPED="$DOCKER_SKIPPED" \
python3 - << 'PYEOF'
import hashlib
import json
import os
import re
import subprocess
from datetime import datetime, timezone
from pathlib import Path

work = Path(os.environ["WORK_DIR"])
out_dir = Path(os.environ["OUT_DIR"])
sources_dir = Path(os.environ["SOURCES_DIR"])
ref_dir = Path(os.environ["REF_DIR"])

frontmatter_re = re.compile(r"\A---\s*\n(.*?)\n---\s*\n", re.DOTALL)
title_re = re.compile(r'^title:\s*["\']?(.*?)["\']?\s*$', re.MULTILINE)
mdx_import_re = re.compile(r'^\s*import\s+.*?;\s*$', re.MULTILINE)
mdx_export_re = re.compile(r'^\s*export\s+.*?;\s*$', re.MULTILINE)
# Solo elimina etiquetas JSX wrapper de Docusaurus/Tabs/Admonitions fuera de bloques de código
jsx_wrapper_re = re.compile(
    r'^\s*</?(?:Tabs|TabItem|CodeBlock|details|summary|Card|Cards|Details|DocCardList|ComposeBuilder)\b[^>]*>\s*$',
    re.MULTILINE,
)

def clean_outside_fences(text: str, transform_fn) -> str:
    """Aplica transform_fn solo fuera de bloques de código ```...``` para preservar YAML/compose/comandos."""
    lines = text.splitlines(keepends=True)
    out = []
    buf = []
    in_fence = False
    fence_marker = None

    for line in lines:
        stripped = line.lstrip()
        if not in_fence and (stripped.startswith("```") or stripped.startswith("~~~")):
            if buf:
                out.append(transform_fn("".join(buf)))
                buf = []
            in_fence = True
            fence_marker = stripped[:3]
            out.append(line)
        elif in_fence and stripped.startswith(fence_marker):
            in_fence = False
            fence_marker = None
            out.append(line)
        elif in_fence:
            out.append(line)
        else:
            buf.append(line)

    if buf:
        out.append(transform_fn("".join(buf)))
    return "".join(out)

def normalize_mdx(text: str, is_mdx: bool = False) -> str:
    m = frontmatter_re.match(text)
    title = None
    if m:
        tm = title_re.search(m.group(1))
        if tm:
            title = tm.group(1).strip()
        text = text[m.end():]

    if is_mdx:
        def _strip_mdx(chunk: str) -> str:
            chunk = mdx_import_re.sub("", chunk)
            chunk = mdx_export_re.sub("", chunk)
            chunk = jsx_wrapper_re.sub("", chunk)
            # Limpia comentarios JSX {/* ... */}
            chunk = re.sub(r'\{/\*.*?\*/\}', '', chunk, flags=re.DOTALL)
            return chunk
        text = clean_outside_fences(text, _strip_mdx)

    # Normalizar saltos de línea excesivos fuera de bloques de código
    text = clean_outside_fences(text, lambda c: re.sub(r'\n{3,}', '\n\n', c)).strip()

    if title and not text.startswith("# "):
        text = f"# {title}\n\n{text}"
    return text

def inline_partials(text: str, current_file: Path, docs_root: Path) -> str:
    """Si un .mdx/.md importa un partial local (import Foo from './_foo.md'), lo inserta en lugar de dejar partials huérfanos."""
    imports = {}
    for m in re.finditer(r'^\s*import\s+(\w+)\s+from\s+["\']([^"\']+\.mdx?)["\'];?\s*$', text, re.MULTILINE):
        comp, rel = m.group(1), m.group(2)
        if rel.startswith("@site/"):
            candidate = docs_root.parent / rel.removeprefix("@site/")
        else:
            candidate = (current_file.parent / rel).resolve()
        if candidate.is_file():
            imports[comp] = normalize_mdx(candidate.read_text(encoding="utf-8"), is_mdx=candidate.suffix == ".mdx")

    for comp, content in imports.items():
        text = re.sub(rf'<{comp}\s*/?>', f"\n\n{content}\n\n", text)
    return text

def write_consolidated(filename: str, header: str, subtitle: str, sections: list[tuple[str, str]]) -> dict:
    body_parts = []
    for src, content in sections:
        body_parts.append(f"\n<!-- source: {src} -->\n\n{content.strip()}\n")
    full_text = f"# {header}\n\n> {subtitle}\n\n" + "\n---\n".join(body_parts)
    out_path = sources_dir / filename
    out_path.write_text(full_text, encoding="utf-8")
    raw = out_path.read_bytes()
    words = len(full_text.split())
    lines = full_text.splitlines()
    fences = sum(1 for l in lines if re.match(r"^\s*```", l))
    h1_count = sum(1 for l in lines if l.startswith("# "))
    return {
        "file": f"sources/{filename}",
        "documents_merged": len(sections),
        "bytes": len(raw),
        "words_approx": words,
        "h1_count": h1_count,
        "code_fences": fences,
        "code_fences_balanced": (fences % 2 == 0),
        "sha256": hashlib.sha256(raw).hexdigest(),
    }

manifest_outputs = []

# 1) authelia-oidc-mfa.md
authelia_base = work / "authelia/docs/content"
authelia_files = sorted(authelia_base.rglob("*.md"))
authelia_sections = [
    (p.relative_to(authelia_base).as_posix(), normalize_mdx(p.read_text(encoding="utf-8"), is_mdx=False))
    for p in authelia_files
]
manifest_outputs.append(write_consolidated(
    "authelia-oidc-mfa.md",
    f"Authelia — Configuración, MFA, ForwardAuth y OIDC ({os.environ['AUTHELIA_REF']})",
    f"Fuente oficial: authelia/authelia@{os.environ['AUTHELIA_REF']} (SHA: {os.environ['AUTHELIA_SHA'][:12]})",
    authelia_sections,
))

# 2) docker-hardening-compose.md
docker_base = work / "docker"
docker_files = sorted(docker_base.rglob("*.md"))
docker_sections = [
    (p.relative_to(docker_base).as_posix(), normalize_mdx(p.read_text(encoding="utf-8"), is_mdx=False))
    for p in docker_files
]
manifest_outputs.append(write_consolidated(
    "docker-hardening-compose.md",
    "Docker Engine & Compose — Referencia compose.yaml, Redes y Hardening",
    "Fuente oficial: docs.docker.com (descarga directa .md filtrada desde llms-full.txt)",
    docker_sections,
))

# 3) immich-jellyfin-hw.md (sin partials huérfanos: inlined en sus páginas padre)
hw_sections = []

immich_base = work / "immich/docs/docs"
for p in sorted(immich_base.rglob("*")):
    if p.suffix not in (".md", ".mdx"):
        continue
    rel = p.relative_to(immich_base).as_posix()
    # Evitar partials huérfanos en el documento final (ya se insertan donde se referencian)
    if rel.startswith("partials/"):
        continue
    raw_txt = p.read_text(encoding="utf-8")
    inlined = inline_partials(raw_txt, p, immich_base)
    cleaned = normalize_mdx(inlined, is_mdx=(p.suffix == ".mdx"))
    hw_sections.append((f"immich/{rel}", cleaned))

jellyfin_base = work / "jellyfin/docs"
for p in sorted(jellyfin_base.rglob("*")):
    if p.suffix not in (".md", ".mdx"):
        continue
    rel = p.relative_to(jellyfin_base).as_posix()
    # Evitar partials con prefijo _ como documentos huérfanos (se insertan en container.md)
    if p.name.startswith("_"):
        continue
    raw_txt = p.read_text(encoding="utf-8")
    inlined = inline_partials(raw_txt, p, jellyfin_base)
    cleaned = normalize_mdx(inlined, is_mdx=(p.suffix == ".mdx"))
    hw_sections.append((f"jellyfin/{rel}", cleaned))

manifest_outputs.append(write_consolidated(
    "immich-jellyfin-hw.md",
    f"Immich ({os.environ['IMMICH_REF']} / OpenVINO) y Jellyfin (Intel QSV / VA-API)",
    f"Fuentes oficiales: immich-app/immich@{os.environ['IMMICH_REF']} ({os.environ['IMMICH_SHA'][:12]}) y jellyfin/jellyfin.org@{os.environ['JELLYFIN_REF']} ({os.environ['JELLYFIN_SHA'][:12]})",
    hw_sections,
))

# 4) restic-backups.md (.rst -> gfm via pandoc + rest-server README.md)
restic_sections = []
restic_base = work / "restic/restic-cli/doc"
for p in sorted(restic_base.rglob("*.rst")):
    res = subprocess.run(
        ["pandoc", "-f", "rst", "-t", "gfm", "--wrap=none", str(p)],
        capture_output=True, text=True, check=True,
    )
    restic_sections.append((f"restic/{p.relative_to(restic_base).as_posix()}", res.stdout.strip()))

rs_readme = work / "restic/rest-server/README.md"
restic_sections.append(("rest-server/README.md", normalize_mdx(rs_readme.read_text(encoding="utf-8"), is_mdx=False)))

manifest_outputs.append(write_consolidated(
    "restic-backups.md",
    f"Restic ({os.environ['RESTIC_REF']}) y rest-server ({os.environ['REST_SERVER_REF']}) — Backups, Retención y Append-Only",
    f"Fuentes oficiales: restic/restic@{os.environ['RESTIC_REF']} ({os.environ['RESTIC_SHA'][:12]}) convertido RST->MD + restic/rest-server@{os.environ['REST_SERVER_REF']}",
    restic_sections,
))

manifest = {
    "generated_at_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "target": "Google NotebookLM (consolidated UTF-8 Markdown sources)",
    "sources_meta": {
        "authelia": {
            "repo": "https://github.com/authelia/authelia",
            "ref": os.environ["AUTHELIA_REF"],
            "sha": os.environ["AUTHELIA_SHA"],
            "llms_index": "https://www.authelia.com/llms.txt",
        },
        "docker": {
            "llms_index": "https://docs.docker.com/llms.txt",
            "discovery_source": "https://docs.docker.com/llms-full.txt (excluded from final corpus to avoid duplication)",
            "ref": "live",
            "md_downloaded": int(os.environ["DOCKER_OK"]),
            "md_skipped_html_fallback": int(os.environ["DOCKER_SKIPPED"]),
        },
        "immich": {
            "repo": "https://github.com/immich-app/immich",
            "ref": os.environ["IMMICH_REF"],
            "sha": os.environ["IMMICH_SHA"],
        },
        "jellyfin": {
            "repo": "https://github.com/jellyfin/jellyfin.org",
            "ref": os.environ["JELLYFIN_REF"],
            "sha": os.environ["JELLYFIN_SHA"],
        },
        "restic": {
            "repo": "https://github.com/restic/restic",
            "ref": os.environ["RESTIC_REF"],
            "sha": os.environ["RESTIC_SHA"],
            "converted_from": "reStructuredText (.rst) via pandoc -t gfm",
        },
        "rest_server": {
            "repo": "https://github.com/restic/rest-server",
            "ref": os.environ["REST_SERVER_REF"],
            "url": f"https://raw.githubusercontent.com/restic/rest-server/{os.environ['REST_SERVER_REF']}/README.md",
        },
    },
    "reference_indices": [
        f"reference/{p.name}" for p in sorted(ref_dir.glob("*")) if p.is_file()
    ],
    "notebooklm_sources": manifest_outputs,
}

manifest_json = json.dumps(manifest, indent=2, ensure_ascii=False) + "\n"
manifest_path = out_dir / "MANIFEST.json"
manifest_path.write_text(manifest_json, encoding="utf-8")

# Guardar copia histórica fechada para control de drift entre corridas
manifests_dir = out_dir / "manifests"
manifests_dir.mkdir(parents=True, exist_ok=True)
dated_name = f"MANIFEST-{datetime.now(timezone.utc).strftime('%Y-%m-%d')}.json"
(manifests_dir / dated_name).write_text(manifest_json, encoding="utf-8")

# Comprobación post-build (tamaño mínimo y fences balanceados)
for item in manifest_outputs:
    if item["bytes"] < 20_000:
        print(f"[WARN] {item['file']} pesa menos de 20 KB ({item['bytes']} bytes)")
    if not item["code_fences_balanced"]:
        print(f"[WARN] {item['file']} tiene bloques de código desbalanceados ({item['code_fences']} fences)")

print(json.dumps(manifest["notebooklm_sources"], indent=2))
PYEOF

echo "==> Completado. Carpeta lista para NotebookLM: $SOURCES_DIR"
