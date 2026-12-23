# Kodaka Studio

Application de bureau pour apprendre la programmation avec des blocs, présentée en 2017 à l'Université de Kinshasa. Interface en Qt/QML, blocs avec Google Blockly dans une page Qt WebEngine. L'utilisateur assemble des blocs, exécute le programme dans la console Kodaka, l'enregistre en `.kdk`, l'exporte en JavaScript, Python ou PHP, ou en fait un `.exe` ou un `.apk`.

Répondre en français. Dans le code, garder la langue des commentaires du fichier.

## Commandes

```bash
.claude/skills/kodaka-tester/scripts/installer-qt.sh        # Qt 6.12.1, une fois par machine (Linux)
.claude/skills/kodaka-tester/scripts/tester.sh              # compile et teste tout
.claude/skills/kodaka-tester/scripts/tester.sh Kodaka::test_question
.claude/skills/kodaka-lancer/scripts/capture.sh -p exemples/Liste.kdk /tmp/kodaka photo:ecran
```

Pour Windows et macOS, voir `README.md`. Compiler hors du dépôt.

## Skills du projet (`.claude/skills/`)

| Skill | Quand |
|---|---|
| `kodaka-tester` | après chaque modification et avant chaque commit |
| `kodaka-lancer` | voir l'application, vérifier un changement visuel |
| `kodaka-ajouter-bloc` | nouveau bloc ou nouvel emoji |
| `kodaka-ajouter-exemple` | nouveau projet d'exemple |
| `/kodaka-livrer` | préparer une version (lancé seulement par l'utilisateur) |
| `cpp-bonnes-pratiques` | avant de toucher au C++ |
| `qt-qml-bonnes-pratiques` | avant de toucher au QML ou à `MainApp.js` |

## Architecture

```
main.cpp ── Utility (utily.h/.cpp : fichiers, .exe, .apk, exemples)
   └─ main.qml → Window/MainApp.qml          fenêtre, menus, dialogues
         ├─ Window/MainApp.js                logique : ouvrir, enregistrer, exporter, compiler, quitter
         ├─ Material/WebEngineCorps.qml      page des blocs : Block/AppCore/index.html
         │     ├─ js/workSpace.js            création de l'espace de travail Blockly
         │     ├─ js/core.js                 fonctions appelées par MainApp.js
         │     ├─ Addons.js                  blocs propres à Kodaka (tableau EMOJIS)
         │     └─ git.js                     partage en réseau, seulement avec ?sync=http://hote:port
         └─ Window/KodakaConsole.qml         console : Window/html/ exécute le programme
```

- **QML vers la page** : `callWorkSpace("fonction(...)", done, failed)` appelle `runJavaScript`. Les fonctions de `core.js` rendent `{ok, value}` ou `{ok, error}`.
- **Console** : profil WebEngine séparé et `Loader` détruit à la fermeture, pour qu'une boucle infinie ne bloque pas l'éditeur. `alert` devient un message, `prompt` une question.
- **Erreurs** : le C++ remplit `Utility.errorString`, QML l'affiche avec `root.showError(...)`.
- **Fermeture** : le projet est enregistré automatiquement ; sans nom, dans `Utility.autosaveFile`. Délai maximum de 5 secondes.
- **Tests** : `tests/tst_app.qml` pilote la vraie application grâce à `consoleWindow`, `api` et `lastError` de `MainApp.qml`.

## Règles à respecter

1. **Fins de ligne** : une grande partie des sources est en CRLF, le reste en LF. Garder celles de chaque fichier. Vérifier avec `git ls-files --eol <fichier>` et `git diff --stat` : un fichier entier modifié est le signe d'une erreur. Un remplacement de plusieurs lignes peut échouer sans bruit sur un fichier CRLF.
2. **Types de blocs** : jamais renommés ni supprimés, ils sont dans les projets des utilisateurs.
3. **Trois générateurs par bloc** : JavaScript, Python et PHP.
4. **`qml.qrc`** : tout nouveau fichier chargé par l'application y est ajouté.
5. **Anciens projets** : `readFile` accepte aussi les fichiers non UTF-8 des versions Qt 5. Un projet abîmé ou un bloc inconnu est refusé sans toucher à l'espace de travail ni au fichier ouvert.
6. **Bibliothèques Blockly** (`*_compressed.js`, version de 2017) : ne pas les modifier.
7. **Noms historiques** conservés : `Utily`, `deafault/`, `WindowsStryleIcon`, `onCloseCliked`. Les renommer casse des liens sans rien apporter.
8. **Emojis** : caractères Unicode 10 ou plus anciens, sans séquence combinée, jamais d'images.

## État actuel (décembre 2026)

- Portage de Qt 5 vers Qt 6 terminé (minimum 6.9, essayé avec 6.12.1) ; version 1.1.0 dans `Studio.pro`.
- Les 59 emojis en images ont été remplacés par des caractères Unicode. Les anciennes images restent dans l'historique Git.
- 25 tests réussis sous Linux. **Windows, macOS et Android n'ont pas été essayés.** La création de `.exe` et `.apk` n'a été testée qu'avec de faux outils.

### Limites connues

- `platform/` et `build-tools/24.0.3/`, nécessaires pour créer des `.exe` et `.apk`, ne sont pas dans le dépôt. L'APK produit doit être signé.
- L'interface mélange le français et l'anglais. Des fichiers en français, anglais et lingala existent dans `Block/AppCore/msg/js/langues/`, mais ne sont pas reliés à l'application. Un choix de langue a été proposé, pas décidé.
- Les dossiers `.idea/` et `untitled/` sont d'anciens réglages d'éditeur, sans effet sur l'application.
