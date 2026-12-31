# Les fonctions

!!! question "Prédire la valeur"
    Écris la valeur de l'expression demandée comme Python l'écrirait (`'abc'`, `True`, `2.0`), puis valide. Quand le champ est marqué « affiche », écris plutôt ce que le programme affiche. Si le programme s'arrête sur une erreur, écris `erreur`. Les valeurs changent à chaque essai.

<script type="text/x-silent-teacher" data-titre="Les fonctions">
def f(x: int) -> int:
    return x * {{k:2..4}}

f({{a:1..5}})
---
def f(x: int) -> int:
    return x + 1

f(f({{a:1..5}}))
---
def f(a: int, b: int) -> int:
    return a - b

f({{b:1..4}}, {{a:5..9}})
---
def carre(x: int) -> int:
    return x * x

def g(x: int) -> int:
    return carre(x) + {{k:1..3}}

g({{a:2..5}})
---
def f(x: int) -> None:
    print(x * 2)

r = f({{a:1..5}})
print(r)
</script>
<script src="/javascripts/silent_teacher.js" defer></script>

!!! note "Rappel d'ouverture (5 minutes, cours fermé)"
    Réponds **sans rouvrir** les pages précédentes, en écrivant tes réponses.

    1. Après `x = 5`, puis `x = x * 2 + 1`, puis `x = x - 4`, que vaut `x` ?
    2. Que valent `23 // 4` et `23 % 4` ? Quelle égalité relie ces deux résultats à `23` et à `4` ?
    3. Que vaut `n % 2 == 0` quand `n` vaut `14` ? Et quand `n` vaut `9` ?

    ??? success "Correction"
        1. `7`. La deuxième ligne calcule `5 * 2 + 1`, soit `11`, **puis** range le résultat dans `x` ; la troisième calcule `11 - 4`.
        2. `5` et `3`, et on a bien `4 * 5 + 3 = 23`.
        3. `True` pour `14`, `False` pour `9`. Le reste de la division par `2` dit si un nombre est pair, et la comparaison `==` rend un booléen.

## Pourquoi des fonctions ?

En programmation, on a souvent besoin de réutiliser du code, à quelque chose près.

Imagine qu'on doive dessiner un carré et que cela prenne 10 lignes de code. Pour dessiner 50 carrés, faut-il écrire 500 lignes ? Non. On range le code qui dessine un carré dans une **fonction**, et il suffit ensuite d'une ligne pour l'appeler.

Tu utilises déjà des fonctions écrites par d'autres. `print` appelle elle-même tout un tas de fonctions, jusque dans les tréfonds de l'ordinateur, pour allumer les bons pixels à l'écran.

!!! abstract "Définition : fonction"
    Une fonction est un **bloc de code nommé et réutilisable qui réalise une tâche précise**.

    Une fonction a :

    - un **nom** ;
    - des **paramètres** ;
    - du **code** à exécuter ;
    - et elle peut éventuellement **renvoyer une donnée**.

## Une fonction, vue par la machine

Reprends le simulateur **LMC** du chapitre sur l'architecture. Cette machine sait appeler une fonction, avec deux instructions qui ne figurent pas dans la table du chapitre. Elles te sont données ici.

| Instruction | Ce que fait la machine |
|---|---|
| `JSR <adr>` (*jump to subroutine*) | Elle **note dans `LR` le numéro de la case suivante**, puis elle va à la case n°`<adr>`. |
| `RET` (*return*) | Elle **repart à la case dont `LR` porte le numéro**. |

`LR` est un registre, comme l'accumulateur. Le simulateur l'affiche dans le processeur, sous `ACC`, `PC` et `SI`, et il ne sert qu'à retenir **où revenir**.

!!! question "Trois appels, une seule fonction"
    Recopie ce programme dans un fichier `double.lmc`. Sur ton cahier, écris ce qu'il affiche dans l'ordre, et combien de fois le calcul du double est écrit dans le programme.

    Puis assemble, charge, et clique **Run**.

    **N'ouvre pas le simulateur tant que tu n'as pas écrit tes réponses.**

    ```
            LDA a
            JSR double
            OUT
            LDA b
            JSR double
            OUT
            LDA c
            JSR double
            OUT
            HLT

    double: STA t
            ADD t
            RET

    a:      DAT 7
    b:      DAT 12
    c:      DAT 30
    t:      DAT
    ```

    ??? success "Correction"
        Il affiche `14`, `24`, `60`.

        Il est écrit **une seule fois**. `double:` désigne la case n°10, et les trois instructions de `double` occupent les cases n°10, n°11 et n°12. Le programme s'en sert trois fois, depuis les cases n°1, n°4 et n°7.

        Pour tripler au lieu de doubler, il n'y a qu'un seul endroit à reprendre.

!!! question "Où la machine revient-elle ?"
    Les trois appels exécutent les mêmes cases n°10, n°11 et n°12. Complète ce tableau sur ton cahier, puis vérifie avec **Step**, qui exécute une instruction à la fois, en regardant `LR`.

    | Appel | `JSR` est en case n° | `LR` juste après le `JSR` | `RET` repart en case n° |
    | :--: | :--: | :--: | :--: |
    | le 1er | 1 | | |
    | le 2e | 4 | | |
    | le 3e | 7 | | |

    ??? success "Correction"
        | Appel | `JSR` est en case n° | `LR` juste après le `JSR` | `RET` repart en case n° |
        | :--: | :--: | :--: | :--: |
        | le 1er | 1 | 2 | 2 |
        | le 2e | 4 | 5 | 5 |
        | le 3e | 7 | 8 | 8 |

        `LR` contient toujours le numéro de la case qui suit le `JSR`, donc une adresse différente à chaque appel. C'est l'**appel** qui dit où revenir, pas la fonction. `double` ne sait rien de ceux qui l'appellent, et c'est ce qui lui permet d'être appelée depuis n'importe où.

!!! question "Ajoute une mini fonction"
    Le troisième nombre affiché doit devenir le double de `c`, **augmenté de 1**.

    Écris une fonction `plus1` qui ajoute 1 à l'accumulateur, appelle-la au bon endroit, et vérifie avec **Run**. Puis, sur ton cahier : qu'afficherait le programme si tu avais écrit `plus1` juste **avant** le `HLT` ?

    ??? success "Correction"
        Deux instructions suffisent, et elles se rangent **après** le `HLT`, à côté de `double`. Voici la fin du programme, le début ne change pas :

        ```
                LDA c
                JSR double
                JSR plus1
                OUT
                HLT

        double: STA t
                ADD t
                RET

        plus1:  ADD un
                RET

        a:      DAT 7
        b:      DAT 12
        c:      DAT 30
        t:      DAT
        un:     DAT 1
        ```

        Il affiche `14`, `24`, `61`.

        Écrite juste avant le `HLT`, `plus1` serait **sur le chemin**. Après le troisième `OUT`, la machine entrerait dedans sans que personne l'appelle, et son `RET` la renverrait à la case n°9, celle du `OUT`, puisque `LR` y est resté. Le programme afficherait `14`, `24`, `61`, puis `62`, `63`, `64`... sans fin.

        Rien, dans la mémoire, ne marque une fonction comme telle. C'est le `HLT` qui arrête la machine avant elle, et c'est pour cela qu'une fonction s'écrit **après** lui.

!!! abstract "La même chose en Python"
    | Dans le LMC | En Python |
    |---|---|
    | l'étiquette `double:` | le nom de la fonction |
    | l'accumulateur avant le `JSR` | l'argument que tu donnes |
    | l'accumulateur après le `RET` | la valeur renvoyée |
    | `RET` | `return` |
    | `LR` | rien de visible |

    Python garde la même information, où revenir, et ne la montre pas. C'est pour cela que tu peux écrire `double(a) + double(b)` sans te demander où le programme reprend.

    Et ce que le `HLT` fait ici, c'est `def` qui le fait en Python : il met le corps de la fonction **hors du chemin**, de sorte que rien ne s'exécute tant que personne n'appelle.

## 1. Avant tout : la signature

!!! success "La méthode, dans l'ordre"
    Avant d'écrire la moindre ligne de code, on **définit le contrat** de la fonction :

    1. sa **signature** ;
    2. sa **docstring** (ce qu'elle fait) ;
    3. puis seulement son **code** ;
    4. et son **`return`** si elle renvoie quelque chose.

Commençons par **lire** une fonction qui existe déjà, `randint`, avant d'en écrire une nous-mêmes.

```python
from random import randint

valeur_de_retour = randint(3, 50)
print(valeur_de_retour)
help(randint)
```

La **tâche** de `randint` est de renvoyer un entier pseudo-aléatoire dans un intervalle $[a..b]$.

- elle a un **nom** : `randint` (random integer) ;
- elle a **2 paramètres** : la borne basse, puis la borne haute ;
- elle **exécute du code** (rien ne tombe du ciel) ;
- elle **renvoie une donnée** : le nombre tiré.

Voici comment sa première ligne est écrite :

```python
def randint(a: int, b: int) -> int:
    """Renvoie un entier dans l'intervalle [a, b]"""
    ...  # le code
```

!!! fondamental "Définition : la signature"
    La **première ligne** d'une fonction est sa **signature**. Elle comprend :

    1. le **nom** de la fonction ;
    2. la **liste des paramètres**, entre parenthèses, chacun avec son **nom et son type** (`nom: type`) ;
    3. le **type de la valeur renvoyée**, après une flèche `->` (facultatif mais recommandé).

    La ligne juste en dessous est la **docstring** : une phrase qui décrit ce que fait la fonction. Le code vient ensuite, **indenté**.

!!! tip "Savoir-faire : écrire une signature"
    ```python
    def randint(a: int, b: int) -> int:
    ```

    1. le mot-clé **`def`** annonce la signature ;
    2. un **nom évocateur** de la tâche (`randint`) ;
    3. les **paramètres entre parenthèses**, séparés par des virgules, chacun sous la forme `nom: type` ;
    4. une **flèche `->`** suivie du type de la donnée renvoyée ;
    5. **on n'oublie pas les deux-points** à la fin.

    Cette ligne dit : la fonction s'appelle `randint`, prend deux entiers `a` et `b`, et renvoie un entier.

!!! example "Prendre du recul : la même idée dans d'autres langages"
    Signature d'une fonction `addition` de deux entiers, selon le langage :

    ```rust
    fn addition(a: i32, b: i32) -> i32          // Rust
    ```
    ```java
    public static int addition(int a, int b)    // Java, C#
    ```
    ```c
    int addition(int a, int b)                  // C, C++
    ```
    ```typescript
    function addition(a: number, b: number): number   // TypeScript
    ```
    ```ruby
    def addition(a, b)                          # Ruby (types non déclarés)
    ```

    Partout, on retrouve un nom, des paramètres et (souvent) un type de retour.

!!! question "Exercice papier : écrire des signatures et des docstrings"
    Pour chaque fonction, trouve un nom et des noms de paramètres adéquats, et renseigne bien les **types** des paramètres et du retour. **N'écris pas encore le code**, seulement la signature et la docstring.

    1. Calcule le cube d'un nombre entier.
    2. Vérifie si un nombre entier est pair.
    3. Concatène deux chaînes de caractères.
    4. Calcule la somme des éléments d'une liste d'entiers.
    5. Vérifie si un élément est présent dans une liste d'entiers.
    6. Convertit une température de degrés Celsius en degrés Fahrenheit.
    7. Trouve le plus grand élément d'une liste d'entiers.
    8. Calcule la moyenne des notes d'une liste de notes.
    9. Vérifie si un texte est un palindrome.

    !!! hint "Aide sur les types, dont un que tu n'as pas encore vu"
        Une liste de quelque chose est de type `list`. Une liste d'entiers se note `list[int]`, une liste de chaînes `list[str]`, une liste de listes d'entiers `list[list[int]]`.

        Les listes sont étudiées plus loin, dans [Les listes](../prog/listes.md) : ici, tu n'as **pas** à savoir les manipuler, seulement à écrire le type dans la signature. C'est justement l'intérêt de l'exercice : on peut énoncer un contrat sur une donnée dont on ne sait pas encore programmer le traitement.

## 2. Le corps de la fonction et `return`

Pour coder une fonction, on part de sa signature et du nom de ses paramètres. On considère que **la fonction ne connaît que ses paramètres**, pas les variables extérieures.

On écrit du code normalement, et on utilise le mot-clé **`return`** pour renvoyer le résultat calculé.

```python
def carre(x: float) -> float:
    """Calcule le carré du flottant passé en paramètre"""
    resultat = x * x
    return resultat
```

Quand on exécute cette cellule, **il ne se passe rien** à l'écran : on a seulement *appris* à Python à calculer un carré. Pour qu'il le fasse, il faut **appeler** la fonction :

```python
var = carre(7)
print(var)     # affiche 49
```

### Ce qui se passe vraiment lors d'un appel

!!! abstract "Dérouler `b = carre(5.3)` pas à pas"
    1. Python rencontre l'appel `carre(5.3)`. Il met la suite de côté et entre dans la fonction.
    2. L'argument `5.3` est **rangé dans le paramètre** `x` : à l'intérieur, `x` vaut `5.3`.
    3. Le corps s'exécute : `resultat = x * x`, donc `resultat` vaut `28.09`.
    4. `return resultat` : la fonction **renvoie** `28.09` et s'arrête aussitôt.
    5. La valeur renvoyée **remplace l'appel** : la ligne devient `b = 28.09`.
    6. `b` vaut donc `28.09`.

    À retenir : **un appel de fonction se comporte comme la valeur qu'il renvoie.** `carre(5.3)` finit par « valoir » `28.09`, et peut donc s'utiliser partout où une valeur est attendue.

!!! tip "`return` en bref"
    - Dès que Python rencontre un `return`, il **quitte** la fonction.
    - **Sans `return`, une fonction ne renvoie rien** d'utilisable.
    - Il peut y avoir plusieurs `return`, mais quand on peut l'éviter, c'est plus clair.

!!! danger "Piège classique : `return` n'est pas `print`"
    Ces deux fonctions se ressemblent, mais ne font pas la même chose :

    ```python
    def carre_ok(x: float) -> float:
        return x * x

    def carre_faux(x: float) -> float:   # ERREUR fréquente à ne pas reproduire
        print(x * x)
    ```

    - `carre_ok(5)` **renvoie** `25` : on peut réutiliser cette valeur, `b = carre_ok(5)` met `25` dans `b`.
    - `carre_faux(5)` **affiche** `25` mais **ne renvoie rien** : `b = carre_faux(5)` met `None` dans `b`.

    `print` sert à *montrer* quelque chose à l'utilisateur. `return` sert à *rendre* une valeur au reste du programme. D'ailleurs, `print` elle-même renvoie `None` :

    ```python
    x = print("bonjour")   # affiche : bonjour
    print(x)               # affiche : None
    ```

Le résultat d'un appel est une valeur comme une autre : on peut l'utiliser dans des calculs.

!!! question "Prédire avant d'exécuter"
    Sans lancer le code, prédis ce qui s'affiche, puis vérifie :

    ```python
    a = 5.3
    b = carre(a)
    print(b)
    print(carre(a + b))
    print(carre((6 * b - carre(a)) / (5 + carre(b))))
    ```

    (Attention aux parenthèses : un appel de fonction est une valeur, on peut donc l'imbriquer.)

!!! question "Périmètre"
    1. Écris une fonction qui calcule le périmètre d'un rectangle.
    2. Calcule le périmètre d'un rectangle de dimensions $14 \times 50$.

    ??? warning "Correction"
        ```python
        def perimetre(largeur: float, hauteur: float) -> float:
            """Renvoie le périmètre d'un rectangle de dimensions largeur x hauteur"""
            return 2 * (largeur + hauteur)

        print(perimetre(14, 50))   # 128
        ```

!!! question "XOR"
    Le « ou exclusif » (xor) est vrai quand ses deux entrées sont **différentes** :

    | `c1` | `c2` | `c1 xor c2` |
    | :--: | :--: | :---------: |
    | Vrai | Vrai | Faux |
    | Vrai | Faux | Vrai |
    | Faux | Vrai | Vrai |
    | Faux | Faux | Faux |

    Écris une fonction `xor` qui prend deux booléens et renvoie `True` ou `False` selon les cas. Teste-la dans les quatre cas.

    ??? warning "Correction"
        ```python
        def xor(c1: bool, c2: bool) -> bool:
            """Renvoie le ou exclusif des deux booléens c1 et c2"""
            return c1 != c2
        ```

## 3. Fonctions sans valeur de retour

Une fonction peut ne renvoyer aucune valeur : son rôle est alors d'effectuer un travail (afficher, dessiner...) sans rendre d'information. C'est le cas de `print`.

```python
def saluer(prenom: str) -> None:
    """Affiche une salutation pour prenom"""
    print("Bonjour " + prenom + " !")

saluer("Ada")
a = saluer("Alan")
print(a)      # affiche None
```

Quand une fonction ne renvoie rien, on peut **omettre le `return`**. Et une fonction qui ne renvoie « rien » renvoie tout de même quelque chose : **`None`**, qui signifie « aucune valeur ».

## 4. Fonctions sans paramètre

Une fonction peut n'avoir aucun paramètre (comme `input()`). Il faut alors tout de même écrire les **parenthèses vides** en signature, pour indiquer qu'il s'agit d'une fonction et non d'une variable.

```python
def demander_prenom() -> str:
    """Demande son prénom à l'utilisateur et le renvoie"""
    return input("Ton prénom ? ")
```

## 5. Fonctions à plusieurs paramètres

Une fonction peut avoir autant de paramètres qu'on veut. À l'appel, il faut respecter leur **nombre** et leur **ordre**.

!!! question "Automatismes"
    Écris la signature, la docstring **puis** le code de :

    1. `nb_secondes(heures, minutes, secondes)` : renvoie le nombre total de secondes.
    2. `conversion_euro_dollar(euros)` : convertit des euros en dollars (taux $1€ = 1{,}17\$$). Convertis 12 €.

    ??? warning "Correction"
        ```python
        def nb_secondes(heures: int, minutes: int, secondes: int) -> int:
            """Renvoie le nombre total de secondes"""
            return heures * 3600 + minutes * 60 + secondes

        def conversion_euro_dollar(euros: float) -> float:
            """Convertit un montant en euros vers des dollars"""
            return euros * 1.17
        ```

## 6. Une fonction peut en appeler une autre

La définition d'une fonction peut utiliser une autre fonction, déjà existante ou écrite par toi. C'est ainsi qu'on construit, à partir de briques simples, des fonctions plus puissantes.

```python
def carre(x: float) -> float:
    """Renvoie le carré de x"""
    return x * x

def somme_carres(a: float, b: float) -> float:
    """Renvoie la somme des carrés de a et b"""
    return carre(a) + carre(b)

print(somme_carres(3, 4))   # 25
```

!!! question "Exercice hors ligne : une forêt de sapins (turtle)"
    Le module `turtle` ouvre une fenêtre de dessin : cet exercice est à réaliser dans un éditeur Python (Thonny, IDLE...), pas dans le navigateur.

    La fonction `triangle` ci-dessous dessine un triangle isocèle de base horizontale, de sommet $(x, y)$.

    ```python
    import turtle

    def triangle(tortue: turtle.Turtle, x: int, y: int, cote: int, couleur: str) -> None:
        """Dessine un triangle isocèle de base horizontale, de sommet (x, y)"""
        tortue.penup()
        tortue.goto(x, y)
        tortue.pendown()
        tortue.begin_fill()
        tortue.color('black', couleur)
        tortue.left(210)
        tortue.forward(cote)
        tortue.left(150)
        tortue.forward(cote * 1.732)
        tortue.left(150)
        tortue.forward(cote)
        tortue.left(210)
        tortue.end_fill()
    ```

    1. En **utilisant** `triangle`, écris une fonction `sapin(tortue, x, y)` qui empile quelques triangles pour dessiner un sapin.
    2. Écris une fonction `foret(tortue, n)` qui dessine `n` sapins à des positions choisies aléatoirement.

---

Tu sais maintenant **écrire** une fonction. Reste à s'assurer qu'elle est **correcte** : c'est l'objet de la page [Spécification et tests](specification-tests.md), qui reprend la docstring et introduit les tests automatiques.
