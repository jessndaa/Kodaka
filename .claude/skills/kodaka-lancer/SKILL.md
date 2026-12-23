---
name: kodaka-lancer
description: Lance Kodaka Studio sur un écran virtuel, clique dans l'interface et prend des captures d'écran. À utiliser pour voir l'application, vérifier un changement visuel ou une interaction à la souris ou au clavier, ou montrer le résultat à l'utilisateur.
---

# Voir Kodaka Studio fonctionner

Compiler d'abord (voir le skill `kodaka-tester`), puis :

```bash
.claude/skills/kodaka-tester/scripts/tester.sh --compiler
.claude/skills/kodaka-lancer/scripts/capture.sh -p exemples/hello_kodaka.kdk /tmp/kodaka \
    photo:projet clic:20,191 pause:2 photo:console
```

Les photos sont écrites dans le dossier donné. **Les regarder vraiment** avec Read : un script qui se termine sans erreur ne prouve pas que l'écran est bon.

Actions : `clic:X,Y`, `texte:abc`, `touche:Return`, `pause:2`, `photo:nom`. Sans `-p`, la fenêtre d'accueil est affichée par-dessus l'éditeur.

## Coordonnées dans la fenêtre principale (1000 x 700)

| Élément | X,Y |
|---|---|
| Menu | 20,20 |
| Nouveau / Ouvrir / Enregistrer | 20,67 / 20,103 / 20,138 |
| Exécuter | 20,191 |
| Créer .exe / .apk | 20,230 / 20,270 |
| Aide | 20,613 |
| Fermer la fenêtre | 978,20 |
| Catégories : Variables ... Emoji | 165,83 puis tous les 25 pixels jusqu'à 165,258 |

Si un clic semble sans effet, prendre une photo juste avant : c'est souvent la coordonnée qui est fausse, pas l'application.

La console et les dialogues sont modaux : tant qu'ils sont ouverts, les clics dans la fenêtre principale ne font rien.

Limite : ce rendu est celui de Linux. Il ne prouve rien pour Windows, macOS ou Android.
