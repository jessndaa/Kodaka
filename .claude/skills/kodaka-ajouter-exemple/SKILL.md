---
name: kodaka-ajouter-exemple
description: Ajoute ou modifie un projet d'exemple .kdk dans Kodaka, avec son bouton dans la fenêtre d'accueil. À utiliser pour toute demande de nouvel exemple, de tutoriel ou de programme de démonstration.
---

# Ajouter un exemple

Un projet `.kdk` est le XML des blocs. Le plus sûr est de composer les blocs dans Kodaka et d'enregistrer le projet ; sinon partir de `exemples/hello_kodaka.kdk`.

1. **Fichier** : `exemples/mon_exemple.kdk`, en UTF-8, sans accent ni espace dans le nom.
2. **Ressource** : `<file>exemples/mon_exemple.kdk</file>` dans `qml.qrc`. Sans cette ligne, l'exemple est introuvable une fois l'application installée.
3. **Image** (facultative) : un PNG dans `Material/Tool/deafault/` (l'orthographe du dossier est voulue), à ajouter aussi dans `qml.qrc`.
4. **Bouton** dans la grille de `Material/OpenDialogForm.ui.qml` (trois colonnes, six places dont cinq prises) :

```qml
ButtonEnter {
    id: exMonExemple
    source: "Tool/deafault/divers.png"
    Text {
        x: 8
        y: 55
        color: "#747474"
        text: qsTr("Mon exemple")
        font.pixelSize: 10
    }
}
```

   et, en haut du même fichier, `property alias exMonExemple: exMonExemple`.
5. **Action** dans `welcomeDialog` de `Window/MainApp.qml` : `exMonExemple.onClicked: openExample("mon_exemple.kdk")`.
6. **Test** : ajouter `"mon_exemple"` à la liste `names` de `test_exports` dans `tests/tst_app.qml`. Ce test exige que l'exemple affiche au moins un message.

Les fichiers QML et `qml.qrc` sont en CRLF : conserver leurs fins de ligne.

Vérifier avec `kodaka-tester`, puis exécuter l'exemple pour de vrai :

```bash
.claude/skills/kodaka-lancer/scripts/capture.sh -p exemples/mon_exemple.kdk /tmp/kodaka photo:blocs clic:20,191 pause:2 photo:console
```
