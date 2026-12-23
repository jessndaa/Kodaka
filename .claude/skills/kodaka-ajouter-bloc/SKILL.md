---
name: kodaka-ajouter-bloc
description: Ajoute ou modifie un bloc de programmation Blockly ou un bloc emoji dans Kodaka (définition, générateurs JavaScript, Python et PHP, boîte à outils, test). À utiliser pour toute demande de nouveau bloc, nouvel emoji, nouvelle catégorie, ou de changement du code exporté par un bloc.
---

# Ajouter un bloc

Fichiers concernés : `Block/AppCore/Addons.js` (définition et générateurs) et `Block/AppCore/index.html` (boîte à outils). Les fichiers `*_compressed.js` sont ceux de Blockly : ne pas les modifier.

## Règles

- **Ne jamais renommer ni supprimer un type de bloc existant** : il est écrit dans les projets `.kdk` des utilisateurs, qui ne s'ouvriraient plus.
- **Toujours écrire les trois générateurs** (JavaScript, Python, PHP). S'il en manque un, tout l'export dans ce langage échoue.
- Les deux fichiers existants n'ont pas les mêmes fins de ligne : `Addons.js` est en CRLF. Les conserver (voir `CLAUDE.md`).
- La version de Blockly est celle de 2017 : `Blockly.JavaScript['type'] = function(block) {...}`, et non `javascriptGenerator.forBlock`.

## Emoji

1. Ajouter une ligne `['Nom_emoji', '🙂']` au tableau `EMOJIS` de `Addons.js`.
2. Ajouter `<block type="Nom_emoji"></block>` dans la catégorie `Emoji` de `index.html`.

Choisir un emoji Unicode 10 (2017) ou plus ancien et sans séquence combinée (pas de U+200D, pas de couleur de peau, pas de drapeau) : les autres manquent sur les vieux appareils. Le générateur et le test existent déjà.

## Autre bloc

1. À la fin de `Addons.js` :

```js
Blockly.Blocks['kodaka_double'] = {
    init: function() {
        this.jsonInit({
            "message0": "le double de %1",
            "args0": [{"type": "input_value", "name": "NUM", "check": "Number"}],
            "output": "Number",
            "colour": 230,
            "tooltip": "Multiplie un nombre par deux"
        });
    }
};
['JavaScript', 'Python', 'PHP'].forEach(function(language) {
    var generator = Blockly[language];
    generator['kodaka_double'] = function(block) {
        var value = generator.valueToCode(block, 'NUM', generator.ORDER_MULTIPLICATIVE
            || generator.ORDER_MULTIPLICATION) || '0';
        return [value + ' * 2', generator.ORDER_MULTIPLICATIVE || generator.ORDER_MULTIPLICATION];
    };
});
```

2. Dans la bonne catégorie de `index.html`, avec un bloc gris (`shadow`) comme valeur de départ :

```xml
<block type="kodaka_double">
  <value name="NUM"><shadow type="math_number"><field name="NUM">2</field></shadow></value>
</block>
```

À retenir :
- un bloc de valeur (`output`) rend `[code, ordre]` ; un bloc d'instruction (`previousStatement`, `nextStatement`) rend une chaîne terminée par `\n` ;
- un texte passe toujours par `generator.quote_(texte)`, jamais par une concaténation de guillemets ;
- le nom d'une variable passe par `generator.variableDB_.getName(...)` ;
- les noms `ORDER_*` diffèrent selon les langages, d'où le `||` ci-dessus ; se tromper d'ordre fait perdre des parenthèses dans le code exporté ;
- `prompt` et `alert` marchent dans la console de Kodaka, mais pas forcément dans un autre environnement JavaScript.

## Vérifier

1. `test_toolbox` contrôle que chaque bloc de la boîte à outils a une définition et ses trois générateurs : `tester.sh Kodaka::test_toolbox`.
2. Pour un bloc qui calcule quelque chose, ajouter un test qui l'exécute dans la console, et exécuter le code exporté avec les vrais `python3` et `php` s'ils sont installés.
3. Suite complète avec le skill `kodaka-tester`, puis une photo de la catégorie avec `kodaka-lancer`.
