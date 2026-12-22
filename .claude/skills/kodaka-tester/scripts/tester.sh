#!/usr/bin/env bash
# Compile l'application et les tests, puis lance les tests.
#   tester.sh                          tout
#   tester.sh Kodaka::test_question    un seul test (plusieurs noms possibles)
#   tester.sh --compiler               compilation seulement
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
qmake="$(kodaka_qmake)"

compiler() { # projet, dossier
    mkdir -p "$KODAKA_BUILD/$2"
    (
        cd "$KODAKA_BUILD/$2"
        "$qmake" "$KODAKA_SRC/$1" >qmake.log 2>&1 || { cat qmake.log; exit 1; }
        if ! make -j"$(nproc)" >make.log 2>&1; then
            grep -E 'error|Error|undefined' make.log || tail -30 make.log
            exit 1
        fi
        grep -E 'warning:' make.log || true
    )
    echo "compile : $1"
}
compiler Studio.pro app & a=$!
compiler tests/tests.pro tests & b=$!
wait $a; wait $b
[ "${1:-}" = --compiler ] && exit 0

# dossier personnel jetable : les vrais reglages ne sont pas touches
maison="$(mktemp -d)"
trap 'rm -rf "$maison"' EXIT
cd "$KODAKA_BUILD/tests"
lanceur=()
[ -z "${DISPLAY:-}" ] && lanceur=(xvfb-run -a)
HOME="$maison" XDG_CONFIG_HOME= XDG_DATA_HOME= timeout 600 "${lanceur[@]}" ./tst_kodaka "$@" 2>&1 | kodaka_filtre
