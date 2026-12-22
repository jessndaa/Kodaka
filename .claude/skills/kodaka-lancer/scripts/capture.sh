#!/usr/bin/env bash
# Lance Kodaka Studio sur un ecran virtuel, joue des actions, prend des photos.
#   capture.sh [-p projet.kdk] DOSSIER action...
# Actions :
#   clic:X,Y      clic, coordonnees dans la fenetre principale (1000 x 700)
#   texte:abc     frappe au clavier        touche:Return   une touche
#   pause:2       attente en secondes      photo:nom       ecrit DOSSIER/nom.png
set -euo pipefail
if [ -z "${KODAKA_CAPTURE:-}" ]; then
    exec env KODAKA_CAPTURE=1 xvfb-run -a -s "-screen 0 1200x800x24" "${BASH_SOURCE[0]}" "$@"
fi
source "$(dirname "${BASH_SOURCE[0]}")/../../kodaka-tester/scripts/env.sh"

projet=()
if [ "${1:-}" = -p ]; then projet=("$(realpath "$2")"); shift 2; fi
[ $# -ge 1 ] || { sed -n '2,8p' "${BASH_SOURCE[0]}"; exit 1; }
mkdir -p "$1"; sortie="$(realpath "$1")"; shift
studio="$KODAKA_BUILD/app/Studio"
[ -x "$studio" ] || { echo "Compilez d'abord : tester.sh --compiler" >&2; exit 1; }

maison="$(mktemp -d)"
export HOME="$maison" XDG_CONFIG_HOME= XDG_DATA_HOME= LC_ALL=C.UTF-8
openbox >/dev/null 2>&1 & bureau=$!
sleep 1
"$studio" "${projet[@]}" >"$sortie/studio.log" 2>&1 & app=$!
trap 'kill $app $bureau 2>/dev/null || true; wait 2>/dev/null || true; rm -rf "$maison"' EXIT
sleep 8     # logo (4 s) puis chargement de Blockly

# position prevue par MainApp.qml sur un ecran de 1200 pixels
X0=100 Y0=30
for action in "$@"; do
    kill -0 $app 2>/dev/null || { echo "L'application s'est fermee avant : $action"; break; }
    valeur="${action#*:}"
    case "$action" in
        clic:*)   xdotool mousemove $((X0 + ${valeur%,*})) $((Y0 + ${valeur#*,})); sleep .2
                  xdotool click 1; sleep 1 ;;
        texte:*)  xdotool type --delay 50 -- "$valeur"; sleep .5 ;;
        touche:*) xdotool key "$valeur"; sleep .5 ;;
        pause:*)  sleep "$valeur" ;;
        photo:*)  import -window root "$sortie/$valeur.png"; echo "$sortie/$valeur.png" ;;
        *)        echo "action inconnue : $action" >&2; exit 1 ;;
    esac
done
kill -0 $app 2>/dev/null && echo "application encore ouverte" || echo "application fermee"
echo "--- studio.log"; kodaka_filtre <"$sortie/studio.log"
