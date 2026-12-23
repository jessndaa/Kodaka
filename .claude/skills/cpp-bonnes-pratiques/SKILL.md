---
name: cpp-bonnes-pratiques
description: Bonnes pratiques C++17 avec Qt 6 pour Kodaka (mémoire, erreurs, fichiers, chaînes, QProcess, signaux). À utiliser avant d'écrire, de modifier ou de relire du C++ (utily.cpp, main.cpp, tests/main.cpp) ou d'ajouter une classe exposée au QML.
---

# C++ avec Qt 6

## Avant d'écrire du C++

Dans Kodaka, le C++ ne fait que ce que QML et JavaScript ne peuvent pas faire : fichiers, processus, système. La logique de l'interface reste dans `Window/MainApp.js`.

## Mémoire et durée de vie

- Objet sur la pile, membre par valeur ou `std::unique_ptr` par défaut. Pas de `delete` à la main.
- Un `QObject` créé avec `new` a un parent ; un objet qui a un parent n'est pas aussi dans un `unique_ptr`.
- Pour supprimer un `QObject` qui peut encore recevoir des événements : `deleteLater()`.
- Un objet donné à QML avec `setContextProperty` doit vivre plus longtemps que le moteur : le déclarer **avant** `QQmlApplicationEngine` (voir `main.cpp`).
- Un `QObject` sans parent rendu par une fonction `Q_INVOKABLE` appartient ensuite à QML, qui peut le détruire.
- Ne pas garder de référence ni de `QStringView` vers une chaîne temporaire.

## Classes

- `explicit` pour un constructeur à un argument, `override` pour une redéfinition, `const` pour ce qui ne modifie pas l'objet.
- Membres initialisés dans leur déclaration (`Utily *_utility = nullptr;`).
- `Q_OBJECT` dans toute classe avec signaux, slots ou propriétés. Dans un fichier `.cpp`, terminer par `#include "nom.moc"`.
- Une `Q_PROPERTY` lue par QML a un signal `NOTIFY`, ou `CONSTANT` si elle ne change jamais. N'émettre le signal que si la valeur a changé.
- Suivre le style du fichier : membres `_nom`, accolade sur une nouvelle ligne pour les fonctions, commentaires courts qui expliquent le pourquoi.

## Erreurs

- Aucune erreur ignorée : vérifier `open`, `write`, `commit`, `copy`, `remove`, `waitForStarted`, `exitCode`.
- Dans `Utily`, une fonction qui échoue fait `return fail(tr("..."))` ; QML affiche alors `Utility.errorString`. Le message contient le fichier concerné et la cause.
- Pas d'exception à travers Qt : une exception qui sort d'un slot n'est pas gérée.

## Fichiers et texte

- Écrire avec `QSaveFile`, jamais directement sur le fichier de l'utilisateur : en cas de panne, l'ancienne version reste.
- Convertir un `QUrl` avec `toLocalFile()` (`Utily::localPath`), jamais en coupant `file:///` : les accents, les espaces et les chemins Windows seraient faux.
- UTF-8 partout : `toUtf8()`, `QStringDecoder`. `fromLocal8Bit` seulement pour la sortie d'un programme externe.
- Chemins : `QDir::filePath`, et `QDir::toNativeSeparators` uniquement pour l'affichage.
- Données de l'utilisateur dans `QStandardPaths`, provisoires dans `QTemporaryDir`. Ne pas écrire à côté du programme : le dossier d'installation est souvent protégé.
- Texte affiché : `tr("... %1 ...").arg(valeur)`. S'il y a plusieurs valeurs de type texte, `.arg(a, b)` en un seul appel, pour qu'un `%1` dans `a` ne soit pas remplacé.

## Programmes externes

- `QProcess` avec le programme et une **liste** d'arguments, jamais une commande assemblée dans une chaîne ni `system()`.
- Vérifier dans l'ordre : démarré, fin normale, code de sortie 0.
- `waitForFinished` bloque la fenêtre. Acceptable pour les outils courts d'aujourd'hui ; pour un travail long, utiliser le signal `finished`.

## Signaux, boucles, fils d'exécution

- `connect(objet, &Classe::signal, contexte, [..]{...})` avec un objet de contexte, et non `SIGNAL()/SLOT()`. Ne pas capturer une variable locale par référence dans une lambda appelée plus tard.
- `for (const auto &x : liste)` avec `liste` déclarée `const`, sinon une liste Qt peut être copiée (« detach »).
- Aucun objet d'interface en dehors du fil principal ; communiquer par signaux.
- `QLatin1String` ou `QStringLiteral` pour les constantes comparées ou réutilisées.

## Compatibilité

- C++17 et Qt 6.9 au minimum : ne pas utiliser de fonction plus récente sans changer aussi `Studio.pro` et `README.md`.
- Pas d'API retirée de Qt 5 : `QRegExp`, `QTextCodec`, `QDesktopWidget`, `foreach`.
- Code propre à un système dans `#ifdef Q_OS_WIN` avec une autre branche qui compile ailleurs.
- Un module Qt supplémentaire s'ajoute dans `Studio.pro` **et** dans `tests/tests.pro`, comme un nouveau fichier `.cpp` ou `.h`.

## Relecture

- [ ] Aucun avertissement du compilateur (`tester.sh` les affiche)
- [ ] Chaque échec possible est signalé à l'utilisateur
- [ ] Essayé avec un chemin contenant accents, espaces et `%`
- [ ] Test ajouté dans `tests/tst_app.qml`, suite complète réussie
