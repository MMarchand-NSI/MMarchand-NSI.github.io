# Spécification et tests

!!! note "Rappel d'ouverture (5 minutes, cours fermé)"
    Réponds **sans rouvrir** les pages précédentes, en écrivant tes réponses.

    1. Avec `mot = "bonjour"` : que valent `len(mot)` et `mot[3]` ?
    2. Que vaut `"ha" * 3 + "!"` ?
    3. Que vaut `(17 // 5) * 5 + 17 % 5` ? Pourquoi ce résultat ne dépend-il pas des deux nombres choisis ?

    ??? success "Correction"
        1. `7` et `"j"`. Le premier caractère a l'indice `0`.
        2. `"hahaha!"` : la répétition est calculée d'abord, puis la concaténation.
        3. `17`. Quotient fois diviseur plus reste redonne toujours le nombre de départ : c'est la définition même de la division euclidienne.

Écrire une fonction, c'est une chose. S'assurer qu'elle fait **vraiment** ce qu'on attend en est une autre. C'est le sujet de cette page, et c'est sans doute la partie la plus importante du travail d'un programmeur.

## 1. Spécifier : dire *ce que* fait la fonction

**Spécifier** une fonction, c'est décrire ce qu'elle prend en entrée et ce qu'elle rend en sortie, **sans dire comment**. C'est le rôle de la **signature** et de la **docstring**, vues dans [Les fonctions](fonctions.md).

```python
def carre(x: float) -> float:
    """Renvoie le carré du flottant x."""
    ...
```

La signature dit : « je prends un flottant, je renvoie un flottant ». La docstring dit : « ce flottant, c'est le carré de l'entrée ». On sait exactement ce que la fonction **doit** faire, avant même de l'écrire.

!!! success "Toujours dans cet ordre"
    1. La **signature**, qui est le contrat.
    2. La **docstring**, qui dit en français ce que fait la fonction.
    3. Le **code**.
    4. Les **tests**, qui vérifient que le code respecte le contrat.

## 2. L'instruction `assert`

Python offre un moyen simple de vérifier qu'une fonction renvoie la bonne valeur, l'instruction **`assert`**. On lui donne une condition.

```python
assert carre(3) == 9
```

- Si la condition est **vraie**, il ne se passe rien : le test passe.
- Si elle est **fausse**, Python **lève une erreur** (`AssertionError`) et arrête le programme.

Un `assert` ne vaut que par la valeur attendue qu'il écrit. Ici c'est `9`, et ce `9` vient de ta tête ou de ton cahier, **jamais** de ce que le programme a affiché : un test recopié sur la sortie du programme confirme toujours le programme, même faux.

## 3. Les tests vivent dans un fichier à part

Tes tests ne s'écrivent **ni** dans la fonction, **ni** dans sa docstring, **ni** à la suite du code. Ils vont dans un **second fichier**, posé à côté du premier, et chaque test y est une **fonction** dont le nom commence par `test_`.

Deux fichiers, donc, tous les deux dans le répertoire `python/` de ton dépôt.

**Les fonctions, dans `fonctions.py` :**

```python
"""Mes fonctions."""


def carre(x: float) -> float:
    """Renvoie le carré du flottant x."""
    return x * x
```

**Leurs tests, dans `fonctions_test.py` :**

```python
"""Tests de fonctions.py."""

from fonctions import carre


def test_carre() -> None:
    assert carre(3) == 9
    assert carre(0) == 0
    assert carre(-4) == 16
```

La première ligne du fichier de test va **chercher** la fonction dans l'autre fichier. C'est le partage que tu connais déjà, les fonctions d'un côté et le fichier qui les utilise de l'autre : un fichier de test n'est rien de plus qu'un fichier qui utilise tes fonctions, pour les vérifier au lieu de s'en servir. La forme est toujours la même, `from <nom du fichier sans le .py> import <nom de la fonction>`, et le mécanisme est détaillé dans [Modules Python](../prog/modules.md).

!!! note "Lancer les tests"
    Depuis la racine de ton dépôt :

    ```bash
    uv run pytest
    ```

    ou le panneau **Tests** de VSCode, l'icône en forme de fiole, qui les trouve tout seul.

    Quand tout passe, tu obtiens une ligne de points et un décompte en vert :

    ```
    python/fonctions_test.py .                                               [100%]

    ============================== 1 passed in 0.01s ===============================
    ```

!!! abstract "La convention, et elle vaut toute l'année"
    - La **docstring** dit le **contrat** en français : ce que la fonction prend, ce qu'elle rend, ce qu'elle exige.
    - Une **fonction séparée**, nommée `test_` suivi du nom de la fonction testée, porte les `assert`.
    - Elle vit dans un fichier **`<module>_test.py`**, à côté du fichier qu'elle vérifie.

    Deux raisons, et la première est celle qui compte : **c'est la forme qu'on te demandera à l'épreuve pratique**. Autant s'entraîner dans la forme où l'on sera évalué. La seconde est que `pytest` sait trouver ces tests seul, sans que tu aies rien à lui dire.

!!! warning "Deux pièges du fichier de test"
    `pytest` joue les fonctions dont le nom commence par `test_`, dans les fichiers dont le nom finit par `_test.py`. **Rien d'autre.** Une fonction `test_carre` posée dans `fonctions.py` ne serait **jamais jouée**, et rien ne te le signalerait.

    Et la ligne d'import ne doit nommer **que des fonctions déjà écrites**. Si tu y mets un nom qui n'existe pas encore, `pytest` s'arrête sur une `ImportError` **sans jouer aucun test**, même ceux qui marchaient :

    ```
    E   ImportError: cannot import name 'cube' from 'fonctions'
    ```

!!! question "Faire échouer le test, et lire ce qu'il dit"
    Un test qu'on n'a jamais vu échouer ne prouve rien : il peut être faux lui aussi. Casse donc `carre` exprès.

    Dans `fonctions.py`, remplace `return x * x` par `return x * (x + 1)`, puis lance `uv run pytest`. **Lis ce qu'il affiche** et écris sur ton cahier ce que la fonction calcule à la place du carré. Remets ensuite le code juste et relance : plus aucune erreur ne doit apparaître.

    ??? question "Avant d'ouvrir la correction"
        En une phrase, sur ton cahier : qu'est-ce que la sortie de `pytest` t'a appris, que le seul mot `AssertionError` ne t'aurait pas dit ?

    ??? warning "Correction"
        `pytest` affiche la ligne qui a cassé, puis les deux valeurs comparées :

        ```
        >       assert carre(3) == 9
        E       assert 12 == 9
        E        +  where 12 = carre(3)

        python/fonctions_test.py:7: AssertionError
        ```

        Il ne dit pas seulement « c'est faux », il dit **ce qui a été obtenu**, `12`, et **d'où ça vient**, `carre(3)`. La fonction calcule `x * (x + 1)`, soit `3 * 4`, c'est-à-dire le produit de deux entiers consécutifs et non le carré.

        Remarque aussi qu'il s'arrête au **premier** `assert` faux : les deux suivants n'ont pas été joués. Un test répare un bug à la fois.

## 4. Bien tester

!!! tip "Un bon test couvre plusieurs cas"
    Un seul `assert` ne suffit pas. Pense aux cas particuliers : `0`, un nombre négatif, une chaîne vide, le plus petit ou le plus grand cas possible. Un bug se cache souvent dans un cas qu'on n'a pas testé.

!!! abstract "Ce qu'un test change dans la façon de chercher un bug"
    Sans test, une erreur **logique** ne se signale pas : le programme tourne et donne un résultat faux. Un `assert` transforme cette erreur silencieuse en erreur **bruyante**, qui s'arrête et nomme la ligne. Autrement dit, il fait passer le bug le plus coûteux dans la catégorie la moins coûteuse.

    D'où la discipline, la même que sur la boucle infinie : **une hypothèse précise avant chaque modification**. Devant un test qui casse, on n'édite pas le code au hasard. On dit d'abord « je pense que le résultat est trop grand de 1 parce que la boucle va jusqu'à `n` inclus », puis on vérifie cette phrase-là. Si elle est fausse, on en formule une autre.

## 5. Préconditions et postconditions

Le **contrat** d'une fonction a deux faces :

- une **précondition**, ce qui doit être vrai **avant** l'appel, sur les arguments
- une **postcondition**, ce que la fonction **garantit** sur son résultat si la précondition est respectée

La docstring énonce les deux. Et une précondition se vérifie souvent par un `assert` placé au début de la fonction, **avec un message** qui dit ce qui est exigé :

```python
def minimum(lst: list[int]) -> int:
    """Renvoie le plus petit élément de lst.

    Précondition : lst n'est pas vide.
    """
    assert len(lst) > 0, "la liste ne doit pas être vide"
    ...
```

Ici, la précondition « la liste n'est pas vide » est nécessaire : le minimum d'une liste vide n'a pas de sens. L'`assert` protège la fonction contre un usage incorrect.

!!! info "Deux `assert`, deux rôles"
    Le même mot sert à deux choses, et il faut les distinguer.

    | Où | Ce qu'il dit | Message |
    |---|---|---|
    | dans la fonction | « on ne m'appelle pas comme ça » | oui, il s'adresse à celui qui appelle |
    | dans `test_...` | « le résultat n'est pas celui du contrat » | non, `pytest` affiche déjà les valeurs |

!!! note "Une liste, déjà ?"
    Les listes ne sont étudiées que plus loin, dans [Les listes](../prog/listes.md). Elles servent ici uniquement d'exemple de donnée sur laquelle une **précondition** a un sens évident. Retiens le contrat, pas la manipulation : `len(lst) > 0` se lit « la liste contient au moins un élément ».

## 6. Deviner le contrat en lisant les tests

Un fichier de test dit tout de la fonction qu'il vérifie : ce qu'elle prend, ce qu'elle rend, et sur quelles valeurs. Avant d'écrire tes propres tests, entraîne-toi à les **lire**.

!!! question "Exercice papier : trois tests, trois contrats (obligatoire)"
    Les trois fonctions testées ci-dessous portent des noms qui ne disent rien. **Sur ton cahier**, écris pour chacune les quatre choses suivantes, dans cet ordre :

    1. ce qu'elle fait, en **une phrase**.
    2. sa **signature** typée.
    3. un **nom correct**, qui dise ce qu'elle fait.
    4. une valeur d'entrée que le test **ne vérifie pas**.

    Tu n'as aucun code à écrire.

    ```python
    def test_f1() -> None:
        assert f1(10, 4) == 7.0
        assert f1(3, 3) == 3.0
        assert f1(0, 5) == 2.5


    def test_f2() -> None:
        assert f2("python") == "p"
        assert f2("nsi") == "n"
        assert f2("a") == "a"


    def test_f3() -> None:
        assert f3(7, 2) == 3
        assert f3(2, 7) == 0
        assert f3(9, 3) == 3
        assert f3(10, 4) == 2
    ```

    ??? note "Avant d'ouvrir la correction"
        Pour `f3` : quels `assert` t'interdisent de croire que la fonction calcule `a / b` puis arrondit au plus proche ?

    ??? success "Correction"
        Pour `f3`, **deux** `assert` l'interdisent, et un seul suffirait. Le premier : `7 / 2` vaut `3,5`, dont l'arrondi au plus proche est `4`, et non `3`. Le quatrième : `10 / 4` vaut `2,5`, dont l'arrondi est `3`, et non `2`. La fonction ne divise donc pas puis arrondit, elle fait une **division entière**.

        | | `f1` | `f2` | `f3` |
        |---|---|---|---|
        | ce qu'elle fait | la moyenne de deux nombres | la première lettre d'un mot | le quotient de la division entière du premier par le second |
        | signature | `def moyenne(a: float, b: float) -> float:` | `def premiere_lettre(mot: str) -> str:` | `def quotient(a: int, b: int) -> int:` |
        | non vérifié | des nombres négatifs | la chaîne vide `""` | un diviseur nul |

        Les deux dernières colonnes de la dernière ligne ne sont pas des oublis de test, ce sont des **préconditions** : un mot vide n'a pas de première lettre, et une division par zéro n'a pas de résultat. Ces deux fonctions commencent donc par un `assert` de précondition, comme `minimum` en partie 5.

        Pour `f1`, en revanche, les nombres négatifs sont parfaitement légitimes : il manque bien un `assert`, par exemple `assert moyenne(-4, 4) == 0`.

## 7. Écrire les tests, puis la fonction

Toutes les fonctions ci-dessous s'ajoutent à `fonctions.py`, à la suite de `carre`, et leurs tests à `fonctions_test.py`.

!!! success "La marche à suivre, pour chacune"
    1. la **signature** typée et la **docstring**, préconditions comprises.
    2. la fonction `test_`, avec au moins **trois** `assert`.
    3. le **code** de la fonction.
    4. `uv run pytest`.

    N'ajoute un nom dans la ligne d'import qu'une fois la fonction écrite. Quand cette ligne devient trop longue, écris-en une seconde en dessous : rien ne t'oblige à tout mettre sur la même.

### Série A : des nombres

!!! question "Sept fonctions de calcul (obligatoire)"
    1. `aire_rectangle` : l'aire d'un rectangle, à partir de sa largeur et de sa hauteur.
    2. `perimetre_rectangle` : le périmètre du même rectangle.
    3. `cube` : le cube d'un entier.
    4. `celsius_vers_fahrenheit` : une température convertie en degrés Fahrenheit ($°F = °C \times 1{,}8 + 32$).
    5. `prix_ttc` : le prix TTC, à partir d'un prix hors taxes et d'un taux de TVA **en pourcentage** (`100` et `20` donnent `120`).
    6. `chiffre_des_unites` : le chiffre des unités d'un entier. Précondition : l'entier est positif ou nul.
    7. `nb_heures` : le nombre d'heures **entières** contenues dans une durée en secondes. Précondition : la durée est positive ou nulle.

    ??? warning "Correction : série A"
        Dans `fonctions.py` :

        ```python
        def aire_rectangle(largeur: float, hauteur: float) -> float:
            """Renvoie l'aire d'un rectangle de dimensions largeur sur hauteur."""
            return largeur * hauteur


        def perimetre_rectangle(largeur: float, hauteur: float) -> float:
            """Renvoie le périmètre d'un rectangle de dimensions largeur sur hauteur."""
            return 2 * (largeur + hauteur)


        def cube(n: int) -> int:
            """Renvoie le cube de l'entier n."""
            return n ** 3


        def celsius_vers_fahrenheit(celsius: float) -> float:
            """Renvoie la température celsius convertie en degrés Fahrenheit."""
            return celsius * 1.8 + 32


        def prix_ttc(prix_ht: float, taux: float) -> float:
            """Renvoie le prix TTC obtenu en appliquant à prix_ht le taux de TVA, donné en pourcentage."""
            return prix_ht + prix_ht * taux / 100


        def chiffre_des_unites(n: int) -> int:
            """Renvoie le chiffre des unités de l'entier n.

            Précondition : n est positif ou nul.
            """
            assert n >= 0, "n doit être positif ou nul"
            return n % 10


        def nb_heures(secondes: int) -> int:
            """Renvoie le nombre d'heures entières contenues dans une durée en secondes.

            Précondition : secondes est positif ou nul.
            """
            assert secondes >= 0, "la durée doit être positive ou nulle"
            return secondes // 3600
        ```

        Et dans `fonctions_test.py` :

        ```python
        from fonctions import aire_rectangle, perimetre_rectangle, cube
        from fonctions import celsius_vers_fahrenheit, prix_ttc
        from fonctions import chiffre_des_unites, nb_heures


        def test_aire_rectangle() -> None:
            assert aire_rectangle(14, 50) == 700
            assert aire_rectangle(0, 5) == 0
            assert aire_rectangle(2.5, 4) == 10


        def test_perimetre_rectangle() -> None:
            assert perimetre_rectangle(14, 50) == 128
            assert perimetre_rectangle(3, 3) == 12
            assert perimetre_rectangle(0, 5) == 10


        def test_cube() -> None:
            assert cube(2) == 8
            assert cube(0) == 0
            assert cube(-3) == -27


        def test_celsius_vers_fahrenheit() -> None:
            assert celsius_vers_fahrenheit(0) == 32
            assert celsius_vers_fahrenheit(100) == 212
            assert celsius_vers_fahrenheit(-40) == -40


        def test_prix_ttc() -> None:
            assert prix_ttc(100, 20) == 120
            assert prix_ttc(50, 10) == 55
            assert prix_ttc(80, 0) == 80


        def test_chiffre_des_unites() -> None:
            assert chiffre_des_unites(1789) == 9
            assert chiffre_des_unites(40) == 0
            assert chiffre_des_unites(7) == 7


        def test_nb_heures() -> None:
            assert nb_heures(3600) == 1
            assert nb_heures(7199) == 1
            assert nb_heures(0) == 0
            assert nb_heures(86400) == 24
        ```

        Les valeurs ne sont pas prises au hasard : `0` partout où il a un sens, un négatif pour `cube`, `-40` pour la température, qui est la seule valeur où les deux échelles coïncident, et `7199` pour `nb_heures`, une seconde avant la deuxième heure.

### Série B : des réponses par oui ou par non

Ces fonctions renvoient un booléen, et **aucune n'a besoin de plus qu'une comparaison** : `n % 2 == 0` vaut déjà `True` ou `False`.

!!! question "Cinq fonctions qui répondent par un booléen (obligatoire)"
    1. `est_pair` : l'entier donné est-il pair ?
    2. `est_multiple` : le premier entier est-il un multiple du second ? Précondition : le second n'est pas nul.
    3. `est_majeur` : cet âge vaut-il au moins 18 ?
    4. `meme_longueur` : ces deux mots ont-ils le même nombre de caractères ?
    5. `est_vide` : ce texte ne contient-il aucun caractère ?

    ??? warning "Correction : série B"
        Dans `fonctions.py` :

        ```python
        def est_pair(n: int) -> bool:
            """Renvoie True si l'entier n est pair, False sinon."""
            return n % 2 == 0


        def est_multiple(n: int, k: int) -> bool:
            """Renvoie True si l'entier n est un multiple de k, False sinon.

            Précondition : k n'est pas nul.
            """
            assert k != 0, "k ne doit pas être nul"
            return n % k == 0


        def est_majeur(age: int) -> bool:
            """Renvoie True si age vaut au moins 18, False sinon."""
            return age >= 18


        def meme_longueur(mot1: str, mot2: str) -> bool:
            """Renvoie True si mot1 et mot2 ont le même nombre de caractères."""
            return len(mot1) == len(mot2)


        def est_vide(texte: str) -> bool:
            """Renvoie True si texte ne contient aucun caractère, False sinon."""
            return len(texte) == 0
        ```

        Et dans `fonctions_test.py` :

        ```python
        from fonctions import est_pair, est_multiple, est_majeur
        from fonctions import meme_longueur, est_vide


        def test_est_pair() -> None:
            assert est_pair(14) == True
            assert est_pair(7) == False
            assert est_pair(0) == True
            assert est_pair(-4) == True


        def test_est_multiple() -> None:
            assert est_multiple(12, 3) == True
            assert est_multiple(13, 3) == False
            assert est_multiple(0, 5) == True
            assert est_multiple(7, 1) == True


        def test_est_majeur() -> None:
            assert est_majeur(18) == True
            assert est_majeur(17) == False
            assert est_majeur(42) == True


        def test_meme_longueur() -> None:
            assert meme_longueur("chat", "jour") == True
            assert meme_longueur("nsi", "python") == False
            assert meme_longueur("", "") == True


        def test_est_vide() -> None:
            assert est_vide("") == True
            assert est_vide("a") == False
            assert est_vide(" ") == False
        ```

        Deux valeurs méritent un mot. `est_majeur(18)` teste la **frontière**, c'est-à-dire exactement l'endroit où l'on se trompe d'une unité. Et `est_vide(" ")` doit renvoyer `False` : une espace est un caractère, donc le texte n'est pas vide.

### Série C : des chaînes

!!! question "Cinq fonctions sur des mots (obligatoire)"
    1. `initiale` : la première lettre d'un mot, **en majuscule**. Précondition : le mot n'est pas vide.
    2. `derniere_lettre` : la dernière lettre d'un mot. Précondition : le mot n'est pas vide.
    3. `sans_le_premier` : le mot privé de sa première lettre (`"chat"` donne `"hat"`). Précondition : le mot n'est pas vide.
    4. `encadrer` : le mot entouré de crochets (`"nsi"` donne `"[nsi]"`).
    5. `repeter` : un motif répété un certain nombre de fois (`"ab"` et `3` donnent `"ababab"`). Précondition : le nombre de répétitions est positif ou nul.

    ??? warning "Correction : série C"
        Dans `fonctions.py` :

        ```python
        def initiale(mot: str) -> str:
            """Renvoie la première lettre de mot, en majuscule.

            Précondition : mot n'est pas vide.
            """
            assert len(mot) > 0, "le mot ne doit pas être vide"
            premiere = mot[0]
            return premiere.upper()


        def derniere_lettre(mot: str) -> str:
            """Renvoie la dernière lettre de mot.

            Précondition : mot n'est pas vide.
            """
            assert len(mot) > 0, "le mot ne doit pas être vide"
            return mot[len(mot) - 1]


        def sans_le_premier(mot: str) -> str:
            """Renvoie mot privé de sa première lettre.

            Précondition : mot n'est pas vide.
            """
            assert len(mot) > 0, "le mot ne doit pas être vide"
            return mot[1:len(mot)]


        def encadrer(mot: str) -> str:
            """Renvoie mot entouré de crochets."""
            return "[" + mot + "]"


        def repeter(motif: str, n: int) -> str:
            """Renvoie la chaîne obtenue en répétant motif n fois.

            Précondition : n est positif ou nul.
            """
            assert n >= 0, "n doit être positif ou nul"
            return motif * n
        ```

        Et dans `fonctions_test.py` :

        ```python
        from fonctions import initiale, derniere_lettre, sans_le_premier
        from fonctions import encadrer, repeter


        def test_initiale() -> None:
            assert initiale("python") == "P"
            assert initiale("Nsi") == "N"
            assert initiale("a") == "A"


        def test_derniere_lettre() -> None:
            assert derniere_lettre("python") == "n"
            assert derniere_lettre("a") == "a"
            assert derniere_lettre("nsi") == "i"


        def test_sans_le_premier() -> None:
            assert sans_le_premier("chat") == "hat"
            assert sans_le_premier("a") == ""
            assert sans_le_premier("nsi") == "si"


        def test_encadrer() -> None:
            assert encadrer("nsi") == "[nsi]"
            assert encadrer("") == "[]"
            assert encadrer("a") == "[a]"


        def test_repeter() -> None:
            assert repeter("ab", 3) == "ababab"
            assert repeter("x", 1) == "x"
            assert repeter("ab", 0) == ""
        ```

        Le mot d'**une seule lettre** est le cas qui fait tomber les trois premières : `initiale("a")`, `derniere_lettre("a")` et surtout `sans_le_premier("a")`, qui doit renvoyer la chaîne vide. Et `repeter(motif, 0)` renvoie `""`, ce qui est cohérent avec `encadrer("")`, où un argument vide reste une entrée valable.

### Série D : avec une répétition

Ces quatre fonctions **répètent** une opération. La forme dont tu as besoin, tu la connais déjà : `for _ in range(0, n):` répète `n` fois ce qui est indenté en dessous. Les boucles sont étudiées pour elles-mêmes plus loin, dans [La boucle `for`](../prog/boucle-for.md). Ici, elles ne sont qu'un outil.

La première est écrite ci-dessous. Elle multiplie deux entiers **sans utiliser** `*`, par additions répétées.

```python linenums="1"
def multiplier(a: int, b: int) -> int:
    """Renvoie le produit de a par b, calculé par additions répétées.

    Précondition : b est positif ou nul.
    """
    assert b >= 0, "b doit être positif ou nul"
    total = 0
    for _ in range(0, b):
        total = total + a
    return total
```

!!! question "Tracer avant d'écrire (obligatoire)"
    **Sur ton cahier**, remplis le tableau de `multiplier(6, 4)` : une ligne par tour, la valeur de `total` **après exécution de la ligne 9**.

    | tour | `total` après la ligne 9 |
    |---|---|
    | 1 | |
    | 2 | |
    | 3 | |
    | 4 | |

    Puis réponds à deux questions. Que rendrait `multiplier(6, 4)` si la ligne 7 était `total = 1` ? Et combien de tours fait `multiplier(6, 0)` ?

    **Ne lance pas ce code tant que tu n'as pas écrit ta réponse.**

    ??? success "Correction"
        `6`, `12`, `18`, `24`. Avec `total = 1` à la ligne 7, chaque tour ajoute la même chose mais le départ est décalé, et la fonction rend `25`. Et `multiplier(6, 0)` ne fait **aucun** tour, la boucle ne tournant pas : la fonction rend sa valeur de départ, `0`. C'est pour cela que cette valeur de départ n'est pas un détail.

!!! question "Quatre fonctions qui répètent (entraînement)"
    1. `multiplier` : elle est écrite ci-dessus. Recopie-la dans `fonctions.py` et écris son `test_multiplier`, avec au moins trois `assert` dont celui du cas où la boucle ne tourne pas.
    2. `puissance` : une base élevée à un exposant, **sans utiliser l'opérateur** `**`, par multiplications répétées. Précondition : l'exposant est positif ou nul.
    3. `somme_jusqua` : la somme des entiers de 1 à `n`. Précondition : `n` est positif ou nul.
    4. `factorielle` : le produit des entiers de 1 à `n`. Précondition : `n` est positif ou nul.

    ??? tip "Indice léger"
        Chacune accumule son résultat dans une variable **créée avant la boucle** et modifiée à chaque tour, comme `total` dans `multiplier`.

    ??? tip "Indice plus précis"
        Deux questions décident de tout. Quelle valeur cette variable doit-elle avoir **avant le premier tour**, pour que `puissance(7, 0)` et `factorielle(0)` soient justes ? Et comme `_` ne donne pas le numéro du tour, de quoi faut-il se munir pour l'avoir ?

    ??? question "Avant d'ouvrir la correction"
        En une phrase, sur ton cahier : qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** code ?

    ??? warning "Correction : série D"
        Dans `fonctions.py`, à la suite de `multiplier` :

        ```python
        def puissance(base: int, exposant: int) -> int:
            """Renvoie base élevée à la puissance exposant, par multiplications répétées.

            Précondition : exposant est positif ou nul.
            """
            assert exposant >= 0, "l'exposant doit être positif ou nul"
            resultat = 1
            for _ in range(0, exposant):
                resultat = resultat * base
            return resultat


        def somme_jusqua(n: int) -> int:
            """Renvoie la somme des entiers de 1 à n, et 0 si n vaut 0.

            Précondition : n est positif ou nul.
            """
            assert n >= 0, "n doit être positif ou nul"
            total = 0
            compteur = 0
            for _ in range(0, n):
                compteur = compteur + 1
                total = total + compteur
            return total


        def factorielle(n: int) -> int:
            """Renvoie le produit des entiers de 1 à n, et 1 si n vaut 0.

            Précondition : n est positif ou nul.
            """
            assert n >= 0, "n doit être positif ou nul"
            produit = 1
            compteur = 0
            for _ in range(0, n):
                compteur = compteur + 1
                produit = produit * compteur
            return produit
        ```

        Et dans `fonctions_test.py` :

        ```python
        from fonctions import multiplier, puissance, somme_jusqua, factorielle


        def test_multiplier() -> None:
            assert multiplier(6, 7) == 42
            assert multiplier(5, 0) == 0
            assert multiplier(0, 4) == 0
            assert multiplier(-3, 5) == -15


        def test_puissance() -> None:
            assert puissance(2, 10) == 1024
            assert puissance(5, 1) == 5
            assert puissance(7, 0) == 1
            assert puissance(-2, 3) == -8


        def test_somme_jusqua() -> None:
            assert somme_jusqua(4) == 10
            assert somme_jusqua(1) == 1
            assert somme_jusqua(0) == 0
            assert somme_jusqua(100) == 5050


        def test_factorielle() -> None:
            assert factorielle(5) == 120
            assert factorielle(1) == 1
            assert factorielle(0) == 1
            assert factorielle(3) == 6
        ```

        Les deux valeurs de départ ne sont pas interchangeables, et c'est tout l'exercice : `0` pour une somme, `1` pour un produit. Les deux se lisent sur le cas du zéro tour, `multiplier(5, 0)` qui vaut `0` et `puissance(7, 0)` qui vaut `1` : la valeur initiale est celle que la fonction renvoie quand la boucle ne tourne pas.

### Pour aller plus loin

!!! question "Un dessin, renvoyé et non affiché (bonus)"
    `triangle` renvoie un triangle d'étoiles de `n` lignes, chaque ligne étant suivie d'un retour à la ligne : `triangle(3)` renvoie la chaîne `"*\n**\n***\n"`. Précondition : `n` est positif ou nul.

    La fonction **ne fait aucun affichage** : elle renvoie une chaîne, et c'est celui qui l'appelle qui écrit `print(triangle(3))`. C'est ce qui la rend testable.

    ??? warning "Correction : triangle"
        ```python
        def triangle(n: int) -> str:
            """Renvoie un triangle de n lignes d'étoiles, chaque ligne suivie d'un retour à la ligne.

            Précondition : n est positif ou nul.
            """
            assert n >= 0, "n doit être positif ou nul"
            dessin = ""
            etoiles = ""
            for _ in range(0, n):
                etoiles = etoiles + "*"
                dessin = dessin + etoiles + "\n"
            return dessin
        ```

        ```python
        from fonctions import triangle


        def test_triangle() -> None:
            assert triangle(3) == "*\n**\n***\n"
            assert triangle(1) == "*\n"
            assert triangle(0) == ""
        ```

        Deux accumulations dans la même boucle, et elles ne jouent pas le même rôle : `etoiles` fabrique la ligne courante, `dessin` empile les lignes déjà faites. Si une fonction qui affichait directement avait été écrite à la place, aucun `assert` n'aurait pu la vérifier : `print` ne renvoie rien.
