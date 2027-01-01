#!/bin/bash
#
# Plays the game by itself: every script in tests/ taps through one part of it
# and prints "ok" or "FAIL" for each thing it checks. They run at the same time,
# each with its own empty save folder.
#
#   bash scripts/run_tests.sh              all of them
#   bash scripts/run_tests.sh harvest      only tests/harvest.gd
#   LANGUAGE_TO_TEST=es bash scripts/run_tests.sh   in Spanish, where a text
#                                          without a translation fails too

set -uo pipefail
cd "$(dirname "$0")/.."

LOGS="$(mktemp -d)"
trap 'rm -rf "${LOGS}"' EXIT
NAMES=("$@")
if [ ${#NAMES[@]} -eq 0 ]; then
  for file in tests/*.gd; do
    name="$(basename "${file}" .gd)"
    [ "${name}" = base ] || NAMES+=("${name}")
  done
fi

run() {
  mkdir -p "${LOGS}/$1/data" "${LOGS}/$1/cache"
  XDG_DATA_HOME="${LOGS}/$1/data" XDG_CACHE_HOME="${LOGS}/$1/cache" \
    timeout ${LIMIT:-180} godot --headless --path . --fixed-fps 60 -s "res://tests/$1.gd" \
    > "${LOGS}/$1.log" 2>&1
  echo "exit $?" >> "${LOGS}/$1.log"
}

for name in "${NAMES[@]}"; do
  while [ "$(jobs -rp | wc -l)" -ge "$(nproc)" ]; do wait -n; done
  run "${name}" &
done
wait

failed=0
for name in "${NAMES[@]}"; do
  log="${LOGS}/${name}.log"
  passed="$(grep -c '^ok' "${log}")"
  if grep -qE '^FAIL|NO TRANSLATION|SCRIPT ERROR|Parse Error|^exit 124' "${log}" || [ "${passed}" -eq 0 ] \
      || ! grep -q '^FINISHED' "${log}"; then
    failed=1
    echo "FAILED ${name}"
    tail -60 "${log}" | sed 's/^/    /'
  else
    echo "    ok ${name} (${passed} checks)"
  fi
done
exit "${failed}"
