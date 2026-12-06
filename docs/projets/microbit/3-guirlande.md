# 3. La guirlande : un tableau que l'on voit

La bande porte **vingt LED** en ligne. Chacune se règle par un triplet `(rouge, vert, bleu)`.

C'est donc un tableau de vingt cases, de taille fixe, dont tous les éléments sont du même type. Et son contenu se **voit** : l'indice d'une case est une **place** sur le fil, sa valeur est une couleur.

!!! warning "Jamais plus de 60 par composante"
    Vingt LED à pleine puissance demandent plus de courant que la carte ne peut en fournir, et elle redémarre toute seule. Un redémarrage ressemble à un bug dans ton programme, alors que ce n'est pas ça.

    Le code fourni ramène de lui-même toute composante au-dessus de 60, mais prends l'habitude de rester en dessous.

## Ce qui est fourni, et que tu ne modifies pas

Récupère le fichier `guirlande.py`. Il commence par ceci :

```python
LONGUEUR = 20
MAXI = 60

try:
    from microbit import pin0
    import neopixel
    BANDE = neopixel.NeoPixel(pin0, LONGUEUR)
except ImportError:
    BANDE = None


def borner(composante: int) -> int:
    """Ramene une composante dans l'intervalle [0 ; MAXI]."""
    if composante < 0:
        return 0
    if composante > MAXI:
        return MAXI
    return composante


def allumer(tableau: list[tuple[int, int, int]]) -> None:
    """Pousse un tableau de LONGUEUR triplets sur la bande."""
    for i in range(0, LONGUEUR):
        rouge, vert, bleu = tableau[i]
        BANDE[i] = (borner(rouge), borner(vert), borner(bleu))
    BANDE.show()
```

!!! info "La règle du jeu"
    **Tes fonctions ne touchent jamais la bande.** Elles **construisent** un tableau de vingt triplets et le **renvoient**. C'est `allumer` qui s'occupe de la bande.

    Deux conséquences immédiates. Tu peux tester tes fonctions **sans carte**, avec le bouton ▶ de VS Code, puisqu'une fonction qui renvoie une valeur se teste par assertion. Et quand un test passe mais que la bande n'affiche pas ce que tu voulais, tu sais que le problème est dans ta tête et pas dans ton code.

## Lire avant d'écrire

Voici une fonction déjà écrite, dont le nom ne dit rien.

```python linenums="1"
def mystere(a: int) -> list[tuple[int, int, int]]:
    tableau = unie(0, 0, 0)
    for i in range(0, LONGUEUR):
        if i % 5 == 0:
            tableau[i] = (a, 0, 0)
    return tableau
```

!!! question "Prédis, puis nomme"
    `unie(0, 0, 0)` renvoie un tableau de vingt cases toutes à `(0, 0, 0)`, c'est-à-dire éteintes. Écris sur ton cahier :

    1. la liste des indices des cases qui ne sont **pas** éteintes après `mystere(60)`
    2. combien il y en a
    3. la valeur de la case d'indice 6
    4. un **nom** pour cette fonction, qui dise ce qu'elle fait.

    **Ne fais rien sur la machine tant que tu n'as pas écrit ta réponse.**

??? warning "Correction de la lecture"
    1. Les indices `0`, `5`, `10` et `15`.
    2. Quatre.
    3. `(0, 0, 0)`, elle est éteinte : 6 n'est pas un multiple de 5.
    4. Quelque chose comme `une_sur_cinq`. `mystere` et `truc` ne disent rien, `boucle_avec_test` dit **comment** elle est écrite et non **ce qu'elle fait**.

## Exercice 1 : le dégradé

*Obligatoire.*

!!! question "Écris `degrade`"
    Complète cette fonction. Le rouge doit croître régulièrement de `0` sur la première LED jusqu'à `maximum` sur la dernière.

    ```python
    def degrade(maximum: int) -> list[tuple[int, int, int]]:
        """Renvoie un tableau dont le rouge croit de 0 a maximum, du debut a la fin."""
        ...
    ```

    Deux contraintes :

    - utilise une **compréhension** de tableau
    - utilise la division **entière** `//`, et non `/`. La carte ne calcule pas les divisions décimales comme ton ordinateur, et une version avec `/` passera les tests sur ton PC puis se tromperait sur la dernière LED.

!!! info "Le test, donné"
    ```python
    def test_degrade() -> None:
        tableau = degrade(60)
        assert len(tableau) == LONGUEUR
        assert tableau[0] == (0, 0, 0)
        assert tableau[19] == (60, 0, 0)
        assert tableau[10][0] > tableau[9][0]
        assert tableau[5][1] == 0 and tableau[5][2] == 0
    ```

??? tip "Indice"
    La dernière case a l'indice `LONGUEUR - 1`, soit 19. C'est elle qui doit valoir `maximum`.

??? question "Avant d'ouvrir la correction"
    En une phrase, sur ton cahier : qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** calcul ?

??? warning "Correction du dégradé"
    ```python
    def degrade(maximum: int) -> list[tuple[int, int, int]]:
        """Renvoie un tableau dont le rouge croit de 0 a maximum, du debut a la fin."""
        return [((i * maximum) // (LONGUEUR - 1), 0, 0) for i in range(0, LONGUEUR)]
    ```

    Le piège est le diviseur. Avec `// LONGUEUR`, la dernière LED vaut 57 et non 60 : le dégradé n'atteint jamais son maximum. Il faut diviser par `LONGUEUR - 1`, parce qu'il y a dix-neuf intervalles entre vingt LED.

    Les vingt valeurs de rouge, pour `maximum = 60` : `0, 3, 6, 9, 12, 15, 18, 22, 25, 28, 31, 34, 37, 41, 44, 47, 50, 53, 56, 60`.

??? info "Pour aller plus loin : pourquoi la division entière"
    Sur la carte, `60 / 19` vaut `3.15789` au lieu de `3.1578947368421053`. Elle garde moins de chiffres que ton ordinateur.

    Le résultat est spectaculaire : la carte **affiche** `60.0` pour `(60 / 19) * 19`, et pourtant `int((60 / 19) * 19)` y vaut **59**. La valeur montrée est juste et le calcul est faux, parce que le nombre réellement stocké est un peu en dessous de 60.

    La division entière, elle, ne perd rien : `(19 * 60) // 19` vaut exactement 60, sur la carte comme sur ton PC.

## Exercice 2 : une LED sur deux

*Obligatoire.*

!!! question "Écris `une_sur_deux`"
    ```python
    def une_sur_deux(couleur_a: tuple[int, int, int],
                     couleur_b: tuple[int, int, int]) -> list[tuple[int, int, int]]:
        """Renvoie un tableau alternant couleur_a aux indices pairs, couleur_b aux impairs."""
        ...
    ```

    Ici une compréhension ne suffit plus : construis d'abord un tableau avec `unie`, puis **modifie ses cases** par leur indice.

!!! info "Le test, donné"
    ```python
    def test_une_sur_deux() -> None:
        tableau = une_sur_deux((60, 0, 0), (0, 0, 60))
        assert len(tableau) == LONGUEUR
        assert tableau[0] == (60, 0, 0)
        assert tableau[1] == (0, 0, 60)
        assert tableau[18] == (60, 0, 0)
        assert tableau[19] == (0, 0, 60)
    ```

??? tip "Indice"
    Un indice est pair quand `i % 2 == 0`.

??? warning "Correction de une sur deux"
    ```python
    def une_sur_deux(couleur_a: tuple[int, int, int],
                     couleur_b: tuple[int, int, int]) -> list[tuple[int, int, int]]:
        """Renvoie un tableau alternant couleur_a aux indices pairs, couleur_b aux impairs."""
        tableau = unie(0, 0, 0)
        for i in range(0, LONGUEUR):
            if i % 2 == 0:
                tableau[i] = couleur_a
            else:
                tableau[i] = couleur_b
        return tableau
    ```

## Exercice 3 : ce que la bande ne peut pas montrer

*Obligatoire.*

La bande sait montrer un tableau. Elle ne sait pas montrer un **nombre**. Cet exercice demande les deux à la fois.

!!! question "Écris `degrade_et_compte`"
    ```python
    def degrade_et_compte(maximum: int) -> tuple[list[tuple[int, int, int]], int]:
        """Renvoie le tableau du degrade et le nombre de LED non eteintes.

        Les deux sont obtenus en un seul parcours.
        """
        ...
    ```

    Trois contraintes :

    - la fonction renvoie un **p-uplet** : le tableau, puis le compte
    - **un seul** parcours, donc une seule boucle
    - une LED est éteinte quand sa composante rouge vaut `0`.

!!! info "Le test, à compléter"
    L'assertion qui porte sur le compte est à écrire par toi.

    ```python
    def test_degrade_et_compte() -> None:
        tableau, allumees = degrade_et_compte(60)
        assert len(tableau) == LONGUEUR
        assert tableau[0] == (0, 0, 0)
        assert tableau[19] == (60, 0, 0)
        assert allumees == ...
        tableau, allumees = degrade_et_compte(0)
        assert allumees == ...
    ```

??? tip "Indice léger"
    Les deux choses se fabriquent dans la même boucle : à chaque tour, tu remplis une case **et** tu décides si tu ajoutes 1 au compte.

??? tip "Indice plus précis"
    Il te faut une variable de compte, posée à `0` **avant** la boucle, augmentée **dans** la boucle, et renvoyée **après**. Si tu la poses dans la boucle, elle repart de zéro à chaque tour.

??? question "Avant d'ouvrir la correction"
    En une phrase, sur ton cahier : qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** code ?

??? warning "Correction du dégradé compté"
    ```python
    def degrade_et_compte(maximum: int) -> tuple[list[tuple[int, int, int]], int]:
        """Renvoie le tableau du degrade et le nombre de LED non eteintes.

        Les deux sont obtenus en un seul parcours.
        """
        tableau = unie(0, 0, 0)
        allumees = 0
        for i in range(0, LONGUEUR):
            rouge = (i * maximum) // (LONGUEUR - 1)
            tableau[i] = (rouge, 0, 0)
            if rouge > 0:
                allumees = allumees + 1
        return (tableau, allumees)
    ```

    Les deux assertions manquantes valent `19` et `0`. Dix-neuf, et non vingt : la première LED du dégradé est éteinte, puisque son rouge vaut `0`.

    Le piège de cet exercice est l'**emplacement** des trois morceaux du compte. L'initialisation va avant la boucle, la mise à jour dedans, et le renvoi après.

## Voir le résultat sur la bande

Jusqu'ici tu as travaillé sans carte. Branche la bande, retrouve la lettre du lecteur, puis installe le programme, une seule fois dans la séance :

```
Get-Volume
uflash guirlande.py D:\
```

Ensuite, à chaque modification, un seul geste suffit :

```
ufs put guirlande.py main.py
```

Appuie sur `RESET` pour relancer. Ce sont les deux dernières lignes du fichier qui choisissent ce qui s'affiche, et elles disent la règle du jeu une dernière fois :

```python
tableau = degrade(MAXI)
allumer(tableau)
```

Remplace la première par l'appel que tu veux voir.

!!! warning "Un message d'erreur qui ne dit pas ce qu'il veut dire"
    Si tu écris une f-string, par exemple `print(f"{n}")`, la carte répond `SyntaxError: cannot mix bytes and nonbytes literals`, ce qui n'a aucun rapport apparent.

    Son interpréteur est ancien et ne connaît pas les f-strings. Écris `print("valeur :", n)`.

## Bonus : ton motif

*Bonus, à ne faire qu'une fois les trois exercices terminés.*

!!! question "Invente un motif, et nomme-le"
    Écris une fonction qui construit le motif de ton choix, avec sa signature typée, sa docstring et sa fonction de test.

    Deux exigences sur le nom : il doit dire **ce que** la fonction produit, pas comment elle est écrite. Et il doit suffire à un camarade pour prédire ce que la bande affichera, sans lire le corps.

## Ce que tu dois savoir refaire

- Construire un tableau par compréhension, et modifier une case par son indice.
- Dire ce que vaut la case d'indice `i` sans exécuter le programme.
- Écrire une fonction qui renvoie un p-uplet.
- Compter et construire dans le même parcours, en plaçant correctement l'initialisation, la mise à jour et le renvoi.
