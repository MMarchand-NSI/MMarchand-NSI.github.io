# Logique booléenne

!!! question "Rappel d'ouverture (5 minutes, cours fermé)"
    1. Quel composant de la machine effectue les additions ?
    2. Le LMC écrit ses instructions avec quatre chiffres décimaux. Un processeur réel dispose de combien de symboles différents, et pourquoi ?
    3. Pose l'addition binaire $0110 + 0111$, en écrivant les retenues.

    ??? success "Correction"
        1. L'**unité arithmétique et logique** (UAL), à l'intérieur de l'unité centrale.
        2. **Deux**, parce que ses circuits ne savent distinguer que deux états, par exemple le passage ou non du courant. C'est le point de départ de cette page.
        3. On additionne colonne par colonne, de droite à gauche. $1 + 1$ donne $10$ en binaire : on pose $0$ et on retient $1$.

            ```
              1 1        (retenues)
              0 1 1 0
            + 0 1 1 1
            ---------
              1 1 0 1
            ```

            Pour vérifier en décimal : $6 + 7 = 13$, et l'écriture binaire $1101$ représente bien $13$. Garde cette addition en tête, c'est elle que la machine va devoir faire.

## Introduction

Dans le cours sur l'architecture de von Neumann, nous avons vu de quoi est composé un ordinateur : une unité centrale (CPU), de la mémoire, et des bus de communication. Nous avons aussi vu comment parler directement au CPU grâce au langage machine (LMC).

Nous avons vu que le CPU était capable d'effectuer des calculs, par exemple avec l'opération `ADD`. Mais comment cela fonctionne-t-il réellement à l'intérieur du processeur ?

**L'objectif de ce cours est de comprendre comment, à partir de la théorie de la logique booléenne, on peut construire des composants matériels capables de réellement effectuer des opérations comme l'addition.**

## Histoire

![Portrait de Gottfried Wilhelm Leibniz](image-2.png)

En 1703, [Gottfried Wilhelm Leibniz](https://fr.wikipedia.org/wiki/Gottfried_Wilhelm_Leibniz) publie un système d'opérations à partir de 0 et de 1, le binaire, dans son article "Explication de l'Arithmétique Binaire". Il n'est pas le premier à y penser. On retrouve des traces de précédentes tentatives en Chine dans le [Yi Jing](https://fr.wikipedia.org/wiki/Yi_Jing), le livre des mutations, au 9ème siècle avant notre ère. Et l'Anglais Thomas Harriot calculait déjà en binaire vers 1600, dans des manuscrits restés inconnus jusqu'en 1922.

Les nombres binaires étaient au centre de la théologie de Leibniz. Il croyait que les nombres binaires étaient symboliques de l'idée chrétienne de creatio ex nihilo ou de création à partir de rien. Leibniz essayait de trouver un système qui convertisse les déclarations verbales de la logique en un système purement mathématique.

![Portrait de George Boole](image-3.png)

À partir de 1847, [George Boole](https://fr.wikipedia.org/wiki/George_Boole) propose un mode de calcul permettant de
traduire des raisonnements logiques par des opérations mathématiques.
Il crée ainsi une branche des mathématiques qui définit des opérations dans
un ensemble qui ne contient que 2 éléments.

![Portrait de Claude Shannon](image-7.png)

En 1938, [Claude Shannon](https://fr.wikipedia.org/wiki/Claude_Shannon) montre que les circuits à relais, c'est-à-dire des interrupteurs commandés électriquement, se décrivent et se simplifient avec la logique de Boole.

![Portrait d'Alan Turing](image-8.png)

Avec les travaux d'[Alan Turing](https://fr.wikipedia.org/wiki/Alan_Turing) de 1936, ceci constitue le fondement de ce qui deviendra l'informatique.

## Les booléens et leurs opérations

Les booléens sont au nombre de 2 : au choix, $\{ Vrai, Faux\}$ ou $\{0, 1\}$.

On peut utiliser l'une ou l'autre des représentations, c'est justement le principe de modélisation.

D'ailleurs, en Python, ces deux comparaisons valent `True` :

```python
0 == False
1 == True
```

### NON
**Répond à la question "Est-ce que c'est faux ?"**

Le NON inverse une affirmation.

- Quand il pleut, « il pleut » est vrai et « il ne pleut pas » est faux.
- Quand il ne pleut pas, c'est l'inverse.

!!! fondamental "Le principe du tiers exclu"
    Un booléen n'a que deux valeurs, vrai ou faux : il n'en existe pas de troisième. Donc ce qui n'est pas faux est vrai, et ce qui n'est pas vrai est faux.

### ET
**Répond à la question "Est-ce que les deux sont vrais ?"**

Pour avoir le permis de conduire, il faut réussir le code ET la conduite.

- Si tu réussis les deux, tu as le permis.
- Si tu en rates un seul, ou les deux, tu ne l'as pas.

### OU (inclusif)
**Répond à la question "Est-ce qu'au moins un des deux est vrai ?"**

Au cinéma, tu as droit au tarif réduit si tu as moins de 18 ans OU si tu es étudiant.

- Si tu as moins de 18 ans, tu y as droit.
- Si tu es étudiant, tu y as droit.
- Si tu es les deux à la fois, tu y as droit aussi.
- Si tu n'es ni l'un ni l'autre, tu n'y as pas droit.

!!! warning "Le « ou » de tous les jours"
    Dans la vie courante, on entend souvent « ou » comme « l'un ou l'autre, mais pas les deux ». En logique, le OU est inclusif : il est vrai aussi quand les deux sont vrais. Pour dire « pas les deux », le français dit « soit… soit » : c'est le OU EXCLUSIF.

### OU EXCLUSIF
**Répond à la question "Est-ce que les deux sont différents ?"**

Au restaurant, la formule comprend un plat, et **soit** une entrée, **soit** un dessert.

- Entrée seule : c'est la formule.
- Dessert seul : c'est la formule.
- Entrée et dessert : ce n'est plus la formule, le deuxième se paie en plus.
- Ni l'un ni l'autre : ce n'est pas la formule non plus.

Le plateau correspond à la formule exactement quand les réponses à « entrée ? » et « dessert ? » sont différentes.

## Notation booléenne

En logique booléenne, on utilise une notation mathématique précise pour écrire les expressions :

| Opération | Notation | Exemple |
| --- | --- | --- |
| ET | $.$ (point) | $a.b$ |
| OU | $+$ | $a+b$ |
| OU EXCLUSIF (XOR, de l'anglais *exclusive or*) | $\oplus$ | $a \oplus b$ |
| NON | $\bar{\ }$ (barre) | $\bar{a}$ |

Comme en calcul, où la multiplication passe avant l'addition, les opérations ont un ordre : **NON d'abord, puis ET, puis OU**. Ainsi, "NON a ET b OU c" s'écrit $\bar{a}.b + c$ et se lit « (NON a ET b) OU c ». Pour changer cet ordre, on met des parenthèses : $\bar{a}.(b + c)$ est une autre expression. Le $\oplus$ se place comme le $+$ : $x.y \oplus x.z$ se lit $(x.y) \oplus (x.z)$.

!!! warning "Attention"
    Sur $\{0, 1\}$, le point $a.b$ donne le même résultat que la multiplication : $0 \times 1 = 0$ et $1 \times 1 = 1$. C'est le $+$ qui piège : en logique, $1 + 1$ vaut $1$, et non $2$. Le $+$ est un OU, pas une addition.

## Tables de vérité

### Qu'est-ce qu'une table de vérité ?

Ce qui est pratique quand on travaille sur un ensemble fini d'éléments comme $\{0, 1\}$, c'est qu'on peut **donner le résultat de toutes les opérations possibles**. Contrairement à l'addition $x + y$ sur $\mathbb{R}$, où il y a une infinité de cas, ici avec 2 variables booléennes il n'y a que 4 combinaisons possibles !

Une **table de vérité** est justement ce tableau qui liste **toutes les combinaisons possibles** des valeurs d'entrée (0 ou 1) et donne le résultat de l'expression pour chaque combinaison.

C'est l'outil fondamental pour étudier et comprendre une expression booléenne.

### Comment dresser une table de vérité ?

!!! fondamental "Dresser une table de vérité en trois étapes"
    1. **Identifier les variables** : repérer toutes les variables de l'expression (par exemple $a$ et $b$).
    2. **Lister toutes les combinaisons** : avec $n$ variables, il y a $2^n$ combinaisons. Pour 2 variables : 4 lignes. Pour 3 variables : 8 lignes.
    3. **Évaluer l'expression** pour chaque combinaison, en calculant étape par étape.

Tu peux vérifier tes tables de vérité sur [ce site](https://www.dcode.fr/table-verite-logique).


### Tables de vérité des opérateurs

#### Table NON

$\bar{a}$ vaut 1 quand $a$ vaut 0, et 0 quand $a$ vaut 1.

| a   | $\bar{a}$ |
| --- | --------- |
| 0   | 1         |
| 1   | 0         |

#### Table ET

$a.b$ ne vaut 1 que lorsque les deux valent 1.

| $a$ | $b$ | $a.b$ |
| --- | --- | ----- |
| 0   | 0   | 0     |
| 0   | 1   | 0     |
| 1   | 0   | 0     |
| 1   | 1   | 1     |

#### Table OU

$a+b$ vaut 1 dès qu'au moins un des deux vaut 1.

| $a$ | $b$ | $a+b$ |
| --- | --- | ----- |
| 0   | 0   | 0     |
| 0   | 1   | 1     |
| 1   | 0   | 1     |
| 1   | 1   | 1     |


#### Table OU EXCLUSIF

$a\oplus b$ ne vaut 1 que lorsque les deux sont différents.

| $a$ | $b$ | $a\oplus b$ |
| --- | --- | ----------- |
| 0   | 0   | 0           |
| 0   | 1   | 1           |
| 1   | 0   | 1           |
| 1   | 1   | 0           |


### Exemple : dresser la table de vérité d'une expression

Prenons l'expression $\bar{a} + a.b$.

Pour dresser sa table de vérité, on **décompose en sous-expressions** en ajoutant des colonnes intermédiaires :

| $a$ | $b$ | $\bar{a}$ | $a.b$ | $\bar{a} + a.b$ |
| --- | --- | --------- | ----- | ---------------- |
| 0   | 0   | 1         | 0     | 1                |
| 0   | 1   | 1         | 0     | 1                |
| 1   | 0   | 0         | 0     | 0                |
| 1   | 1   | 0         | 1     | 1                |

### Équivalence d'expressions

!!! fondamental "Équivalence"
    **Deux expressions booléennes sont équivalentes (égales) si elles ont la même table de vérité.**

Si on compare la dernière colonne du tableau ci-dessus avec la table de $\bar{a} + b$, on constate qu'elles sont identiques :

| $a$ | $b$ | $\bar{a}$ | $\bar{a} + b$ |
| --- | --- | --------- | ------------- |
| 0   | 0   | 1         | 1             |
| 0   | 1   | 1         | 1             |
| 1   | 0   | 0         | 0             |
| 1   | 1   | 0         | 1             |

On peut donc conclure que :

$$\bar{a} + a.b = \bar{a} + b$$

Ce n'est pas évident à première vue, mais la table de vérité le prouve !

!!! question "Dresser des tables de vérité"
    Dresse la table de vérité de chaque expression.

    1. $a.\bar{b}$
    2. $(a + b).\bar{c}$
    3. $\bar{a}.b + c$ et $\bar{a}.(b + c)$. Ces deux expressions ont-elles la même table ? Si non, donne une ligne où elles diffèrent.

    ??? success "Correction"
        **1. $a.\bar{b}$** vaut 1 sur une seule ligne, celle où $a$ vaut 1 et $b$ vaut 0.

        | $a$ | $b$ | $\bar{b}$ | $a.\bar{b}$ |
        | --- | --- | --------- | ----------- |
        | 0   | 0   | 1         | 0           |
        | 0   | 1   | 0         | 0           |
        | 1   | 0   | 1         | 1           |
        | 1   | 1   | 0         | 0           |

        ---

        **2. $(a + b).\bar{c}$** vaut 1 quand au moins une des entrées $a$ ou $b$ vaut 1 **et** que $c$ vaut 0. Cela fait trois lignes sur huit.

        | $a$ | $b$ | $c$ | $a+b$ | $\bar{c}$ | $(a+b).\bar{c}$ |
        | --- | --- | --- | ----- | --------- | --------------- |
        | 0   | 0   | 0   | 0     | 1         | 0               |
        | 0   | 0   | 1   | 0     | 0         | 0               |
        | 0   | 1   | 0   | 1     | 1         | 1               |
        | 0   | 1   | 1   | 1     | 0         | 0               |
        | 1   | 0   | 0   | 1     | 1         | 1               |
        | 1   | 0   | 1   | 1     | 0         | 0               |
        | 1   | 1   | 0   | 1     | 1         | 1               |
        | 1   | 1   | 1   | 1     | 0         | 0               |

        ---

        **3. Les deux expressions n'ont pas la même table.** Dans $\bar{a}.b + c$, le ET passe avant le OU : dès que $c$ vaut 1, l'expression vaut 1. Dans $\bar{a}.(b + c)$, tout est soumis à $\bar{a}$ : dès que $a$ vaut 1, l'expression vaut 0.

        | $a$ | $b$ | $c$ | $\bar{a}$ | $\bar{a}.b$ | $\bar{a}.b + c$ | $b+c$ | $\bar{a}.(b+c)$ |
        | --- | --- | --- | --------- | ----------- | --------------- | ----- | --------------- |
        | 0   | 0   | 0   | 1         | 0           | 0               | 0     | 0               |
        | 0   | 0   | 1   | 1         | 0           | 1               | 1     | 1               |
        | 0   | 1   | 0   | 1         | 1           | 1               | 1     | 1               |
        | 0   | 1   | 1   | 1         | 1           | 1               | 1     | 1               |
        | 1   | 0   | 0   | 0         | 0           | 0               | 0     | 0               |
        | 1   | 0   | 1   | 0         | 0           | **1**           | 1     | **0**           |
        | 1   | 1   | 0   | 0         | 0           | 0               | 1     | 0               |
        | 1   | 1   | 1   | 0         | 0           | **1**           | 1     | **0**           |

        Elles diffèrent sur deux lignes, celles où $a$ et $c$ valent 1. Sur la ligne $a = 1$, $b = 0$, $c = 1$ par exemple, la première vaut 1 et la seconde 0.

!!! question "Traduire une phrase en expression"
    Pour chaque phrase, choisis une lettre pour chaque affirmation, puis écris l'expression booléenne qui dit la même chose. Dresse ensuite sa table, et vérifie sur **les quatre lignes**, y compris celle où tout vaut 0, que l'expression et la phrase sont d'accord.

    1. « Tu peux sortir si tu as fini tes devoirs et rangé ta chambre. »
    2. « Le portail s'ouvre si on présente le badge ou si on tape le code. »
    3. « Le match a lieu s'il ne pleut pas et s'il y a assez de joueurs. »
    4. « Au goûter, tu prends soit une pomme, soit une banane. »
    5. « Tu ne dois pas manger à la fois le gâteau et la glace. »

    ??? tip "Indice pour la phrase 5"
        Que dit la phrase si tu ne manges ni le gâteau ni la glace ?

    ??? success "Correction"
        **1.** $d$ : « tu as fini tes devoirs », $r$ : « tu as rangé ta chambre ». L'expression est $d.r$.

        | $d$ | $r$ | $d.r$ |
        | --- | --- | ----- |
        | 0   | 0   | 0     |
        | 0   | 1   | 0     |
        | 1   | 0   | 0     |
        | 1   | 1   | 1     |

        ---

        **2.** $b$ : « on présente le badge », $c$ : « on tape le code ». L'expression est $b + c$ : avec le badge et le code à la fois, le portail s'ouvre aussi.

        | $b$ | $c$ | $b + c$ |
        | --- | --- | ------- |
        | 0   | 0   | 0       |
        | 0   | 1   | 1       |
        | 1   | 0   | 1       |
        | 1   | 1   | 1       |

        ---

        **3.** $p$ : « il pleut », $j$ : « il y a assez de joueurs ». L'expression est $\bar{p}.j$.

        | $p$ | $j$ | $\bar{p}$ | $\bar{p}.j$ |
        | --- | --- | --------- | ----------- |
        | 0   | 0   | 1         | 0           |
        | 0   | 1   | 1         | 1           |
        | 1   | 0   | 0         | 0           |
        | 1   | 1   | 0         | 0           |

        ---

        **4.** $p$ : « tu prends une pomme », $b$ : « tu prends une banane ». « Soit… soit » est un OU EXCLUSIF : l'expression est $p \oplus b$.

        | $p$ | $b$ | $p \oplus b$ |
        | --- | --- | ------------ |
        | 0   | 0   | 0            |
        | 0   | 1   | 1            |
        | 1   | 0   | 1            |
        | 1   | 1   | 0            |

        ---

        **5.** $g$ : « tu manges le gâteau », $l$ : « tu manges la glace ». La phrase interdit seulement les deux à la fois : l'expression est $\overline{g.l}$, qui s'écrit aussi $\bar{g} + \bar{l}$ par la loi de De Morgan.

        | $g$ | $l$ | $g.l$ | $\overline{g.l}$ | $g \oplus l$ |
        | --- | --- | ----- | ---------------- | ------------ |
        | 0   | 0   | 0     | **1**            | **0**        |
        | 0   | 1   | 0     | 1                | 1            |
        | 1   | 0   | 0     | 1                | 1            |
        | 1   | 1   | 1     | 0                | 0            |

        Si tu as écrit $g \oplus l$, regarde la première ligne : tu ne manges ni le gâteau ni la glace, la phrase est respectée, et pourtant $g \oplus l$ vaut 0. Les deux expressions ne diffèrent que sur cette ligne, et c'est pour cela qu'il faut toujours la vérifier.

!!! question "Pour les curieux : soit lundi, soit mardi, soit mercredi"
    « Marie ira au cinéma soit lundi, soit mardi, soit mercredi » veut dire qu'elle ira **un seul** de ces trois jours. On note $a$ pour « Marie va au cinéma lundi », $b$ pour mardi et $c$ pour mercredi.

    1. Dresse la table de vérité de $a \oplus b \oplus c$ : calcule d'abord $a \oplus b$, puis le OU EXCLUSIF de ce résultat avec $c$.
    2. Sur quelles lignes cette expression vaut-elle 1 ? Sur chacune de ces lignes, la phrase « soit lundi, soit mardi, soit mercredi » est-elle vraie ?
    3. Écris une expression qui vaut 1 exactement quand Marie va au cinéma un seul des trois jours.

    ??? tip "Indice pour la question 3"
        La phrase est vraie sur trois lignes seulement. Écris pour chacune une expression qui ne vaut 1 que sur cette ligne, puis relie les trois par des OU.

    ??? success "Correction"
        **1.**

        | $a$ | $b$ | $c$ | $a \oplus b$ | $a \oplus b \oplus c$ | un seul jour |
        | --- | --- | --- | ------------ | ---------------------- | ------------ |
        | 0   | 0   | 0   | 0            | 0                      | 0            |
        | 0   | 0   | 1   | 0            | 1                      | 1            |
        | 0   | 1   | 0   | 1            | 1                      | 1            |
        | 0   | 1   | 1   | 1            | 0                      | 0            |
        | 1   | 0   | 0   | 1            | 1                      | 1            |
        | 1   | 0   | 1   | 1            | 0                      | 0            |
        | 1   | 1   | 0   | 0            | 0                      | 0            |
        | 1   | 1   | 1   | 0            | **1**                  | **0**        |

        **2.** $a \oplus b \oplus c$ vaut 1 sur quatre lignes : les trois où un seul jour vaut 1, et la dernière, où **les trois** valent 1. Sur cette dernière ligne, Marie va au cinéma trois fois, et la phrase est fausse.

        Avec trois termes, le OU EXCLUSIF ne veut donc plus dire « un seul ». Il vaut 1 quand le nombre de termes vrais est **impair** : un ou trois. La langue et la logique se séparent dès le troisième terme.

        **3.** Une ligne par jour :

        $$a.\bar{b}.\bar{c} + \bar{a}.b.\bar{c} + \bar{a}.\bar{b}.c$$

        Chacun des trois termes ne vaut 1 que sur une seule ligne, celle où un jour vaut 1 et les deux autres 0.

## Ce qu'il faut retenir pour la suite

Pour construire un additionneur, la page suivante a besoin de deux choses : les **tables de vérité de quatre opérateurs**, et **quatre égalités** qui permettent de remplacer une expression par une autre.

!!! abstract "Les quatre tables"
    | $a$ | $b$ | $a.b$ (ET) | $a+b$ (OU) | $a \oplus b$ (XOR) |
    | :-: | :-: | :-: | :-: | :-: |
    | 0 | 0 | 0 | 0 | 0 |
    | 0 | 1 | 0 | 1 | 1 |
    | 1 | 0 | 0 | 1 | 1 |
    | 1 | 1 | 1 | 1 | 0 |

    Et $\bar{a}$ (NON) vaut 1 quand $a$ vaut 0, et 0 quand $a$ vaut 1.

    Retiens surtout la ligne qui distingue le OU du OU EXCLUSIF : quand les deux entrées valent 1, le OU vaut **1** et le XOR vaut **0**. C'est exactement ce qui fera la différence entre un bit de somme et une retenue.

!!! abstract "Les quatre égalités"
    | Égalité | Où elle sert |
    | --- | --- |
    | $\bar{\bar{x}} = x$ (double négation) | Construire les portes à partir de la porte NAND, page suivante |
    | $\overline{x + y} = \bar{x}.\bar{y}$ (loi de De Morgan) | Les portes, puis nier un `or` en Python |
    | $\overline{x.y} = \bar{x} + \bar{y}$ (loi de De Morgan) | Les portes, puis nier un `and` en Python |
    | $x \oplus y = \bar{x}.y + x.\bar{y}$ | Reconnaître un OU EXCLUSIF dans un circuit |

    Les deux lois de De Morgan reviennent dans [Les conditionnelles](../prog/conditionnelles.md#nier-une-condition-les-lois-de-de-morgan), sur des conditions écrites en Python : `not (a and b)` équivaut à `not a or not b`.

!!! question "Démontrer les quatre égalités"
    Montre chacune des quatre égalités par une table de vérité.

    1. $\bar{\bar{x}} = x$
    2. $\overline{x + y} = \bar{x} . \bar{y}$
    3. $\overline{x . y} = \bar{x} + \bar{y}$
    4. $x \oplus y = \bar{x}.y + x.\bar{y}$

    ??? success "Correction"
        **1. $\bar{\bar{x}} = x$**

        | $x$ | $\bar{x}$ | $\bar{\bar{x}}$ |
        | --- | --------- | --------------- |
        | 0   | 1         | 0               |
        | 1   | 0         | 1               |

        La colonne $\bar{\bar{x}}$ est identique à la colonne $x$. ✓

        ---

        **2. $\overline{x + y} = \bar{x}.\bar{y}$** (1ère loi de De Morgan)

        | $x$ | $y$ | $x+y$ | $\overline{x+y}$ | $\bar{x}$ | $\bar{y}$ | $\bar{x}.\bar{y}$ |
        | --- | --- | ------ | ---------------- | --------- | --------- | ----------------- |
        | 0   | 0   | 0      | 1                | 1         | 1         | 1                 |
        | 0   | 1   | 1      | 0                | 1         | 0         | 0                 |
        | 1   | 0   | 1      | 0                | 0         | 1         | 0                 |
        | 1   | 1   | 1      | 0                | 0         | 0         | 0                 |

        Les colonnes $\overline{x+y}$ et $\bar{x}.\bar{y}$ sont identiques. ✓

        ---

        **3. $\overline{x.y} = \bar{x} + \bar{y}$** (2ème loi de De Morgan)

        | $x$ | $y$ | $x.y$ | $\overline{x.y}$ | $\bar{x}$ | $\bar{y}$ | $\bar{x}+\bar{y}$ |
        | --- | --- | ------ | ---------------- | --------- | --------- | ----------------- |
        | 0   | 0   | 0      | 1                | 1         | 1         | 1                 |
        | 0   | 1   | 0      | 1                | 1         | 0         | 1                 |
        | 1   | 0   | 0      | 1                | 0         | 1         | 1                 |
        | 1   | 1   | 1      | 0                | 0         | 0         | 0                 |

        Les colonnes $\overline{x.y}$ et $\bar{x}+\bar{y}$ sont identiques. ✓

        ---

        **4. $x \oplus y = \bar{x}.y + x.\bar{y}$**

        | $x$ | $y$ | $\bar{x}$ | $\bar{y}$ | $\bar{x}.y$ | $x.\bar{y}$ | $\bar{x}.y + x.\bar{y}$ | $x \oplus y$ |
        | --- | --- | --------- | --------- | ----------- | ----------- | ----------------------- | ------------ |
        | 0   | 0   | 1         | 1         | 0           | 0           | 0                       | 0            |
        | 0   | 1   | 1         | 0         | 1           | 0           | 1                       | 1            |
        | 1   | 0   | 0         | 1         | 0           | 1           | 1                       | 1            |
        | 1   | 1   | 0         | 0         | 0           | 0           | 0                       | 0            |

        Les colonnes $\bar{x}.y + x.\bar{y}$ et $x \oplus y$ sont identiques. ✓

## S'entraîner à calculer sur les expressions

Les exercices qui suivent n'apportent rien de neuf. Ils servent à rendre le calcul sur les expressions booléennes rapide et sûr, pour qu'il ne te coûte plus d'effort quand tu en auras besoin dans un circuit ou dans une condition.

!!! question "Propriétés de base"
    Que valent les expressions suivantes ?

    Calcule chaque résultat deux fois :

    - une fois en français, d'après les définitions de ET, OU, NON
    - une fois par table de vérité

    1. $1+a$
    2. $1.a$
    3. $0+a$
    4. $0.a$
    5. $a.\bar{a}$
    6. $a+\bar{a}$

    ??? success "Correction : Propriétés de base"

        **1. $1 + a = 1$**

        En français : "1 OU a". Le OU est vrai dès qu'au moins une entrée est vraie. 1 est toujours vrai, donc le résultat est toujours 1.

        | $a$ | $1 + a$ |
        | --- | ------- |
        | 0   | 1       |
        | 1   | 1       |

        ---

        **2. $1.a = a$**

        En français : "1 ET a". Le ET est vrai seulement si les deux sont vrais. 1 est toujours vrai, donc le résultat dépend uniquement de $a$.

        | $a$ | $1.a$ |
        | --- | ----- |
        | 0   | 0     |
        | 1   | 1     |

        ---

        **3. $0 + a = a$**

        En français : "0 OU a". 0 est toujours faux, donc le résultat dépend uniquement de $a$.

        | $a$ | $0 + a$ |
        | --- | ------- |
        | 0   | 0       |
        | 1   | 1       |

        ---

        **4. $0.a = 0$**

        En français : "0 ET a". Le ET exige que les deux soient vrais. 0 est toujours faux, donc le résultat est toujours 0.

        | $a$ | $0.a$ |
        | --- | ----- |
        | 0   | 0     |
        | 1   | 0     |

        ---

        **5. $a.\bar{a} = 0$**

        En français : "$a$ ET (NON $a$)". $a$ et $\bar{a}$ sont toujours opposés, ils ne peuvent jamais être vrais simultanément.

        | $a$ | $\bar{a}$ | $a.\bar{a}$ |
        | --- | --------- | ----------- |
        | 0   | 1         | 0           |
        | 1   | 0         | 0           |

        ---

        **6. $a + \bar{a} = 1$**

        En français : "$a$ OU (NON $a$)". L'un des deux est toujours vrai, donc le résultat est toujours 1. C'est le principe du tiers exclu, vu avec le NON, écrit en calcul.

        | $a$ | $\bar{a}$ | $a + \bar{a}$ |
        | --- | --------- | ------------- |
        | 0   | 1         | 1             |
        | 1   | 0         | 1             |

!!! question "Absorption"
    Montre que :

    1. $x + x.y = x$
    2. $x.(x + y) = x$

    ??? success "Correction : Absorption"

        **1. $x + x.y = x$**

        | $x$ | $y$ | $x.y$ | $x + x.y$ |
        | --- | --- | ------ | --------- |
        | 0   | 0   | 0      | 0         |
        | 0   | 1   | 0      | 0         |
        | 1   | 0   | 0      | 1         |
        | 1   | 1   | 1      | 1         |

        La colonne $x + x.y$ est identique à la colonne $x$. ✓

        ---

        **2. $x.(x + y) = x$**

        | $x$ | $y$ | $x+y$ | $x.(x+y)$ |
        | --- | --- | ------ | --------- |
        | 0   | 0   | 0      | 0         |
        | 0   | 1   | 1      | 0         |
        | 1   | 0   | 1      | 1         |
        | 1   | 1   | 1      | 1         |

        La colonne $x.(x+y)$ est identique à la colonne $x$. ✓

!!! question "Distributivité"

    Montre que :

    1. $x.(y + z) = x.y + x.z$, autrement dit $.$ est distributif sur $+$
    2. $x + y.z = (x + y).(x + z)$, autrement dit $+$ est distributif sur $.$
    3. $x.(y \oplus z) = x.y \oplus x.z$, autrement dit $.$ est distributif sur $\oplus$

    ??? success "Correction : Distributivité"

        **1. $x.(y + z) = x.y + x.z$**

        | $x$ | $y$ | $z$ | $y+z$ | $x.(y+z)$ | $x.y$ | $x.z$ | $x.y+x.z$ |
        | --- | --- | --- | ----- | --------- | ----- | ----- | --------- |
        | 0   | 0   | 0   | 0     | 0         | 0     | 0     | 0         |
        | 0   | 0   | 1   | 1     | 0         | 0     | 0     | 0         |
        | 0   | 1   | 0   | 1     | 0         | 0     | 0     | 0         |
        | 0   | 1   | 1   | 1     | 0         | 0     | 0     | 0         |
        | 1   | 0   | 0   | 0     | 0         | 0     | 0     | 0         |
        | 1   | 0   | 1   | 1     | 1         | 0     | 1     | 1         |
        | 1   | 1   | 0   | 1     | 1         | 1     | 0     | 1         |
        | 1   | 1   | 1   | 1     | 1         | 1     | 1     | 1         |

        Les colonnes $x.(y+z)$ et $x.y+x.z$ sont identiques. ✓

        ---

        **2. $x + y.z = (x + y).(x + z)$**

        | $x$ | $y$ | $z$ | $y.z$ | $x+y.z$ | $x+y$ | $x+z$ | $(x+y).(x+z)$ |
        | --- | --- | --- | ----- | ------- | ----- | ----- | ------------- |
        | 0   | 0   | 0   | 0     | 0       | 0     | 0     | 0             |
        | 0   | 0   | 1   | 0     | 0       | 0     | 1     | 0             |
        | 0   | 1   | 0   | 0     | 0       | 1     | 0     | 0             |
        | 0   | 1   | 1   | 1     | 1       | 1     | 1     | 1             |
        | 1   | 0   | 0   | 0     | 1       | 1     | 1     | 1             |
        | 1   | 0   | 1   | 0     | 1       | 1     | 1     | 1             |
        | 1   | 1   | 0   | 0     | 1       | 1     | 1     | 1             |
        | 1   | 1   | 1   | 1     | 1       | 1     | 1     | 1             |

        Les colonnes $x+y.z$ et $(x+y).(x+z)$ sont identiques. ✓

        ---

        **3. $x.(y \oplus z) = x.y \oplus x.z$**

        | $x$ | $y$ | $z$ | $y \oplus z$ | $x.(y \oplus z)$ | $x.y$ | $x.z$ | $x.y \oplus x.z$ |
        | --- | --- | --- | ------------ | ---------------- | ----- | ----- | ---------------- |
        | 0   | 0   | 0   | 0            | 0                | 0     | 0     | 0                |
        | 0   | 0   | 1   | 1            | 0                | 0     | 0     | 0                |
        | 0   | 1   | 0   | 1            | 0                | 0     | 0     | 0                |
        | 0   | 1   | 1   | 0            | 0                | 0     | 0     | 0                |
        | 1   | 0   | 0   | 0            | 0                | 0     | 0     | 0                |
        | 1   | 0   | 1   | 1            | 1                | 0     | 1     | 1                |
        | 1   | 1   | 0   | 1            | 1                | 1     | 0     | 1                |
        | 1   | 1   | 1   | 0            | 0                | 1     | 1     | 0                |

        Les colonnes $x.(y \oplus z)$ et $x.y \oplus x.z$ sont identiques. ✓

### Preuve calculatoire

Maintenant que l'on dispose de la distributivité, il est possible de **démontrer certaines égalités par le calcul** plutôt que par table de vérité. Par exemple, pour montrer que $x + x.y = x$ :

$$x + x.y = x.1 + x.y = x.(1 + y) = x.1 = x$$

On a utilisé successivement : le fait que $x.1 = x$, la distributivité de $.$ sur $+$, puis le fait que $1 + y = 1$.

!!! question "Pour les curieux : prouver par le calcul"
    Montre chaque égalité **par le calcul**, sans table de vérité, en justifiant chaque étape par une propriété de base ou une distributivité. Tu peux ensuite vérifier ton résultat par une table.

    1. $x.(x + y) = x$, la seconde absorption. *Développe, puis remarque que $x.x = x$.*
    2. $\bar{x} + x.y = \bar{x} + y$
    3. $x.y + x.\bar{y} = x$
    4. $(x + y).(x + \bar{y}) = x$
    5. **Défi** : $x.y + \bar{x}.z + y.z = x.y + \bar{x}.z$. *Commence par écrire $y.z$ sous la forme $y.z.1$, puis remplace $1$ par $x + \bar{x}$.*

    ??? success "Correction"
        **1.** $x.(x + y) = x.x + x.y = x + x.y = x$

        On a utilisé : la distributivité de $.$ sur $+$, le fait que $x.x = x$ (« $x$ ET $x$ » vaut $x$), puis la première absorption, $x + x.y = x$, démontrée juste au-dessus.

        ---

        **2.** $\bar{x} + x.y = (\bar{x} + x).(\bar{x} + y) = 1.(\bar{x} + y) = \bar{x} + y$

        On a utilisé : la distributivité de $+$ sur $.$, $a + \bar{a} = 1$, puis $1.a = a$.

        ---

        **3.** $x.y + x.\bar{y} = x.(y + \bar{y}) = x.1 = x$

        On a utilisé : la distributivité de $.$ sur $+$, lue de droite à gauche (on met $x$ en facteur), $a + \bar{a} = 1$, puis $1.a = a$.

        ---

        **4.** $(x + y).(x + \bar{y}) = x + y.\bar{y} = x + 0 = x$

        On a utilisé : la distributivité de $+$ sur $.$, lue de droite à gauche. On reconnaît la forme $(x + a).(x + b) = x + a.b$, avec $a = y$ et $b = \bar{y}$. Puis $a.\bar{a} = 0$, et enfin $0 + a = a$.

        ---

        **5.** On développe le terme $y.z$ :

        $$y.z = y.z.1 = y.z.(x + \bar{x}) = x.y.z + \bar{x}.y.z$$

        L'expression de gauche devient donc $x.y + \bar{x}.z + x.y.z + \bar{x}.y.z$. On regroupe chaque terme nouveau avec celui qui l'absorbe :

        $$\underbrace{x.y + x.y.z}_{= \; x.y} + \underbrace{\bar{x}.z + \bar{x}.z.y}_{= \; \bar{x}.z} = x.y + \bar{x}.z$$

        Chaque accolade est une absorption, $a + a.b = a$, avec $a = x.y$ puis $a = \bar{x}.z$. Le terme $y.z$ était donc inutile : un circuit qui le calcule fait du travail pour rien.

## Pour finir : simplifier, une question ouverte

Tu sais maintenant prouver qu'une expression est égale à une autre, par une table ou par le calcul. Mais **trouver** l'expression la plus courte possible, celle qui fait le circuit le plus petit, est une autre affaire.

La table de vérité ne suffit plus dès qu'il y a beaucoup de variables : elle a $2^n$ lignes. Avec 10 variables, cela fait 1024 lignes. Avec 64, il en faudrait environ $1{,}8 \times 10^{19}$, et un ordinateur qui en calculerait un milliard par seconde y passerait près de 600 ans.

On ne connaît aucune méthode rapide pour trouver l'expression la plus simple, et personne ne sait s'il en existe une. Cette question est liée au [problème P = NP](https://fr.wikipedia.org/wiki/Probl%C3%A8me_P_%3D_NP) : un problème dont on peut **vérifier** rapidement une solution peut-il toujours être **résolu** rapidement ? Une méthode rapide pour simplifier les expressions booléennes prouverait que oui. C'est l'un des sept problèmes du prix du millénaire, posés en 2000 par l'institut Clay, et chacun est doté d'un million de dollars.
