# A charger avec "source" : trouve Qt et prepare l'environnement sans ecran.
# KODAKA_QT    : dossier de l'installation faite par installer-qt.sh
# KODAKA_BUILD : dossier de compilation (toujours hors du depot)
export KODAKA_QT="${KODAKA_QT:-$HOME/.cache/kodaka/qt}"
export KODAKA_BUILD="${KODAKA_BUILD:-$HOME/.cache/kodaka/build}"
KODAKA_SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../../.." && pwd)"
export KODAKA_SRC

if [ -x "$KODAKA_QT/envs/qt/bin/qmake6" ]; then
    export CONDA_PREFIX="$KODAKA_QT/envs/qt"
    export PATH="$CONDA_PREFIX/bin:$CONDA_PREFIX/lib/qt6/bin:$PATH"
fi

# Qt demande une locale UTF-8
case "${LC_ALL:-${LANG:-}}" in *[Uu][Tt][Ff]*8*) ;; *) export LC_ALL=C.UTF-8 ;; esac

# Machine virtuelle ou conteneur : pas de carte graphique, et le bac a sable de
# Chromium refuse de demarrer avec le compte root.
export QT_QUICK_BACKEND=software LIBGL_ALWAYS_SOFTWARE=1
export QTWEBENGINE_CHROMIUM_FLAGS="--disable-gpu"
if [ "$(id -u)" = 0 ]; then export QTWEBENGINE_DISABLE_SANDBOX=1; fi

kodaka_qmake() {
    local q v
    for q in qmake6 qmake; do
        v="$("$q" -query QT_VERSION 2>/dev/null)" || continue
        if [ "$(printf '6.9.0\n%s\n' "$v" | sort -V | head -1)" = 6.9.0 ]; then
            echo "$q"
            return 0
        fi
    done
    echo "Qt 6.9 ou plus recent est introuvable : lancez installer-qt.sh" >&2
    return 1
}

# messages sans importance sur une machine sans carte son, D-Bus ni carte graphique
kodaka_filtre() { grep --line-buffered -vE '^ALSA lib|alsa_util|dbus/bus\.cc|Vulkan|DRI3|GPUInfo|Sandboxing disabled' || true; }
