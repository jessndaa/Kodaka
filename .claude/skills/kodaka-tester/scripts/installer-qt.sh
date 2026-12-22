#!/usr/bin/env bash
# Installe Qt 6 + WebEngine (conda-forge, environ 2,5 Go) et les outils d'ecran
# virtuel. Linux x86_64. Ne fait rien si tout est deja la.
set -euo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"

manquants=()
command -v xvfb-run >/dev/null || manquants+=(xvfb)
command -v xdotool  >/dev/null || manquants+=(xdotool)
command -v openbox  >/dev/null || manquants+=(openbox)
command -v import   >/dev/null || manquants+=(imagemagick)
fc-list 2>/dev/null | grep -qi emoji || manquants+=(fontconfig fonts-noto-color-emoji)
if [ ${#manquants[@]} -gt 0 ]; then
    if [ "$(id -u)" = 0 ] && command -v apt-get >/dev/null; then
        apt-get update -qq || true
        apt-get install -y -qq "${manquants[@]}" >/dev/null
    else
        echo "A installer avec le gestionnaire de paquets : ${manquants[*]}" >&2
        exit 1
    fi
fi

if kodaka_qmake >/dev/null 2>&1; then
    echo "Qt $($(kodaka_qmake) -query QT_VERSION) est deja installe"
    exit 0
fi

MAMBA=2.10.0-0
mkdir -p "$KODAKA_QT/outil"
if [ ! -x "$KODAKA_QT/outil/bin/micromamba" ]; then
    curl -fsSL "https://conda.anaconda.org/conda-forge/linux-64/micromamba-$MAMBA.tar.bz2" \
        | tar xj -C "$KODAKA_QT/outil" bin/micromamba
fi
# certificat du proxy dans les sessions Claude Code en ligne
[ -f /root/.ccr/ca-bundle.crt ] && export SSL_CERT_FILE=/root/.ccr/ca-bundle.crt
"$KODAKA_QT/outil/bin/micromamba" create -y -q -r "$KODAKA_QT" -n qt \
    -c conda-forge --override-channels \
    "qt6-main=${KODAKA_QT_VERSION:-6.12.1}" qt6-webengine \
    cxx-compiler make libgl-devel libegl-devel libopengl-devel

source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
echo "Qt $($(kodaka_qmake) -query QT_VERSION) installe dans $KODAKA_QT"
