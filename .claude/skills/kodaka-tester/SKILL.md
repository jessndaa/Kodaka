---
name: kodaka-tester
description: Installe Qt, compile Kodaka Studio et lance ses tests automatiques. À utiliser après toute modification du C++, du QML, du JavaScript, de qml.qrc ou des exemples, avant chaque commit, quand un test échoue, ou quand Qt / qmake est introuvable.
---

# Compiler et tester Kodaka

Depuis la racine du dépôt (Linux, x86_64 pour l'installation automatique) :

```bash
.claude/skills/kodaka-tester/scripts/installer-qt.sh   # une fois par machine, environ 2,5 Go
.claude/skills/kodaka-tester/scripts/tester.sh         # compile et lance tous les tests (moins d'une minute)
```

- Un ou plusieurs tests : `tester.sh Kodaka::test_question Kodaka::test_exports`
- Compilation seule : `tester.sh --compiler`
- La compilation se fait dans `~/.cache/kodaka/build` (`KODAKA_BUILD` pour changer), jamais dans le dépôt.
- `installer-qt.sh` ne fait rien si un Qt 6.9 ou plus récent est déjà dans le `PATH`.

Sous Windows ou macOS, ces scripts ne servent pas : suivre « Building » et « Testing » dans `README.md`.

## Lire le résultat

La ligne qui compte est `Totals: N passed, 0 failed`. En cas d'échec :

1. Relancer seulement le test qui échoue et lire sa ligne `Loc:`.
2. Corriger la cause dans l'application. Ne jamais désactiver un test ni agrandir un délai sans avoir compris pourquoi.
3. Relancer toute la suite avant le commit.

Les lignes `js:` à propos de `play()` sont normales : Chromium refuse le son avant le premier clic.

## Ajouter un test

Les tests sont dans `tests/tst_app.qml` et pilotent la vraie application. Fonctions utiles déjà présentes :

- `js(script)` : exécute du JavaScript dans la page des blocs et rend la valeur ;
- `exportOf("Python")` : code exporté ;
- `openExample("Liste.kdk")` : ouvre un exemple et attend qu'il soit chargé ;
- `messageCount()` et `consoleWindow.messages.get(i)` : messages de la console ;
- `app.api.<fonction>` : fonctions de `Window/MainApp.js` ; `app.lastError` : dernière erreur affichée.

Tout est asynchrone : attendre avec `tryVerify(...)`, pas avec un `wait()` au hasard. Pour un bug, écrire d'abord le test, vérifier qu'il échoue, puis corriger. `tests/main.cpp` prépare de faux outils Windows et Android dans un dossier temporaire.
