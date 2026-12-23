---
name: kodaka-livrer
description: Prépare une nouvelle version de Kodaka Studio (contrôles avant livraison, numéro de version, paquet Windows avec windeployqt, fichiers nécessaires aux .exe et .apk). À utiliser quand l'utilisateur veut publier, distribuer, empaqueter ou changer de version.
disable-model-invocation: true
---

# Livrer une version

1. **Dépôt propre** : `git status` vide, et suite complète réussie avec le skill `kodaka-tester`.
2. **Version** : la ligne `VERSION =` de `Studio.pro` est la seule à changer ; l'application la reçoit par `KODAKA_VERSION`.
3. **Contrôle visuel** avec `kodaka-lancer` : accueil, chaque exemple, exécution, ouverture d'un ancien projet.
4. **Compilation Windows** (sur une machine Windows, Qt MSVC 2022 64 bits avec WebEngine ; MinGW ne convient pas) :

```
qmake Studio.pro
nmake release
windeployqt --qmldir <dossier des sources> release\Studio.exe
```

5. **Fichiers absents du dépôt**, à copier à côté de `Studio.exe`, sinon la création de programmes affiche « Compilation impossible » :
   - `platform/` avec `untitled4.exe` et ses bibliothèques ;
   - `build-tools/24.0.3/` avec `aapt`, `zipalign` et `app-debug.apk`.
6. **Essai sur un ordinateur sans Qt** : ouvrir un projet, l'exécuter, créer un `.exe` et le lancer, créer un `.apk`, le signer avec `apksigner` et l'installer.
7. Dire clairement à l'utilisateur ce qui n'a pas pu être essayé.

Ne créer une étiquette Git, une publication GitHub ou une pull request que si l'utilisateur le demande.
