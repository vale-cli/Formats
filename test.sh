#!/bin/sh
#
# Installs the package into a project with `vale sync`, renders each
# format over the same alerts, and checks that what comes out parses.
set -eu

root=$(cd "$(dirname "$0")" && pwd)
vale=${VALE:-vale}
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

cd "$root/test"
"$vale" sync >/dev/null

for format in "$root"/Formats/styles/config/templates/*.tmpl; do
  name=$(basename "$format" .tmpl)
  "$vale" --no-exit --output="$name.tmpl" . >"$out/$name"
  test -s "$out/$name" || { echo "$name: no output"; exit 1; }
done

python3 - "$out" <<'PY'
import json, sys, xml.dom.minidom
out = sys.argv[1]
issues = json.load(open(out + "/gitlab"))
assert len({i["fingerprint"] for i in issues}) == len(issues) == 3, "gitlab: fingerprints"
assert len(json.load(open(out + "/sarif"))["runs"][0]["results"]) == 3, "sarif"
for name in ("rdjsonl", "jsonl"):
    assert len([json.loads(l) for l in open(out + "/" + name) if l.strip()]) == 3, name
xml.dom.minidom.parse(out + "/junit")
lines = open(out + "/github").read().splitlines()
assert len(lines) == 3 and all(l.startswith("::") and "file=a%2Cb.md," in l for l in lines), "github"
assert "**2 errors, 1 warning, 0 suggestions.**" in open(out + "/summary").read(), "summary"
print("ok: 7 formats")
PY
