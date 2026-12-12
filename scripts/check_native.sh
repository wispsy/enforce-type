#!/usr/bin/env bash
set -euo pipefail

ev=$1
reports=$2
mkdir -p "$reports"

"$ev" install --group native --locked-wheels .github/locks/native-python-3.14.lock
cp evok.lock "$reports/evok.lock"
"$ev" sync
cmp evok.lock "$reports/evok.lock"
"$ev" env verify
"$ev" exec peaches check src tests --json > "$reports/syntax.json"
"$ev" exec peaches lint --profile wispsy-core-v1 src tests --json > "$reports/core.json"
"$ev" exec peaches test tests --backend unittest --coverage-source src/enforce_type \
  --coverage-kind line --coverage-process-scope worker-only --json > "$reports/tests.json"
python - "$reports/tests.json" <<'PY'
import json
import sys
from pathlib import Path

report = json.loads(Path(sys.argv[1]).read_bytes())
assert report["passed"] and len(report["test_ids"]) == report["counts"]["passed"] > 0
assert not report["blocked_test_ids"] and not report["incomplete_test_ids"]
assert report["coverage_status"]["state"] == "complete"
assert report["coverage"]["statements"] >= report["coverage"]["covered"] > 0
print(report["counts"], report["coverage"]["percent"])
PY

"$ev" build --backend declared --dist "$reports/dist" --receipt "$reports/build.json"
for format in whl tar.gz; do
  uv venv --python 3.14 "$reports/installed-$format"
  uv pip install --python "$reports/installed-$format/bin/python" "$reports/dist/"*."$format"
  "$reports/installed-$format/bin/python" -I -c 'import enforce_type'
  uv pip check --python "$reports/installed-$format/bin/python"
done
