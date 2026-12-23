---
name: qt-qml-bonnes-pratiques
description: Bonnes pratiques Qt 6 QML, Qt Quick et WebEngine pour Kodaka (bindings, composants, mise en page, focus, listes, dialogues, communication avec la page Blockly). À utiliser avant d'écrire, de modifier ou de relire un fichier .qml ou .ui.qml, Window/MainApp.js, ou un appel à runJavaScript.
---

# QML avec Qt 6

## Structure

- Imports **sans numéro de version** : `import QtQuick`, `import QtQuick.Controls`.
- Un composant réutilisable = un fichier, avec une interface claire : `property`, `property alias`, `signal`. L'intérieur ne connaît pas son parent.
- L'enfant émet un signal, le parent décide. `MainApp.qml` branche les signaux sur `MainApp.js`.
- Fichiers `*.ui.qml` : seulement de la présentation, sans fonction ni gestionnaire JavaScript. Le comportement est dans le fichier du même nom sans `Form.ui`.
- **Tout nouveau fichier QML, JS ou image s'ajoute dans `qml.qrc`**, sinon il est introuvable à l'exécution.
- Dans un fichier : `id`, propriétés, signaux, fonctions, propriétés de l'objet, enfants.

## Bindings

- Préférer une déclaration à une affectation : `visible: !root.ready`.
- `x = valeur` dans du JavaScript **détruit le binding** de `x`. Pour le garder : changer la donnée dont il dépend, ou `Qt.binding(function(){ ... })`.
- Pas d'effet de bord ni de calcul lourd dans un binding. Pas de boucle : l'avertissement « Binding loop detected » est un bug.
- Types précis (`int`, `string`, `url`, `bool`) plutôt que `var`. Une valeur que l'extérieur ne doit pas changer : `readonly property`.
- Comparer avec `===`. Une `url` se compare après `toString()`.
- Qualifier les accès par l'id (`root.currentFile`), surtout dans les délégués.

## Signaux

- Paramètres nommés explicitement : `onClosing: function(close){ close.accepted = false }`. L'injection implicite est dépréciée.
- `Connections` : `function onSignal(){}`, et non `onSignal: {}`.
- `Qt.callLater(f)` pour agir après la mise en place de la scène, pas un `Timer` avec un délai au hasard.

## Mise en page et images

- `anchors` ou `Layout`, jamais les deux sur le même élément. Dans un `Layout`, utiliser `Layout.preferredWidth`, pas `width`.
- Pas de taille fixe pour un texte qui peut être traduit : `wrapMode`, `elide`, et une hauteur calculée.
- Une image passée à un autre composant : `icon: Qt.resolvedUrl("../Material/...")`. Un chemin relatif dans une propriété `url` serait sinon résolu depuis le mauvais fichier. C'est un bug déjà rencontré ici.
- Style des contrôles : `Basic` (`qtquickcontrols2.conf`). Les styles natifs refusent la personnalisation de `background` et `contentItem`.

## Listes

- Délégué avec `required property` (`index`, `message`, ...) plutôt que `model.xxx` implicite.
- L'état va dans le modèle, pas dans le délégué : il est détruit quand il sort de l'écran.
- Limiter un modèle qui peut grandir sans fin (`maxMessages` dans la console).

## Texte venant de l'utilisateur

- `textFormat: Text.PlainText` pour tout texte produit par un programme ou lu dans un fichier : sinon `<b>` ou `<img>` serait interprété.
- Texte visible dans `qsTr("... %1").arg(x)`.

## Focus et clavier

- `forceActiveFocus()` appelé par `Qt.callLater` quand l'élément vient d'être créé.
- Une page web peut prendre le focus : `settings.focusOnNavigationEnabled: false` si le clavier appartient au QML.

## Chargement et fermeture

- `Loader { active: false }` pour ce qui sert rarement ou doit être vraiment détruit.
- Fermeture : refuser dans `onClosing`, terminer le travail, puis fermer, **avec un délai maximum** pour ne jamais bloquer la fenêtre.
- Boîtes de dialogue de fichiers : `QtQuick.Dialogs`, propriété `selectedFile` (une `url`), à passer telle quelle à `Utility`.

## WebEngine et la page Blockly

- `QtWebEngineQuick::initialize()` **avant** la création de `QGuiApplication`.
- `runJavaScript` est asynchrone : la réponse arrive dans la fonction de rappel. Dans l'application, passer par `callWorkSpace(script, done, failed)` de `MainApp.js`, qui gère aussi les erreurs.
- Une donnée insérée dans un script passe par `JSON.stringify`, jamais entre guillemets écrits à la main.
- Une fonction appelée depuis QML va dans `Block/AppCore/js/core.js` et rend `kodakaResult(function(){ ... })`, donc `{ok, value}` ou `{ok, error}`.
- Le programme de l'utilisateur ne s'exécute que dans la console, avec son propre profil et son propre `WebEngineView` : une boucle infinie ne doit jamais bloquer l'éditeur.
- `onJavaScriptDialogRequested` : mettre `request.accepted = true`, garder `request`, et toujours finir par `dialogAccept` ou `dialogReject`. Sinon la page reste bloquée.
- Prévoir l'arrêt de la page (`onRenderProcessTerminated`) sans écraser le projet par un espace vide.

## Contrôle

```bash
source .claude/skills/kodaka-tester/scripts/env.sh
qmllint -I "$(qmake6 -query QT_INSTALL_QML)" Window/MonFichier.qml
```

Les avertissements sur `Utility` et `Js` sont attendus (propriété de contexte, fichier JavaScript inclus). Traiter surtout les erreurs, les propriétés inconnues et ce que le changement ajoute.

- [ ] Fichier dans `qml.qrc`
- [ ] Aucun avertissement QML nouveau à l'exécution (`studio.log` de `capture.sh`)
- [ ] Essayé en agrandissant la fenêtre et au clavier
- [ ] Suite complète réussie avec `kodaka-tester`, écran regardé avec `kodaka-lancer`
