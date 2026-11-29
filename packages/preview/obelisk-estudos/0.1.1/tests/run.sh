#!/usr/bin/env sh
set -eu

PACKAGE=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
TMP=$(mktemp -d)
LOCAL_PACKAGES="$TMP/packages"
mkdir -p "$LOCAL_PACKAGES/preview/obelisk-estudos"
ln -s "$PACKAGE" "$LOCAL_PACKAGES/preview/obelisk-estudos/0.1.1"
TEMPLATE_FIXTURE="$PACKAGE/tests/.template-smoke.typ"
THEME_FIXTURE="$PACKAGE/tests/.theme-smoke.typ"
trap 'rm -rf "$TMP"; rm -f "$TEMPLATE_FIXTURE" "$THEME_FIXTURE"' EXIT HUP INT TERM

compile() {
  if ! typst compile --package-path "$LOCAL_PACKAGES" --root "$PACKAGE" "$1" "$2" > /dev/null 2> "$TMP/compile.log"; then
    cat "$TMP/compile.log" >&2
    exit 1
  fi
}

assert_contains() {
  if ! grep -Fq "$2" "$1"; then
    echo "Falha: texto esperado não encontrado: $2" >&2
    exit 1
  fi
}

assert_regex() {
  if ! grep -Eq "$2" "$1"; then
    echo "Falha: padrão esperado não encontrado: $2" >&2
    exit 1
  fi
}

compile "$PACKAGE/tests/numbering-and-author.typ" "$TMP/numbering-and-author.pdf"
pdftotext -layout "$TMP/numbering-and-author.pdf" "$TMP/numbering-and-author.txt"
assert_contains "$TMP/numbering-and-author.txt" AUTOR
for expected in 'CON[[:space:]]+1\.1\.1' 'NORMA[[:space:]]+1\.1\.2' 'DICA[[:space:]]+1\.2\.1' 'Q[[:space:]]+2\.1\.1'; do
  assert_regex "$TMP/numbering-and-author.txt" "$expected"
done

# Compila o template da distribuição usando o pacote local 0.1.1.
cp "$PACKAGE/template/main.typ" "$TEMPLATE_FIXTURE"
compile "$TEMPLATE_FIXTURE" "$TMP/template.pdf"
pdftotext -layout "$TMP/template.pdf" "$TMP/template.txt"
for expected in ESTUDANTE 'História do Brasil' '3.1.1'; do
  assert_contains "$TMP/template.txt" "$expected"
done

if typst compile --package-path "$LOCAL_PACKAGES" --root "$PACKAGE" "$PACKAGE/tests/invalid-author-label.typ" "$TMP/invalid-author-label.pdf" > /dev/null 2> "$TMP/invalid-author-label.log"; then
  echo "Falha: rótulo de capa inválido foi aceito." >&2
  exit 1
fi
assert_contains "$TMP/invalid-author-label.log" "rotulo-autor deve ser"

if typst compile --package-path "$LOCAL_PACKAGES" --root "$PACKAGE" "$PACKAGE/tests/invalid-page.typ" "$TMP/invalid-page.pdf" > /dev/null 2> "$TMP/invalid-page.log"; then
  echo "Falha: margens incompatíveis foram aceitas." >&2
  exit 1
fi
assert_contains "$TMP/invalid-page.log" "As margens excedem as dimensões do papel"

for theme in default monochrome flexoki-light flexoki-dark solarized-light github-light one-light everforest-light catppuccin-latte rose-pine-dawn rose-pine-moon rose-pine; do
  sed "s/theme: \"default\"/theme: \"$theme\"/" \
    "$PACKAGE/tests/theme-smoke.typ" > "$THEME_FIXTURE"
  compile "$THEME_FIXTURE" "$TMP/theme-$theme.pdf"
done

python3 - "$PACKAGE/typst.toml" <<'PY'
import sys
import tomllib
with open(sys.argv[1], "rb") as manifest:
    package = tomllib.load(manifest)["package"]
assert package["categories"] == ["book", "layout"]
assert set(package["disciplines"]) <= {
    "accounting", "agriculture", "anthropology", "archaeology", "architecture",
    "biology", "business", "chemistry", "communication", "computer-science",
    "design", "drawing", "economics", "education", "engineering", "fashion",
    "film", "finance", "geography", "geology", "history", "journalism", "law",
    "linguistics", "literature", "mathematics", "medicine", "music", "painting",
    "philosophy", "photography", "physics", "politics", "psychology", "sociology",
    "theater", "theology", "transportation",
}
PY

echo "Todos os testes passaram."
