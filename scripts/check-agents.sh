#!/usr/bin/env bash
# Valida el wiring de agentes y skills contra los 4 harnesses soportados.
# Uso: ./scripts/check-agents.sh   (invocado por: make check-agents)
set -uo pipefail

cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)"

errors=0; checks=0

fail() { echo "  [FALLO] $1"; errors=$((errors+1)); }
ok()   { echo "  [ok]    $1"; checks=$((checks+1)); }

echo "== Agentes (.agents/agents/*.md) =="
for f in .agents/agents/*.md; do
  name=$(basename "$f" .md)
  fm_name=$(grep -m1 '^name:' "$f" | sed 's/^name:[[:space:]]*//')
  if grep -qm1 '^---' "$f"; then ok "$f tiene frontmatter"; else fail "$f sin frontmatter YAML"; fi
  [ "$fm_name" = "$name" ] && ok "frontmatter name '$fm_name' == archivo" || fail "frontmatter name '$fm_name' != '$name'"
done

echo "== Skills (.agents/skills/*/SKILL.md) =="
for d in .agents/skills/*/; do
  s="$d/SKILL.md"
  name=$(basename "$d")
  if [ -f "$s" ]; then
    ok "$s existe"
    fm_name=$(grep -m1 '^name:' "$s" | sed 's/^name:[[:space:]]*//')
    [ "$fm_name" = "$name" ] && ok "name '$fm_name' == directorio" || fail "SKILL name '$fm_name' != dir '$name'"
  else
    fail "falta $s"
  fi
done

echo "== Rules (.agents/rules/*.md) =="
if [ -d .agents/rules ]; then
  for f in .agents/rules/*.md; do
    name=$(basename "$f")
    size=$(wc -c < "$f")
    if [ "$size" -lt 12000 ]; then ok "$name tamaño ${size}B < límite Antigravity 12K"; else fail "$name excede 12K (${size}B)"; fi
    grep -qm1 '^description:' "$f" && ok "$name description presente" || fail "$name sin description"
    head -1 "$f" | grep -q '^---' && ok "$name frontmatter delimitado" || fail "$name sin frontmatter YAML"
    grep -qm1 '^globs:' "$f" && ok "$name globs declarados" || { grep -qm1 '^trigger:[[:space:]]*description' "$f" && ok "$name trigger por descripción (sin globs)" || fail "$name sin globs ni trigger declarado"; }
  done
  if grep -rqn '](file:///' .agents/rules/; then fail "enlaces file:/// prohibidos en rules"; else ok "rules sin enlaces absolutos"; fi
else
  echo "  (directorio .agents/rules no existe — omitido)"
fi

echo "== Enlaces prompt->skill (relativos desde .agents/agents/) =="
for f in .agents/agents/*.md; do
  while IFS= read -r link; do
    target=".agents/agents/$link"
    if [ -f "$target" ]; then ok "$(basename "$f") -> $link"; else fail "$(basename "$f") apunta a inexistente: $link"; fi
  done < <(grep -o '](\.\./skills/[^)]*)' "$f" 2>/dev/null | sed 's/^](//; s/)$//')
done

echo "== Referencias opencode.json -> agentes =="
for p in $(grep -o '{file:[^}]*}' opencode.json | sed 's/{file://; s/}//'); do
  [ -f "$p" ] && ok "$p" || fail "$p no existe"
done

echo "== Registro CLAUDE.md -> archivos citados =="
for p in $(grep -o '\.agents/\(agents/[a-z-]*\.md\|skills/[a-z-]*/SKILL\.md\)' CLAUDE.md | sort -u); do
  [ -f "$p" ] && ok "$p" || fail "CLAUDE.md cita ruta inexistente: $p"
done

echo ""
if [ "$errors" -gt 0 ]; then
  echo "RESULTADO: $errors fallos / $checks verificaciones OK" >&2
  exit 1
fi
echo "RESULTADO: wiring íntegro ($checks verificaciones OK)"
