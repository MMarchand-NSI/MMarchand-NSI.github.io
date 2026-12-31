# Projet : le Mastermind

L'ordinateur cache une combinaison de quatre pions colorés. À chaque proposition, il répond combien de pions sont de la bonne couleur **à la bonne place**, et combien sont de la bonne couleur **à la mauvaise place**. Dix essais pour trouver.

Dans ce projet, l'interface est **entièrement fournie** : tu n'écris pas une ligne de QML. Tout ton travail est en Python, et il tient dans six fonctions. Quatre calculent, dans un fichier qui ignore jusqu'à l'existence d'une fenêtre, et se vérifient donc sans en ouvrir aucune. Les deux dernières réagissent aux clics.

!!! tip "Pré-requis"
    Ce projet fait suite à [Devine le nombre](devine-nombre.md), dont il reprend le squelette (un secret tiré au hasard, retenu entre les clics, et une réponse qui dépend d'une comparaison) et [Décoder un numéro de sécurité sociale](secu.md), dont il reprend le parcours de chaîne caractère par caractère.

    Il suppose en plus :

    - les **boucles** `for` avec `range(0, n)` et le parcours d'une chaîne ([boucle-for.md](../../premiere/prog/boucle-for.md))
    - les **fonctions qui renvoient une valeur**, et leurs tests ([specification-tests.md](../../premiere/prog-bases/specification-tests.md))
    - la portée des variables et `global` ([scope.md](../../premiere/prog-bases/scope.md))
    - le module `random` ([modules.md](../../premiere/prog/modules.md))
    - le partage en deux fichiers, `from <fichier> import <fonction>` ([modules.md](../../premiere/prog/modules.md)).

## Les règles, et la seule chose à bien comprendre

![Un plateau de mastermind en bois](mastermind-plateau.png)

La combinaison secrète est une suite de **4 pions**, chacun d'une des **6 couleurs** jouables. Une couleur peut apparaître plusieurs fois.

Après chaque proposition, le jeu affiche à droite de la ligne jusqu'à quatre petits points :

- un point **plein** par pion de la bonne couleur **à la bonne place**
- un point **creux** (un simple cercle) par pion de la bonne couleur mais **à la mauvaise place**
- un point **sombre** pour chaque pion qui ne compte ni dans l'un ni dans l'autre.

!!! warning "Les points ne disent pas lesquels"
    Les points ne sont pas rangés en face des pions auxquels ils correspondent. Savoir qu'il y a « un bien placé » ne dit pas **lequel** est bien placé. C'est précisément ce qui fait le jeu.

Un exemple complet, qui servira de test tout au long du projet. La combinaison est `OVJB` et le joueur propose `VOJA` :

| | position 0 | position 1 | position 2 | position 3 |
|---|---|---|---|---|
| **combinaison** | O | V | J | B |
| **proposition** | V | O | J | A |

Le `J` est au bon endroit, donc **1 bien placé**. Le `V` et le `O` sont bien dans la combinaison mais pas à ces places, donc **2 mal placés**. Le `A` n'est pas dans la combinaison, il ne compte pas.

## Modélisation : une combinaison est une chaîne

Chaque couleur est désignée par **une lettre**, et une combinaison est une **chaîne de 4 caractères** comme `"RVBJ"`. Les six couleurs jouables sont celles de la chaîne `"RVBJOM"` : **R**ouge, **V**ert, **B**leu, **J**aune, **O**range, **M**auve.

C'est le même choix de modélisation que dans le projet de sécurité sociale : une suite d'informations, chacune repérée par sa **position** dans une chaîne. Et les pastilles de la palette portent leur lettre, pour que le lien entre ce que tu cliques et ce que ton programme lit soit visible.

## Cahier des charges

L'application doit :

1. tirer au hasard, au démarrage, une **combinaison** de 4 lettres parmi les 6 couleurs, et la garder cachée
2. afficher la proposition du joueur sur la **première ligne libre** du plateau dès qu'il valide
3. afficher à côté d'elle le **verdict** : nombre de bien placés, nombre de mal placés
4. faire passer la ligne active à la suivante, et afficher le numéro de l'essai en cours
5. si la proposition est exacte, **dévoiler la combinaison** et annoncer la victoire avec le nombre d'essais
6. au bout des **10 essais** sans trouver, dévoiler la combinaison et annoncer la défaite
7. ne plus rien accepter une fois la partie terminée, jusqu'à ce qu'on clique sur **Nouvelle partie**
8. **Nouvelle partie** efface le plateau, recache la combinaison et en tire une nouvelle.

## L'interface : le QML est fourni intégralement

Tu n'as **rien à modifier** dans ce fichier. Il faut en revanche le **lire** : c'est lui qui fixe le nom de chaque composant, donc le nom que ton Python devra utiliser pour le retrouver avec `findChild`.

[Télécharger mastermind.qml](mastermind.qml)

Trois choses seulement t'intéressent dans ce fichier. D'abord les **réglages**, tout en haut, que ton programme va lire au lieu de les recopier :

```qml title="mastermind.qml (extrait)"
ApplicationWindow {
    id: fenetre
    // ...

    // Réglages de la partie. Le Python les LIT, il ne les modifie pas.
    property int taille: 4                // longueur de la combinaison
    property string couleurs: "RVBJOM"    // lettres des couleurs jouables
    property int essais: 10               // nombre de lignes du plateau

    // Proposition en cours de saisie. Les clics sur la palette la
    // construisent, le Python la lit au moment où on valide.
    property string proposition: ""
```

!!! note "Pourquoi lire les réglages au lieu de les écrire"
    Si tu écris `4` dans ton Python, tu as la même information à deux endroits, et un jour les deux ne seront plus d'accord. En lisant `fenetre.property("taille")`, ton programme s'adapte tout seul le jour où le QML passe à 5 pions.

Ensuite, la **couleur de chaque lettre**, qui n'est codée qu'en QML. Ton Python ne manipule jamais de couleurs, seulement des lettres :

```qml title="mastermind.qml (extrait)"
    function couleurDe(lettre) {
        if (lettre === "R") return "#e94f48"    // Rouge
        if (lettre === "V") return "#39b86b"    // Vert
        if (lettre === "B") return "#3b8ede"    // Bleu
        if (lettre === "J") return "#f2c230"    // Jaune
        if (lettre === "O") return "#ef8c32"    // Orange
        if (lettre === "M") return "#9b59d0"    // Mauve
        return "#26313f"                        // emplacement vide
    }
```

Enfin, les `objectName`, qui sont les seules poignées par lesquelles ton Python touche l'interface.

## Qui fait quoi

Lis ce tableau avant d'écrire une ligne. Il dit ce que tu n'as **pas** à faire.

| Le QML s'en occupe tout seul | Ton Python s'en occupe |
|---|---|
| construire la proposition quand on clique sur la palette | tirer la combinaison secrète et la retenir |
| retirer le dernier pion quand on clique sur **Effacer** | juger une proposition : bien placés, mal placés |
| garder **Valider** grisé tant que la proposition n'a pas 4 pions | écrire la proposition et son verdict sur la bonne ligne |
| dessiner les pions, les points du verdict, les points d'interrogation | détecter la victoire, la défaite, et remettre à zéro |

Et voici le contrat exact, c'est-à-dire tout ce que ton Python peut dire à l'interface :

| `objectName` | ce que ton Python en fait |
|---|---|
| la fenêtre (pas de `findChild`) | **lit** `taille`, `couleurs`, `essais` et `proposition`, **écrit** `proposition` pour la vider |
| `ligne0` à `ligne9` | **écrit** `proposition` (une chaîne), `bienPlaces` (un entier), `malPlaces` (un entier), `active` (un booléen) |
| `secret` | **écrit** `combinaison` (une chaîne) et `cachee` (un booléen) |
| `message` | **écrit** `text` |
| `btn_valider`, `btn_nouvelle` | branche un callback avec `clicked.connect(...)` |
| `btn_effacer` | **rien du tout**, le QML le gère seul |

!!! note "`active`, et à quoi il sert"
    Mettre `active` à `True` sur une ligne l'entoure d'un liseré clair : c'est ainsi que le joueur voit où sa prochaine proposition va s'écrire. Une seule ligne doit être active à la fois, ce qui veut dire qu'il faut penser à **éteindre** l'ancienne.

## Les quatre fichiers

Un projet PySide6 tient déjà en deux fichiers, l'interface et le programme. Celui-ci en a **quatre**, et la raison tient en une phrase : tes fonctions de calcul doivent pouvoir être testées **sans ouvrir de fenêtre**, donc elles ne peuvent pas habiter le fichier qui en ouvre une.

| fichier | ce qu'il contient | qui l'écrit |
|---|---|---|
| `mastermind.qml` | l'interface | fourni, tu n'y touches pas |
| `mastermind.py` | les quatre fonctions de calcul, sans aucune interface | **toi** |
| `mastermind_test.py` | les tests de trois de ces fonctions | fourni |
| `app.py` | l'interface branchée, et les deux fonctions qui réagissent aux clics | **toi**, pour ces deux fonctions |

Les quatre sont dans le même répertoire.

!!! abstract "C'est la convention de l'année, pas une invention du projet"
    Les tests vivent dans un fichier `<module>_test.py` posé à côté du module, une fonction par test, nommée `test_` suivi du nom testé, et `pytest` les joue. Relis [Spécification et tests](../../premiere/prog-bases/specification-tests.md) si cette forme ne te dit rien encore.

### `mastermind.py`, les calculs

Aucune ligne de PySide6 ici. Ce fichier ne sait pas qu'une interface existe, et c'est exactement ce qui le rend testable.

```python title="mastermind.py"
"""Les calculs du Mastermind, sans interface."""

from random import choice


def genere_combinaison(n: int, couleurs: str) -> str:
    """Renvoie une combinaison de n lettres tirées au hasard dans couleurs."""
    pass  # à compléter


def occurrences(mot: str, lettre: str) -> int:
    """Compte le nombre de fois que lettre apparaît dans mot."""
    pass  # à compléter


def bien_places(combinaison: str, proposition: str) -> int:
    """Compte les pions de la bonne couleur à la bonne place.

    Les deux chaînes ont la même longueur.
    """
    pass  # à compléter


def mal_places(combinaison: str, proposition: str, couleurs: str) -> int:
    """Compte les pions de la bonne couleur à la mauvaise place.

    couleurs est la chaîne des couleurs jouables, par exemple "RVBJOM".
    """
    pass  # à compléter
```

!!! note "Pourquoi `mal_places` prend les couleurs en paramètre"
    Pour compter, cette fonction doit passer en revue les six couleurs jouables. Elle pourrait aller les chercher dans l'interface, mais elle cesserait alors d'être testable toute seule. Une fonction qui reçoit **tout ce dont elle a besoin** par ses paramètres ne dépend de rien, et c'est ce qui permet de la vérifier sans rien lancer.

### `mastermind_test.py`, le contrat

Ce fichier est **fourni, et complet**. Lis-le avant d'écrire la moindre ligne : il dit exactement ce que tes fonctions doivent rendre, sur des cas choisis. Tu peux lui ajouter tes propres cas, pas en retirer.

```python title="mastermind_test.py"
"""Tests de mastermind.py."""

from mastermind import occurrences, bien_places, mal_places


def test_occurrences() -> None:
    assert occurrences("RVBJ", "V") == 1
    assert occurrences("RRVR", "R") == 3
    assert occurrences("RVBJ", "M") == 0


def test_bien_places() -> None:
    assert bien_places("OVJB", "VOJA") == 1
    assert bien_places("RVBJ", "RVBJ") == 4
    assert bien_places("RVBJ", "JBVR") == 0


def test_mal_places() -> None:
    assert mal_places("OVJB", "VOJA", "RVBJOM") == 2
    assert mal_places("RVBJ", "RVBJ", "RVBJOM") == 0
    assert mal_places("RRVB", "VRRR", "RVBJOM") == 2
```

Pour les jouer, depuis la racine de ton dépôt :

```bash
uv run pytest
```

!!! question "Avant de commencer, fais échouer les tests"
    Lance `uv run pytest` tout de suite, alors que les quatre fonctions ne font encore rien. Tu dois obtenir trois échecs. Lis le premier en entier et réponds sur ton cahier : quelle valeur le test attendait-il, et laquelle a-t-il obtenue ?

    ??? warning "Correction"
        Les trois tests échouent, et le premier affiche une ligne du genre `assert None == 1`, avec la ligne du fichier de test fautive. `None` est ce que renvoie une fonction dont le corps est `pass`, c'est-à-dire une fonction qui ne renvoie rien. C'est le message que tu reverras le plus souvent cette année, et il dit toujours la même chose : il manque un `return`.

!!! note "`genere_combinaison` n'a pas de test, et c'est normal"
    Elle tire au hasard, donc deux appels ne donnent pas le même résultat et aucun `assert` ne peut la décrire. Tu la vérifieras autrement, en l'appelant une dizaine de fois et en regardant ce qui sort.

### `app.py`, l'interface

Crée `app.py` à côté des trois autres. Tout ce qui suit est fourni, sauf le corps des deux fonctions.

```python title="app.py"
import sys
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine

from mastermind import genere_combinaison, bien_places, mal_places

app = QGuiApplication(sys.argv)
engine = QQmlApplicationEngine()
engine.load("mastermind.qml")

fenetre      = engine.rootObjects()[0]
secret       = fenetre.findChild(object, "secret")
message      = fenetre.findChild(object, "message")
btn_valider  = fenetre.findChild(object, "btn_valider")
btn_nouvelle = fenetre.findChild(object, "btn_nouvelle")

# Les réglages sont lus dans le QML, jamais recopiés ici.
TAILLE   = fenetre.property("taille")
COULEURS = fenetre.property("couleurs")
ESSAIS   = fenetre.property("essais")

# Les dix lignes du plateau, dans l'ordre : lignes[0] est la première.
lignes = []
for i in range(0, ESSAIS):
    lignes.append(fenetre.findChild(object, "ligne" + str(i)))

# L'état de la partie, retenu d'un clic à l'autre.
combinaison = ""
essai = 0
finie = False


def valider() -> None:
    """Callback du bouton Valider : juge la proposition et avance d'une ligne."""
    pass  # à compléter


def nouvelle_partie() -> None:
    """Callback du bouton Nouvelle partie : efface le plateau et tire une combinaison."""
    pass  # à compléter


btn_valider.clicked.connect(valider)
btn_nouvelle.clicked.connect(nouvelle_partie)

nouvelle_partie()

sys.exit(app.exec())
```

!!! warning "L'ordre de travail n'est pas négociable"
    Les quatre fonctions de `mastermind.py` d'abord, jusqu'à ce que `uv run pytest` soit vert. Les deux de `app.py` ensuite. Dans l'autre sens, tu chercherais une erreur d'affichage qui serait en réalité une erreur de calcul, et tu la chercherais au mauvais endroit.

## Étape 1 (`mastermind.py`) - `genere_combinaison`

!!! question "Tirer la combinaison"
    Complète `genere_combinaison` pour qu'elle renvoie une chaîne de `n` lettres, chacune tirée au hasard dans `couleurs`. Les répétitions sont permises et même souhaitables : `"RRVR"` est une combinaison valable.

    ??? tip "Indice léger"
        C'est le motif de l'accumulateur de chaîne, déjà écrit plusieurs fois en cours : une chaîne vide avant la boucle, et on y ajoute un caractère à chaque tour.

    ??? tip "Indice plus précis"
        `choice(couleurs)` renvoie un caractère au hasard de la chaîne `couleurs`. Tu connais `choice` sur une liste, et il fonctionne de la même façon sur une chaîne, qui est aussi une suite d'éléments.

    ??? warning "Correction"
        ```python
        def genere_combinaison(n: int, couleurs: str) -> str:
            """Renvoie une combinaison de n lettres tirées au hasard dans couleurs."""
            resultat = ""
            for i in range(0, n):
                resultat = resultat + choice(couleurs)
            return resultat
        ```

    Vérifie-la en l'appelant une dizaine de fois dans la console, et en regardant si tu obtiens bien quatre lettres prises dans `"RVBJOM"`. C'est la seule des quatre qu'aucun test ne couvre.

## Étape 2 (`mastermind.py`) - `occurrences`

!!! question "Compter une lettre dans une chaîne"
    Complète `occurrences` pour qu'elle renvoie le nombre de fois que `lettre` apparaît dans `mot`.

    ??? tip "Indice léger"
        Un compteur à zéro avant la boucle, un parcours de `mot` caractère par caractère, et une condition dans la boucle.

    ??? warning "Correction"
        ```python
        def occurrences(mot: str, lettre: str) -> int:
            """Compte le nombre de fois que lettre apparaît dans mot."""
            n = 0
            for c in mot:
                if c == lettre:
                    n = n + 1
            return n
        ```

    Lance `uv run pytest`. Tu dois passer de trois échecs à deux : `test_occurrences` est vert, les deux autres restent rouges.

!!! info "Python sait déjà le faire"
    La méthode `"RRVR".count("R")` renvoie `3` directement. On écrit quand même `occurrences` à la main, parce que c'est le même geste que tu auras à refaire sur des données où aucune méthode toute faite n'existe. Une fois le projet fini, remplace son corps par `return mot.count(lettre)` et relance `uv run pytest` : rien ne doit bouger, ni dans son test, ni dans celui de `mal_places` qui l'appelle.

## Étape 3 (`mastermind.py`) - `bien_places`

!!! question "Les pions à la bonne place"
    Complète `bien_places` pour qu'elle renvoie le nombre de positions où les deux chaînes portent la même lettre.

    ??? tip "Indice léger"
        Ici, le parcours caractère par caractère ne suffit pas : il faut comparer **deux** chaînes à la **même** position. Il faut donc parcourir les **positions**, pas les caractères.

    ??? tip "Indice plus précis"
        `for i in range(0, len(combinaison))`, puis à l'intérieur compare `combinaison[i]` et `proposition[i]`.

    ??? warning "Correction"
        ```python
        def bien_places(combinaison: str, proposition: str) -> int:
            """Compte les pions de la bonne couleur à la bonne place.

            Les deux chaînes ont la même longueur.
            """
            n = 0
            for i in range(0, len(combinaison)):
                if combinaison[i] == proposition[i]:
                    n = n + 1
            return n
        ```

    Un échec de moins. `test_bien_places` vérifie entre autres que `bien_places("OVJB", "VOJA")` vaut `1`, le chiffre de l'exemple du début de page.

## Étape 4 (`mastermind.py`) - `mal_places`

Avant d'écrire quoi que ce soit, prends un cas et regarde ce qui se passe.

!!! question "Prédire avant de coder"
    La combinaison est `RRVB`, la proposition est `VRRR`. Sur ton cahier, sans programmer :

    1. combien de pions sont **bien placés** ?
    2. combien de **R** y a-t-il dans la combinaison ? dans la proposition ? combien de **R** peuvent donc être comptés, au total, bien placés et mal placés confondus ?
    3. combien de pions sont **mal placés** ?

    ??? warning "Correction"
        1. Un seul : le `R` en position 1.
        2. Deux `R` dans la combinaison, trois dans la proposition. On ne peut en compter que **deux**, parce qu'un troisième `R` proposé ne correspond à aucun `R` caché. Le nombre de pions d'une couleur qui comptent est donc le **plus petit** des deux nombres d'apparitions.
        3. Deux `R` comptent en tout, dont un est bien placé, donc il reste **1 R mal placé**. Le `V` est dans la combinaison et pas à sa place, cela fait **1** de plus. Total : **2 mal placés**.

C'est toute la méthode, et elle se résume en une phrase : pour chaque couleur, le nombre de pions qui **comptent** est le plus petit des deux nombres d'apparitions. En les additionnant sur les six couleurs, on obtient le total des pions qui comptent, bien placés **et** mal placés mélangés. Il ne reste qu'à retirer les bien placés, qu'on sait déjà compter.

!!! question "Écrire `mal_places`"
    Complète `mal_places` en suivant cette méthode. Tu as déjà tout ce qu'il faut : `occurrences`, `bien_places`, et le paramètre `couleurs`.

    ??? tip "Indice léger"
        Un accumulateur, un parcours des six lettres de `couleurs`, et une soustraction tout à la fin.

    ??? tip "Indice plus précis"
        `min(a, b)` renvoie le plus petit de deux nombres. Pour chaque couleur `c`, ajoute `min(occurrences(combinaison, c), occurrences(proposition, c))` à ton accumulateur. Puis renvoie cet accumulateur moins `bien_places(combinaison, proposition)`.

    ??? question "Avant d'ouvrir la correction"
        Écris une phrase sur ton cahier : pourquoi `min` et pas `+` ? Qu'est-ce qui serait compté deux fois si on additionnait ?

        Une phrase suffit, et elle doit parler de ton code. C'est ce geste qui fait la différence entre finir l'exercice et savoir le refaire seul.

    ??? warning "Correction"
        ```python
        def mal_places(combinaison: str, proposition: str, couleurs: str) -> int:
            """Compte les pions de la bonne couleur à la mauvaise place.

            couleurs est la chaîne des couleurs jouables, par exemple "RVBJOM".
            """
            communs = 0
            for c in couleurs:
                communs = communs + min(occurrences(combinaison, c),
                                        occurrences(proposition, c))
            return communs - bien_places(combinaison, proposition)
        ```
        Remarque que `mal_places` **appelle** `bien_places`. Les quatre premières fonctions ne sont pas quatre travaux séparés : chacune se sert des précédentes, et c'est pour cela qu'on les a écrites dans cet ordre.

    `uv run pytest` doit maintenant être entièrement vert, y compris sur le cas `("RRVB", "VRRR")` que tu viens de traiter à la main. `mastermind.py` est fini, tu peux passer à `app.py`.

!!! danger "Le piège à ne pas écrire"
    Une méthode qui vient naturellement est : pour chaque lettre de la proposition, regarder si elle est présente dans la combinaison, et compter. Elle donne le bon résultat tant qu'aucune couleur n'est répétée, et **se trompe dès qu'il y a un doublon**. Sur `("RRVB", "VRRR")`, elle compte 4 pions présents (le `V`, puis les trois `R`, alors que la combinaison n'en contient que deux), et donc 3 mal placés après soustraction au lieu de 2. Un programme qui réussit tous tes essais à la main peut être faux sur un cas que tu n'as pas essayé : c'est précisément à cela que sert le fichier de test fourni.

## Étape 5 (`app.py`) - `valider`

C'est la première fonction qui touche l'interface. Elle ne calcule presque rien, elle **orchestre** : elle demande le verdict aux fonctions précédentes, l'écrit au bon endroit, et décide de la suite.

!!! question "Juger une proposition"
    Complète `valider`. Dans l'ordre :

    1. si la partie est `finie`, ne rien faire du tout (`return`)
    2. lire la proposition dans la fenêtre avec `fenetre.property("proposition")`
    3. calculer `bien` et `mal` avec les deux fonctions de `mastermind.py`, en passant `COULEURS` à `mal_places`
    4. écrire sur `lignes[essai]` la proposition, `bienPlaces`, `malPlaces`, et éteindre son `active`
    5. vider la proposition de la fenêtre pour que le joueur reparte d'une rangée vide
    6. passer à l'essai suivant
    7. selon le cas, annoncer la victoire, la défaite, ou allumer la ligne suivante et afficher le numéro d'essai.

    ??? tip "Indice léger"
        Deux variables doivent survivre à la fin de la fonction, `essai` et `finie`. Relis [scope.md](../../premiere/prog-bases/scope.md) : il faut les déclarer `global` en première ligne.

    ??? tip "Indice plus précis"
        La victoire se teste par `bien == TAILLE`, la défaite par `essai == ESSAIS` **après** avoir incrémenté `essai`. Dans les deux cas, on dévoile la combinaison avec `secret.setProperty("combinaison", combinaison)` puis `secret.setProperty("cachee", False)`, et on met `finie` à `True`.

    ??? question "Avant d'ouvrir la correction"
        Écris sur ton cahier ce qui se passerait sans le `if finie: return` de la première ligne, si le joueur cliquait encore sur **Valider** après avoir perdu. Quelle ligne du plateau serait visée ?

    ??? warning "Correction"
        ```python
        def valider() -> None:
            """Callback du bouton Valider : juge la proposition et avance d'une ligne."""
            global essai, finie
            if finie:
                return
            proposition = fenetre.property("proposition")
            bien = bien_places(combinaison, proposition)
            mal = mal_places(combinaison, proposition, COULEURS)

            lignes[essai].setProperty("proposition", proposition)
            lignes[essai].setProperty("bienPlaces", bien)
            lignes[essai].setProperty("malPlaces", mal)
            lignes[essai].setProperty("active", False)
            fenetre.setProperty("proposition", "")
            essai = essai + 1

            if bien == TAILLE:
                finie = True
                secret.setProperty("combinaison", combinaison)
                secret.setProperty("cachee", False)
                message.setProperty("text", "Gagné en " + str(essai) + " essais !")
            elif essai == ESSAIS:
                finie = True
                secret.setProperty("combinaison", combinaison)
                secret.setProperty("cachee", False)
                message.setProperty("text", "Perdu. La combinaison était " + combinaison)
            else:
                lignes[essai].setProperty("active", True)
                message.setProperty("text", "Essai " + str(essai + 1) + " sur " + str(ESSAIS))
        ```
        Sans `if finie: return`, le onzième clic viserait `lignes[10]`, qui n'existe pas : le programme s'arrêterait sur une erreur d'indice.

## Étape 6 (`app.py`) - `nouvelle_partie`

!!! question "Tout remettre à zéro"
    Complète `nouvelle_partie`. Attention, remettre à zéro veut dire **tout** : les trois variables d'état, les dix lignes du plateau, la combinaison cachée, la proposition en cours et le message.

    ??? tip "Indice léger"
        Un parcours des dix lignes avec `for ligne in lignes`, puis les quatre `setProperty` qui remettent chaque ligne dans son état de départ. N'oublie pas d'allumer la première.

    ??? warning "Correction"
        ```python
        def nouvelle_partie() -> None:
            """Callback du bouton Nouvelle partie : efface le plateau et tire une combinaison."""
            global combinaison, essai, finie
            combinaison = genere_combinaison(TAILLE, COULEURS)
            essai = 0
            finie = False
            for ligne in lignes:
                ligne.setProperty("proposition", "")
                ligne.setProperty("bienPlaces", 0)
                ligne.setProperty("malPlaces", 0)
                ligne.setProperty("active", False)
            lignes[0].setProperty("active", True)
            secret.setProperty("combinaison", "")
            secret.setProperty("cachee", True)
            fenetre.setProperty("proposition", "")
            message.setProperty("text", "Essai 1 sur " + str(ESSAIS))
        ```
        Le squelette appelle `nouvelle_partie()` juste avant d'ouvrir la fenêtre : c'est elle qui met l'application dans son état de départ, et on n'a donc pas à écrire deux fois le même code.

!!! tip "Tricher pour tester"
    Tant que la combinaison est cachée, tu testes à l'aveugle. Ajoute temporairement, à la fin de `nouvelle_partie`, la ligne `print(combinaison)` : tu verras la solution dans la console et tu pourras viser exactement les cas qui t'intéressent. **Retire cette ligne** avant de rendre ton travail.

## Intégration : la liste de ce qui doit marcher

Les deux `clicked.connect(...)` sont déjà dans le squelette. Reprends maintenant le cahier des charges point par point.

!!! question "Les huit vérifications"
    1. `uv run pytest` est vert. `app.py` ouvre une fenêtre avec le plateau vide, la première ligne entourée, et « Essai 1 sur 10 ».
    2. Clique quatre couleurs, puis **Valider** : la proposition s'écrit sur la première ligne, avec son verdict, et la deuxième ligne s'allume.
    3. **Effacer** retire bien le dernier pion, et **Valider** reste grisé tant qu'il n'y a pas quatre pions.
    4. En trichant avec `print(combinaison)`, propose une combinaison dont tu sais qu'elle a un doublon, et vérifie le verdict à la main.
    5. Propose la bonne combinaison : la combinaison se dévoile et le message annonce le nombre d'essais.
    6. Après la victoire, clique encore sur **Valider** : rien ne doit se passer.
    7. Joue dix propositions fausses : la combinaison se dévoile et le message annonce la défaite.
    8. **Nouvelle partie** après une partie perdue : le plateau est vide, la combinaison est recachée, et elle a changé.

    Un point qui échoue désigne la fonction à relire : les points 1 et 4 renvoient aux fonctions de calcul, les points 2, 5, 6 et 7 à `valider`, le point 8 à `nouvelle_partie`, et le point 3 ne dépend pas de toi.

## Vérification individuelle

**Seul, sans aide**, sur ton cahier :

1. La combinaison est `VVRJ` et la proposition `RVVV`. Donne le nombre de bien placés et de mal placés, et justifie le second en nommant les couleurs comptées.
2. `mal_places` appelle `bien_places`. Explique en une phrase pourquoi la soustraction est nécessaire, et ce qu'on obtiendrait sans elle.
3. `valider` déclare `global essai, finie` mais pas `global combinaison`, alors qu'elle s'en sert. Pourquoi est-ce correct ?
4. Donne un `objectName` du QML que ton Python n'utilise jamais, et dis qui s'en occupe.

??? warning "Correction"
    1. `VVRJ` contre `RVVV` : bien placés, la position 1 (`V`), soit **1**. Les couleurs qui comptent : `V` apparaît 2 fois dans la combinaison et 3 fois dans la proposition, donc 2 comptent. `R` apparaît 1 fois et 1 fois, donc 1 compte. `J` apparaît 1 fois et 0 fois, donc 0. Total des pions qui comptent : 3. Moins le bien placé : **2 mal placés**.
    2. La somme des `min` compte **tous** les pions de la bonne couleur, sans distinguer ceux qui sont à la bonne place. Sans la soustraction, on compterait les bien placés une seconde fois comme mal placés, ce qui est contradictoire.
    3. Parce que `valider` ne fait que **lire** `combinaison`, et lire une variable globale ne demande rien. `global` n'est nécessaire que pour **affecter** une nouvelle valeur, ce que `valider` fait sur `essai` et `finie` et ne fait pas sur `combinaison`.
    4. `btn_effacer`. Le QML le gère seul, dans son propre `onClicked`.

## Ce qu'on retient

- Une interface fournie n'est pas une interface qu'on ignore : on la **lit**, parce qu'elle fixe le contrat (les `objectName`, les noms de propriétés, et ce qu'elle fait déjà toute seule).
- Un réglage se **lit** à un seul endroit. Recopier `4` dans le Python alors que le QML le déclare, c'est préparer deux versions de la même information qui finiront par se contredire.
- Une fonction qui ne touche à aucun composant graphique se teste **seule**, avant même d'ouvrir la fenêtre. C'est pour cela qu'elle vit dans son propre fichier : `mastermind.py` ne sait pas qu'une interface existe, et c'est ce qui permet à `pytest` de l'importer.
- Un comptage où le même élément risque d'être compté deux fois se traite en comptant **tout**, puis en **retirant** ce qui a été compté en trop. C'est plus simple et plus sûr que d'essayer de ne compter que ce qu'il faut du premier coup.
- Les cas qui font tomber un programme de comptage sont les **doublons** et les **bords** (zéro, ou le maximum). Ce sont ceux à écrire en test en premier.

!!! question "Pour aller plus loin"
    1. Affiche à droite du message le nombre de **combinaisons encore possibles** compte tenu des verdicts déjà obtenus. Il y en a 1296 au départ. Pour cela, parcours toutes les combinaisons de 4 lettres parmi 6 et garde celles qui donneraient exactement les mêmes verdicts que ceux affichés.
    2. Inverse les rôles : c'est toi qui choisis la combinaison, et le programme qui cherche. À chaque tour, il propose une combinaison compatible avec tous les verdicts précédents. En combien d'essais trouve-t-il, au pire ?
    3. Interdis les répétitions dans la combinaison tirée. Que devient alors la fonction `mal_places` ? Peut-on la simplifier, et à quelle condition reste-t-elle correcte ?
