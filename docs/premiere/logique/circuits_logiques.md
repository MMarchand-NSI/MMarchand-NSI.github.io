# Circuits logiques

!!! question "Rappel d'ouverture (5 minutes, cours fermé)"
    1. Quelle instruction du LMC effectue une addition, et quel composant de la machine l'exécute ?
    2. Écris la signature typée d'une fonction `somme` qui prend deux entiers et renvoie un entier.
    3. Quelle est la seule ligne où le OU et le OU EXCLUSIF donnent des résultats différents ?

    ??? success "Correction"
        1. L'instruction `ADD`, qui ajoute à l'accumulateur le contenu d'une case. C'est l'**unité arithmétique et logique** (UAL) qui fait le calcul. Cette page construit ce qu'il y a dedans.
        2. `def somme(a: int, b: int) -> int:`. Tu en écriras une, plus bas, qui additionne deux bits.
        3. Celle où **les deux entrées valent 1** : le OU vaut 1, le OU EXCLUSIF vaut 0. Retiens cette ligne, c'est elle qui fera toute la différence dans le circuit que tu vas construire.

## Un peu d'électronique

### Le transistor

Le fonctionnement d'un ordinateur repose presque entièrement sur un composant inventé en 1947 et qui ne cesse de se perfectionner et de se miniaturiser encore aujourd'hui : le transistor.

Il existe des transistors de diverses technologies. Ici, je te présente le NPN, celui des schémas qui suivent.

C'est un composant électronique doté de 3 pattes :

- (C) Le collecteur
- (B) La base
- (E) L'émetteur

Voici son symbole électrique et ce à quoi ça ressemble :
![alt text](image.png)

L'objet n'est pas ici d'être expert en transistors mais de saisir un de ses usages fondamentaux : **l'interrupteur commandé**.

Si la tension à la base n'est pas suffisamment forte, le courant entre le collecteur et l'émetteur est coupé.

### Une opération logique avec des transistors : ET

![alt text](image-1.png)

La LED ne s'allumera que si la tension est suffisante à la base de Q1 et de Q2. Si l'une ou l'autre des bases n'est pas alimentée, le courant est coupé et la LED s'éteint.


## Portes et Circuits logiques

On peut résumer ces circuits électroniques dans des composants qu'on appelle des **portes logiques**. Chaque porte logique réalise une opération booléenne élémentaire.

Le circuit électronique précédent se résume entièrement à la porte logique ET. Voici les représentations des différentes portes logiques :

![alt text](image-4.png)

### Exemple de circuit logique

Un **circuit logique** est un assemblage de portes logiques connectées entre elles. Les entrées du circuit sont les variables booléennes, et la sortie est le résultat de l'expression booléenne correspondante.

Par exemple, le circuit suivant réalise l'expression $\overline{a.b}$ (c'est une porte NAND) :

- On connecte $a$ et $b$ à une porte ET.
- On connecte la sortie de la porte ET à une porte NON.
- La sortie finale est $\overline{a.b}$.

### Exercices

!!! warning "Prédire avant de brancher"
    Ces exercices se font dans un éditeur de circuits, et l'éditeur répond instantanément. C'est un piège : on peut brancher au hasard jusqu'à ce que la lampe s'allume, et repartir sans avoir rien compris.

    La règle est donc la même que pour le [compteur à roues](../Numération/1-entiers.md) du chapitre sur la numération : **avant de relier quoi que ce soit, écris la table de vérité que tu veux obtenir**, puis construis le circuit, puis vérifie qu'il produit bien cette table, ligne par ligne. Si le circuit fonctionne mais que tu ne sais pas dire *pourquoi*, l'exercice n'est pas fait.


!!! question "Interrupteurs et lampe"
    On donne le circuit logique suivant avec les interrupteurs a (en haut) et b (en bas). L'interrupteur est à 1 s'il est fermé.

    ![alt text](image-6.png)

    On note la lampe S. La lampe est à 1 si elle est allumée.

    - Exprime S en fonction de a et de b.
    - Étudie la table de vérité de S.
    - Propose une simplification drastique de ce circuit.

    ??? success "Correction : Interrupteurs et lampe"

        L'expression booléenne du circuit est :

        $$S = \bar{a}.b + a.\bar{b}$$

        **Table de vérité :**

        | $a$ | $b$ | $\bar{a}$ | $\bar{b}$ | $\bar{a}.b$ | $a.\bar{b}$ | $S$ |
        | --- | --- | --------- | --------- | ----------- | ----------- | --- |
        | 0   | 0   | 1         | 1         | 0           | 0           | 0   |
        | 0   | 1   | 1         | 0         | 1           | 0           | 1   |
        | 1   | 0   | 0         | 1         | 0           | 1           | 1   |
        | 1   | 1   | 0         | 0         | 0           | 0           | 0   |

        **Simplification :** On reconnaît exactement la table de vérité du OU EXCLUSIF. Le circuit entier se simplifie en une seule porte :

        $$S = a \oplus b$$

!!! question "Porte NAND"
    La porte NAND réalise l'opération NON(A ET B), i.e. $\overline{a.b}$

    - Dresse la table de vérité de la porte NAND.

    Voici comment elle est représentée sur un circuit :

    ![alt text](image-5.png)

    Sachant que $\bar{\bar{x}} = x $, à l'aide d'une loi de De Morgan, exprime $a+b$ uniquement grâce aux opérations ET et NON.

    ??? success "Correction : Porte NAND"

        **Table de vérité :**

        | $a$ | $b$ | $a.b$ | $\overline{a.b}$ |
        | --- | --- | ----- | ---------------- |
        | 0   | 0   | 0     | 1                |
        | 0   | 1   | 0     | 1                |
        | 1   | 0   | 0     | 1                |
        | 1   | 1   | 1     | 0                |

        **Expression de $a+b$ avec ET et NON uniquement :**

        On applique la double négation puis la loi de De Morgan :

        $$a + b = \overline{\overline{a + b}} = \overline{\bar{a}.\bar{b}}$$

        Soit : $a + b = \text{NON}\bigl(\text{NON}(a)\ \text{ET}\ \text{NON}(b)\bigr)$

!!! question "Turing Complete"
    Ces exercices sont les premiers niveaux d'un jeu nommé "[turing complete](https://store.steampowered.com/app/1444480/Turing_Complete/)". Ce jeu, partant de la simple porte NAND, t'emmène jusqu'à construire un ordinateur entier.

    Au début, seule la porte NAND est utilisable. À chaque fois que tu arrives à créer une nouvelle porte, elle devient utilisable. C'est pourquoi chaque étape a **son propre éditeur**, qui ne propose que les portes déjà construites.

    Réalise les cinq étapes dans l'ordre, et sauvegarde chaque circuit avec le bouton "télécharger le circuit".

**Étape 1 : la porte NOT.** Seule porte disponible : NAND.

```{.logic showonly="in out nand label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    out0: {type: 'out', pos: [500, 100], id: 1, name: 'S'},
}
}
```

**Étape 2 : la porte AND.** Portes disponibles : NAND et NOT. On utilisera la double négation.

```{.logic showonly="in out nand not label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    out0: {type: 'out', pos: [500, 160], id: 2, name: 'S'},
}
}
```

**Étape 3 : la porte OR.** Portes disponibles : NAND, NOT et AND. On utilisera une loi de De Morgan.

```{.logic showonly="in out nand not and label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    out0: {type: 'out', pos: [500, 160], id: 2, name: 'S'},
}
}
```

**Étape 4 : la porte NOR.** Portes disponibles : NAND, NOT, AND et OR.

```{.logic showonly="in out nand not and or label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    out0: {type: 'out', pos: [500, 160], id: 2, name: 'S'},
}
}
```

**Étape 5 : la porte XOR.** Portes disponibles : NAND, NOT, AND, OR et NOR.

```{.logic showonly="in out nand not and or nor label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    out0: {type: 'out', pos: [500, 160], id: 2, name: 'S'},
}
}
```

!!! question "Pour aller plus loin : la porte NOR"
    Pourquoi appelle-t-on une porte NAND une porte universelle ?

    Réalise le même exercice, cette fois en partant de la porte NOR. Dans cet éditeur, seule la porte NOR est disponible : chaque porte se reconstruit avec des NOR, et il faudra peut-être les réaliser dans un ordre différent.

```{.logic showonly="in out nor label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    out0: {type: 'out', pos: [500, 160], id: 2, name: 'S'},
}
}
```

??? success "Correction : Turing Complete"

    [Télécharger la correction (turing.json)](turing.json)

    **Pourquoi NAND est-elle une porte universelle ?**

    En partant uniquement de NAND, on peut reconstruire toutes les portes :

    - **NOT** : $\overline{a.a} = \bar{a}$ → NAND(a, a)
    - **AND** : NOT(NAND(a, b))
    - **OR** : NAND($\bar{a}$, $\bar{b}$) = $\overline{\bar{a}.\bar{b}} = a + b$ (De Morgan)
    - **NOR** : NOT(OR(a, b))
    - **XOR** : AND(OR(a, b), NAND(a, b)), c'est-à-dire $(a + b).\overline{a.b}$ : au moins une des deux entrées vaut 1, **et** pas les deux à la fois.

    Toute expression booléenne pouvant s'écrire avec NOT, AND, OR, la porte NAND suffit à tout réaliser : c'est une **porte universelle**. La porte NOR l'est également.

### Circuit demi-additionneur

Ce circuit prend 2 bits en entrée et les additionne, comme s'il s'agissait d'entiers binaires dont on **pose l'addition**.

Le circuit prend en entrée deux bits $a$ et $b$. Il renvoie la somme $S$, ainsi que la retenue $C_{out}$

Ainsi, on peut directement construire la table de vérité du circuit résultant:

| $a$ | $b$ | $S$ | $C_{out}$ | Commentaire           |
| --- | --- | --- | ------- | --------------------- |
| 0   | 0   | 0   | 0       | 0+0=0 et je retiens 0 |
| 0   | 1   | 1   | 0       | 0+1=1 et je retiens 0 |
| 1   | 0   | 1   | 0       | 1+0=1 et je retiens 0 |
| 1   | 1   | 0   | 1       | 1+1=0 et je retiens 1 |

!!! question "Réalisation du demi-additionneur"
    Réalise le circuit demi-additionneur dans l'éditeur ci-dessous et télécharge le résultat.

    ??? tip "Indice léger"
        Tu cherches **deux sorties** à partir des mêmes deux entrées, donc **deux circuits séparés** qui partagent leurs entrées. Traite-les l'un après l'autre, et commence par celui dont la table de vérité te paraît la plus familière.

    ??? tip "Indice précis"
        Compare la colonne de la retenue avec la table du **ET** : elles sont identiques. Compare ensuite la colonne de la somme avec celle du **OU**, puis avec celle du **OU EXCLUSIF** : une seule des deux convient, et c'est la ligne où $a$ et $b$ valent tous les deux 1 qui tranche.

```{.logic showonly="in out not and or xor label" height=500 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    out0: {type: 'out', pos: [500, 100], id: 2, name: 'S'},
    out1: {type: 'out', pos: [500, 220], id: 3, name: 'Cout'},
}
}
```

??? success "Correction : Demi-additionneur"

    - La colonne $S$ a la table de vérité de la porte XOR : $S = a \oplus b$.
    - La colonne $C_{out}$ a la table de vérité de la porte AND : $C_{out} = a.b$.

    [Télécharger la correction (half-adder.json)](half-adder.json)

!!! question "Le demi-additionneur en Python"
    Un bit vaut 0 ou 1. Dans un fichier `python/demi_additionneur.py`, écris deux fonctions, **sans `if`** :

    - `somme(a: int, b: int) -> int`, qui renvoie le bit de somme $S$ de deux bits $a$ et $b$.
    - `retenue(a: int, b: int) -> int`, qui renvoie la retenue $C_{out}$.

    Teste-les dans `python/demi_additionneur_test.py`, sur les quatre lignes de la table du demi-additionneur.

    ??? tip "Indice"
        Additionne d'abord les deux bits comme des entiers. Que donne alors la division euclidienne par 2 ? Regarde son quotient et son reste.

    ??? success "Correction"
        **`demi_additionneur.py`**

        ```python
        """Le demi-additionneur, écrit en Python."""


        def somme(a: int, b: int) -> int:
            """Renvoie le bit de somme de deux bits a et b (0 ou 1)."""
            return (a + b) % 2


        def retenue(a: int, b: int) -> int:
            """Renvoie la retenue de l'addition de deux bits a et b (0 ou 1)."""
            return (a + b) // 2
        ```

        **`demi_additionneur_test.py`**

        ```python
        """Tests de demi_additionneur.py."""

        from demi_additionneur import retenue, somme


        def test_somme() -> None:
            assert somme(0, 0) == 0
            assert somme(0, 1) == 1
            assert somme(1, 0) == 1
            assert somme(1, 1) == 0


        def test_retenue() -> None:
            assert retenue(0, 0) == 0
            assert retenue(0, 1) == 0
            assert retenue(1, 0) == 0
            assert retenue(1, 1) == 1
        ```

        Le **reste** de la division par 2 est le bit qu'on pose, le **quotient** est la retenue : c'est exactement l'addition posée à la main. Remarque aussi que `retenue(a, b)` vaut `a * b` sur ces quatre cas : sur $\{0, 1\}$, le ET est bien une multiplication.

### Circuit additionneur complet (Full Adder)

Le circuit additionneur prend en entrée deux bits $a$ et $b$ ainsi qu'une retenue $C_{in}$.

Il émet 2 informations en sortie, la somme obtenue $S$, ainsi que la retenue $C_{out}$


!!! question "Additionneur complet"
    - Complète la table de vérité suivante pour l'additionneur complet.

    | $a$ | $b$ | $C_{in}$ | $S$                  | $C_{out}$            | Commentaire             |
    | --- | --- | -------- | -------------------- | -------------------- | ----------------------- |
    | 0   | 0   | 0        | 0                    | 0                    | 0+0+0=0 et je retiens 0 |
    | 0   | 0   | 1        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |
    | 0   | 1   | 0        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |
    | 0   | 1   | 1        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |
    | 1   | 0   | 0        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |
    | 1   | 0   | 1        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |
    | 1   | 1   | 0        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |
    | 1   | 1   | 1        | <input type="text" class="bin"/> | <input type="text" class="bin"/> | <input type="text"/>    |

    - Montre que $S = a \oplus b \oplus C_{in}$
    - Montre que $C_{out} = (a \oplus b) . C_{in} + a . b$
    - Réalise alors le circuit de l'additionneur complet dans l'éditeur ci-dessous et sauvegarde-le.

    ??? tip "Indice léger"
        Un additionneur complet additionne **trois** bits : $a$, $b$ et la retenue entrante. Or tu sais déjà en additionner **deux**. Comment obtenir la somme de trois nombres quand on ne dispose que d'un outil qui en additionne deux ?

    ??? tip "Indice précis"
        Additionne d'abord $a$ et $b$ avec un demi-additionneur : tu obtiens une somme partielle et une retenue. Additionne ensuite cette somme partielle avec $C_{in}$, avec un **second** demi-additionneur : tu obtiens la somme finale et une seconde retenue.

        Reste à décider la retenue sortante. Regarde ta table : elle vaut 1 dès que **l'une des deux** retenues intermédiaires vaut 1. Il ne peut jamais y en avoir deux à la fois, vérifie-le sur les huit lignes.

```{.logic showonly="in out not and or xor halfadder label" height=650 mode="design"}

{
v: 6,
components: {
    in0: {type: 'in', pos: [150, 100], id: 0, name: 'a'},
    in1: {type: 'in', pos: [150, 220], id: 1, name: 'b'},
    in2: {type: 'in', pos: [150, 340], id: 2, name: 'Cin'},
    out0: {type: 'out', pos: [500, 160], id: 3, name: 'S'},
    out1: {type: 'out', pos: [500, 280], id: 4, name: 'Cout'},
}
}
```

??? success "Correction : Additionneur complet"

    **Table de vérité complète :**

    | $a$ | $b$ | $C_{in}$ | $S$ | $C_{out}$ | Commentaire             |
    | --- | --- | -------- | --- | --------- | ----------------------- |
    | 0   | 0   | 0        | 0   | 0         | 0+0+0=0 et je retiens 0 |
    | 0   | 0   | 1        | 1   | 0         | 0+0+1=1 et je retiens 0 |
    | 0   | 1   | 0        | 1   | 0         | 0+1+0=1 et je retiens 0 |
    | 0   | 1   | 1        | 0   | 1         | 0+1+1=2 et je retiens 1 |
    | 1   | 0   | 0        | 1   | 0         | 1+0+0=1 et je retiens 0 |
    | 1   | 0   | 1        | 0   | 1         | 1+0+1=2 et je retiens 1 |
    | 1   | 1   | 0        | 0   | 1         | 1+1+0=2 et je retiens 1 |
    | 1   | 1   | 1        | 1   | 1         | 1+1+1=3 et je retiens 1 |

    **Preuve que $S = a \oplus b \oplus C_{in}$ :**

    | $a$ | $b$ | $C_{in}$ | $a \oplus b$ | $a \oplus b \oplus C_{in}$ | $S$ |
    | --- | --- | -------- | ------------ | -------------------------- | --- |
    | 0   | 0   | 0        | 0            | 0                          | 0   |
    | 0   | 0   | 1        | 0            | 1                          | 1   |
    | 0   | 1   | 0        | 1            | 1                          | 1   |
    | 0   | 1   | 1        | 1            | 0                          | 0   |
    | 1   | 0   | 0        | 1            | 1                          | 1   |
    | 1   | 0   | 1        | 1            | 0                          | 0   |
    | 1   | 1   | 0        | 0            | 0                          | 0   |
    | 1   | 1   | 1        | 0            | 1                          | 1   |

    Les colonnes $a \oplus b \oplus C_{in}$ et $S$ sont identiques. ✓

    **Preuve que $C_{out} = (a \oplus b).C_{in} + a.b$ :**

    | $a$ | $b$ | $C_{in}$ | $a \oplus b$ | $(a \oplus b).C_{in}$ | $a.b$ | $(a \oplus b).C_{in} + a.b$ | $C_{out}$ |
    | --- | --- | -------- | ------------ | --------------------- | ----- | --------------------------- | --------- |
    | 0   | 0   | 0        | 0            | 0                     | 0     | 0                           | 0         |
    | 0   | 0   | 1        | 0            | 0                     | 0     | 0                           | 0         |
    | 0   | 1   | 0        | 1            | 0                     | 0     | 0                           | 0         |
    | 0   | 1   | 1        | 1            | 1                     | 0     | 1                           | 1         |
    | 1   | 0   | 0        | 1            | 0                     | 0     | 0                           | 0         |
    | 1   | 0   | 1        | 1            | 1                     | 0     | 1                           | 1         |
    | 1   | 1   | 0        | 0            | 0                     | 1     | 1                           | 1         |
    | 1   | 1   | 1        | 0            | 0                     | 1     | 1                           | 1         |

    Les deux dernières colonnes sont identiques. ✓

    **Circuit :** [Télécharger la correction (full-adder.json)](full-adder.json)

!!! question "Additionneur 4 bits"
    Un additionneur 4 bits est composé d'un demi-additionneur et de trois additionneurs complets en chaîne.
    Le but est d'additionner le nombre formé par les bits de la première colonne avec le nombre formé par les bits de la deuxième colonne.

    Les composants d'affichage en bas te permettent de visualiser sous forme décimale chaque nombre, et il y en a aussi un pour le résultat.

    Réalise ce circuit et sauvegarde-le.

    ??? tip "Indice"
        Pose l'addition à la main sur deux nombres de 4 bits, et regarde ce qui circule d'une colonne à la suivante : **la retenue**, toujours de droite à gauche. Chaîne donc un demi-additionneur et trois additionneurs complets, la sortie $C_{out}$ de l'un devenant le $C_{in}$ du suivant.

        Deux questions restent, et elles se répondent en regardant ton addition posée : pourquoi la colonne la plus à droite se contente-t-elle d'un demi-additionneur ? Et que faire du $C_{out}$ du dernier ?



```{.logic showonly="in out display halfadder adder" height=750 mode="design"}

{ // JSON5
  v: 6,
  components: {
    disp0: {type: 'display', pos: [190, 645], id: '0-3'},
    in0: {type: 'in', pos: [65, 80], id: 4},
    in1: {type: 'in', pos: [150, 120], id: 5},
    in2: {type: 'in', pos: [65, 180], id: 6},
    in3: {type: 'in', pos: [150, 220], id: 7},
    in4: {type: 'in', pos: [70, 310], id: 32},
    in5: {type: 'in', pos: [155, 350], id: 33},
    in7: {type: 'in', pos: [70, 430], id: 35},
    in8: {type: 'in', pos: [160, 470], id: 36},
    disp1: {type: 'display', pos: [295, 645], id: '12-15'},
    disp2: {type: 'display', pos: [475, 645], id: [31, '38-40']},
    out1: {type: 'out', pos: [440, 80], id: 41},
    out2: {type: 'out', pos: [440, 200], id: 42},
    out3: {type: 'out', pos: [440, 330], id: 43},
    out4: {type: 'out', pos: [440, 450], id: 44},
    label0: {type: 'label', pos: [235, 650], text: '+'},
    label1: {type: 'label', pos: [370, 650], text: '='},
    label2: {type: 'label', pos: [255, 30], text: 'Additionneur 4-bits'},
  }
}
```

??? success "Correction : Additionneur 4 bits"

    [Télécharger la correction (4-bits-adder.json)](4-bits-adder.json)

## Retour à la machine

Quand le LMC exécute une instruction `ADD`, c'est l'UAL qui calcule. Elle contient un additionneur construit exactement comme le tien : des additionneurs complets en chaîne, sur 8, 16, 32 ou 64 bits au lieu de 4.

!!! question "Quand la retenue ne rentre plus"
    Avec ton additionneur 4 bits, calcule $1111 + 0001$. Que valent les quatre bits du résultat ? Où est passée la retenue ?

    ??? success "Correction"
        Les quatre bits du résultat valent $0000$. Chaque colonne produit une retenue qui passe à la suivante, et celle du dernier additionneur sort du circuit par son $C_{out}$, que le corrigé branche sur une sortie nommée `overflow`. Le résultat exact, $10000$, ne tient pas sur quatre bits.

        C'est le même débordement que dans une case du LMC, qui s'arrête à 9999 : au-delà, la valeur ne rentre plus. Pour des **entiers naturels**, un processeur le signale exactement comme ce dernier $C_{out}$.

        En complément à deux, la retenue qui sort ne dit rien. $1111 + 0001$, c'est $-1 + 1$ : le résultat $0000$ est juste, malgré la retenue perdue. Le débordement se voit alors au signe, quand deux nombres de même signe donnent un résultat de signe opposé, comme $0111 + 0001 = 1000$ dans l'[exercice de l'an 2038](../Numération/an-2038.md) : aucune retenue ne sort, et pourtant $7 + 1$ y devient $-8$.

### Un vrai processeur

Voici, photographiée au microscope, la puce du **MOS 6502**, un processeur 8 bits conçu en 1975. Il équipait l'Apple II, les Commodore PET, les Atari et le BBC Micro, et une version modifiée faisait tourner la console NES de Nintendo.

<figure markdown>
![Photographie au microscope de la puce du processeur MOS 6502](mos-6502-puce.jpg){ width="600" }
<figcaption>Puce du MOS 6502. Photographie de Pauli Rautakorpi, licence CC BY 3.0, via Wikimedia Commons. <a href="https://commons.wikimedia.org/wiki/File:MOS_6502_die.jpg">Voir en pleine résolution</a>.</figcaption>
</figure>

Tout ce qu'on voit sur cette puce est fait de transistors, qui jouent le même rôle d'interrupteur que celui du début du chapitre. Reliés entre eux, ils forment des portes logiques, et ces portes forment des circuits comme ton additionneur.

Pour les curieux, le site [Visual 6502](http://www.visual6502.org/JSSim/index.html) a reconstruit cette puce transistor par transistor à partir de photographies. Tu peux y zoomer sur la puce, puis la lancer ou l'avancer pas à pas pendant qu'elle exécute un programme.
