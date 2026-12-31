# Les conditionnelles

!!! question "Prédire la valeur"
    Écris la valeur de l'expression demandée comme Python l'écrirait (`'abc'`, `True`, `2.0`), puis valide. Quand le champ est marqué « affiche », écris plutôt ce que le programme affiche. Si le programme s'arrête sur une erreur, écris `erreur`. Les valeurs changent à chaque essai.

<script type="text/x-silent-teacher" data-titre="Les conditionnelles">
a = {{a:1..9}}
if a > 5:
    a = a * 2
a
---
x = {{x:1..9}}
if x % 2 == 0:
    r = 'pair'
else:
    r = 'impair'
r
---
n = {{n:5..19}}
if n > 10:
    r = 'A'
elif n > 15:
    r = 'B'
else:
    r = 'C'
r
---
a = {{a:1..9}}
a > 3 and a < 7
---
a = {{a:1..9}}
not (a < 5)
---
n = {{n:3..9}}
n != 4 {{op:or|and}} n != 8
</script>
<script src="/javascripts/silent_teacher.js" defer></script>

!!! note "Rappel d'ouverture (5 minutes, cours fermé)"
    Réponds **sans rouvrir** les pages précédentes, en écrivant tes réponses.

    1. Après `a = 3` puis `a = a + 2`, que vaut `a` ? Dans quel ordre la machine fait-elle le calcul et le rangement ?
    2. Écris la **signature typée** d'une fonction `est_majeur` qui prend un âge entier et renvoie un booléen.
    3. Avec $a = 1$ et $b = 0$, que vaut $\overline{a.b}$ ? Que vaut $\bar{a} + \bar{b}$ ?

    ??? success "Correction"
        1. `a` vaut `5`. Le membre de droite est **calculé d'abord** (`3 + 2`), et le résultat est **ensuite** rangé dans la case `a`. Le `=` n'est pas une égalité mathématique.
        2. `def est_majeur(age: int) -> bool:`
        3. $a.b = 0$, donc $\overline{a.b} = 1$. Et $\bar{a} = 0$, $\bar{b} = 1$, donc $\bar{a} + \bar{b} = 1$. Les deux valent $1$, et ce n'est pas un hasard : c'est la loi de De Morgan, que tu as utilisée pour câbler tes portes. Tu vas la retrouver dans les conditions de ce chapitre.

## Pourquoi ? Décider.

Jusqu'ici, nos programmes exécutent les instructions **les unes après les autres**, toujours dans le même ordre. Mais un programme doit souvent **choisir** ce qu'il fait selon la situation : afficher « majeur » ou « mineur » selon l'âge, accepter ou refuser un mot de passe, calculer un tarif selon le client.

Une **conditionnelle** donne au programme ce **pouvoir de décision**. On la représente souvent par un **diagramme d'activité** : les losanges sont les questions que l'on se pose, les rectangles les actions à réaliser.

```mermaid
flowchart TD
    A((Début)) --> B["Lire age et promo (o/n)"]
    B --> C{"age < 0 ?"}
    C -- Vrai --> X["Afficher: Age invalide"] --> Z(("Fin"))
    C -- Faux --> D{"age < 12 ?"}
    D -- Vrai --> T1["tarif = 5"] --> F{"Promo ?"}
    D -- Faux --> E{"age < 18 ?"}
    E -- Vrai --> T2["tarif = 7"] --> F
    E -- Faux --> G{"age >= 65 ?"}
    G -- Vrai --> T3["tarif = 6"] --> F
    G -- Faux --> T4["tarif = 10"] --> F
    F -- Vrai --> R1["tarif = tarif - 2"] --> O["Afficher tarif"]
    F -- Faux --> R2["tarif inchangé"] --> O
    O --> Z
```

*(Combien aurais-tu payé dans ce cinéma ? Tu coderas ce diagramme en exercice.)*

## SI ... ALORS : une seule branche

!!! danger "Conditionnelle à une branche"
    **SI** (il fait beau) **ALORS** (je mets mes lunettes de soleil).

    « Il fait beau » est la **condition**. « Je mets mes lunettes » est le bloc d'**instructions** exécuté seulement si la condition est vraie.

    En Python :
    ```python
    if condition:
        instructions
    ```

    Le bloc d'instructions doit être **indenté** (touche tabulation).

```python
age = 20
if age >= 18:
    print("Vous êtes majeur.")
    print("Bienvenue.")
print("Fin du programme.")
```

!!! question "Prédis avant d'exécuter"
    Sans lancer le code, écris ce qui s'affiche **dans les deux cas** : avec `age = 20`, puis avec `age = 15`. Combien de lignes chaque fois ?

    ??? success "Correction"
        Avec `age = 20`, trois lignes : « Vous êtes majeur. », « Bienvenue. », « Fin du programme. » Python évalue `20 >= 18`, qui vaut `True`, **entre dans le bloc indenté** et exécute ses deux lignes, puis continue avec la ligne non indentée.

        Avec `age = 15`, une seule ligne : « Fin du programme. » La condition `15 >= 18` vaut `False`, Python **saute tout le bloc indenté** et reprend juste après.

        Ce qui décide de tout, ce n'est pas le `if` mais l'**indentation** : elle seule dit ce qui est sauté et ce qui ne l'est pas.

!!! danger "L'indentation définit le bloc"
    Ce sont les **espaces en début de ligne** qui disent ce qui est « à l'intérieur » du `if`. Une ligne réalignée à gauche n'en fait plus partie.

## SI ... ALORS ... SINON : deux branches

!!! danger "Conditionnelle à deux branches"
    **SI** (il fait beau) **ALORS** (je mets mes lunettes) **SINON** (je prends mon parapluie).

    ```python
    if condition:
        instructions_si_vrai
    else:
        instructions_si_faux
    ```

```python
age = int(input("Votre âge ? "))
if age >= 18:
    print("Vous êtes majeur !")
else:
    print("Vous êtes mineur !")
print("Au revoir !")
```

Exactement **un** des deux blocs s'exécute, jamais les deux, jamais aucun.

### Les opérateurs de comparaison

Une condition se construit avec des comparaisons :

| Opérateur | Signification |
| :--: | --- |
| `==` | égal à |
| `!=` | différent de |
| `<`  | strictement inférieur à |
| `>`  | strictement supérieur à |
| `<=` | inférieur ou égal à |
| `>=` | supérieur ou égal à |

!!! danger "Piège : `==` n'est pas `=`"
    - `=` est l'**affectation** : `age = 18` range 18 dans `age`.
    - `==` est le **test d'égalité** : `age == 18` vaut `True` ou `False`.

    Dans une condition, on **teste**, donc on écrit `==`. C'est une source de bugs très fréquente chez les débutants.

!!! info "Où écrire tes exercices"
    Toutes les fonctions de cette page vont dans `python/conditionnelles.py`, et leurs tests dans `python/conditionnelles_test.py`, comme dans [Spécification et tests](../prog-bases/specification-tests.md). Lance `uv run pytest` après chaque fonction.

    Une fonction **calcule et renvoie** : elle ne contient ni `input` ni `print`. Ce qui demande quelque chose à l'utilisateur, ou lui affiche une réponse, va dans un **programme** : un fichier à part, qui importe la fonction.

    ```python
    from conditionnelles import peut_entrer
    ```

    Ce partage n'est pas qu'une affaire de rangement. Si `conditionnelles.py` contenait un `input`, `pytest` s'arrêterait sur une erreur en important le fichier, et ne jouerait aucun test.

!!! question "Exercices (deux branches)"
    Pour chaque fonction : la docstring, les tests, puis le code.

    1. **Parc.** Il faut mesurer au moins 1,30 m pour entrer. Écris `peut_entrer(taille: int) -> bool`, la taille étant en cm. Puis écris le programme `parc.py`, qui demande la taille et affiche « Accès autorisé » ou « Accès refusé ».
    2. **Plus grand.** Écris `plus_grand(a: int, b: int) -> int`, qui renvoie le plus grand des deux entiers.
    3. **Valeur absolue.** Écris `valeur_absolue(x: float) -> float`, sans utiliser `abs`.
    4. **Mot de passe.** Le mot de passe est `"azerty"`. Écris `mot_de_passe_correct(mdp: str) -> bool`. Puis écris le programme `mot_de_passe.py`, qui demande le mot de passe et indique si l'accès est autorisé.

    ??? warning "Correction"
        Dans `conditionnelles.py` :

        ```python
        def peut_entrer(taille: int) -> bool:
            """Renvoie True si la taille, en cm, vaut au moins 130, False sinon."""
            return taille >= 130


        def plus_grand(a: int, b: int) -> int:
            """Renvoie le plus grand des deux entiers a et b."""
            if a > b:
                return a
            else:
                return b


        def valeur_absolue(x: float) -> float:
            """Renvoie la valeur absolue de x."""
            if x < 0:
                return -x
            else:
                return x


        def mot_de_passe_correct(mdp: str) -> bool:
            """Renvoie True si mdp est le mot de passe "azerty", False sinon."""
            return mdp == "azerty"
        ```

        Dans `conditionnelles_test.py` :

        ```python
        from conditionnelles import peut_entrer, plus_grand, valeur_absolue, mot_de_passe_correct


        def test_peut_entrer() -> None:
            assert peut_entrer(150) == True
            assert peut_entrer(129) == False
            assert peut_entrer(130) == True


        def test_plus_grand() -> None:
            assert plus_grand(3, 8) == 8
            assert plus_grand(8, 3) == 8
            assert plus_grand(5, 5) == 5
            assert plus_grand(-2, -7) == -2


        def test_valeur_absolue() -> None:
            assert valeur_absolue(4.5) == 4.5
            assert valeur_absolue(-4.5) == 4.5
            assert valeur_absolue(0) == 0


        def test_mot_de_passe_correct() -> None:
            assert mot_de_passe_correct("azerty") == True
            assert mot_de_passe_correct("Azerty") == False
            assert mot_de_passe_correct("") == False
        ```

        `parc.py` :

        ```python
        from conditionnelles import peut_entrer

        taille = int(input("Ta taille en cm ? "))
        if peut_entrer(taille):
            print("Accès autorisé")
        else:
            print("Accès refusé")
        ```

        `mot_de_passe.py` :

        ```python
        from conditionnelles import mot_de_passe_correct

        mdp = input("Mot de passe : ")
        if mot_de_passe_correct(mdp):
            print("Accès autorisé")
        else:
            print("Accès refusé")
        ```

        `peut_entrer` et `mot_de_passe_correct` n'ont pas de `if` : `taille >= 130` vaut déjà `True` ou `False`, et la fonction le renvoie tel quel. Le `if` est dans le programme, qui choisit quoi afficher. La section suivante revient sur ce point.

## Une condition est un booléen

Une comparaison comme `7 > 4` est une **opération**, au même titre que `+` ou `*`, sauf qu'elle ne renvoie pas un nombre mais un **booléen** : `True` ou `False` (le type booléen est présenté dans [Les booléens](../Numération/booleens.md), du nom du logicien George Boole).

```python
a = 7 > 4
print(a)         # True
print(type(a))   # <class 'bool'>
```

!!! hint "Une condition est un calcul"
    Une condition est en réalité **un calcul qui renvoie un booléen**. Quand tu te demandes s'il fait beau, ton cerveau *calcule* vrai ou faux à partir de ce que voient tes yeux.

On peut donc stocker une condition dans une variable, puis l'utiliser :

```python
majeur = age >= 18
if majeur:
    print("Vous êtes majeur.")
```

!!! tip "Écrire `if majeur`, pas `if majeur == True`"
    Si `majeur` vaut `True`, alors `majeur == True` vaut aussi `True`. S'il vaut `False`, `majeur == True` vaut `False`. Tester `majeur` ou `majeur == True` revient donc au même. On écrit simplement :
    ```python
    if majeur:        # et non : if majeur == True
    ```

!!! tip "Renvoyer la condition, pas `True` ou `False`"
    ```python
    # Correct, mais lourd
    if n > 0:
        return True
    else:
        return False

    # La même chose, écrite directement
    return n > 0
    ```
    `n > 0` vaut déjà `True` ou `False` : on le renvoie tel quel.

!!! question "Exercice : type et valeur"
    On exécute ces lignes dans l'ordre. Donne le **type** et la **valeur** de chaque variable.
    ```python
    a = 18
    b = (a > 7)
    c = (a == 6)
    e = a > 7
    a = 6.0
    f = (a == 6)
    ```

    ??? warning "Correction"
        `a` : int, 18. `b` : bool, True. `c` : bool, False. `e` : bool, True. Puis `a` devient float, 6.0. `f` : bool, True (car `6.0 == 6`).

## SINON SI : plusieurs branches (`elif`)

Pour plus de deux cas, on enchaîne avec `elif` (contraction de « else if »).

```python
if note >= 16:
    print("Très bien")
elif note >= 10:
    print("Admis")
else:
    print("Ajourné")
```

!!! abstract "Python s'arrête au premier vrai"
    Python teste les conditions **dans l'ordre**. **Dès qu'une est vraie**, il exécute son bloc et **ignore toutes les suivantes**. Évaluer la condition d'un `elif` signifie donc que **toutes les précédentes étaient fausses**. Le `else` final ne sert que si aucune n'a été vraie.

!!! danger "L'ordre des `elif` compte"
    Avec `note = 15` :
    ```python
    if note >= 10:
        mention = "passable"
    elif note >= 12:
        mention = "assez bien"
    elif note >= 14:
        mention = "bien"
    ```
    Résultat : `"passable"` ! Car `15 >= 10` est vrai en premier, et Python s'arrête là. Il faut tester **du cas le plus exigeant au moins exigeant**.

!!! question "Exercices (`elif`)"
    1. **Mention au bac.** Écris `mention(moyenne: float) -> str`, qui renvoie la mention : `[0 ; 8)` Recalé, `[8 ; 10)` Rattrapage, `[10 ; 12)` Sans mention, `[12 ; 14)` Assez bien, `[14 ; 16)` Bien, `[16 ; 18)` Très bien, `[18 ; 20]` Félicitations. Précondition : la moyenne est entre 0 et 20. Vérifie-la par un `assert` avec un message.
    2. **Année bissextile.** Une année est bissextile si elle est multiple de 4 mais pas de 100, **ou** multiple de 400. Écris `est_bissextile(annee: int) -> bool` avec des `elif`, et teste 2021, 2020, 1900 et 2000.
    3. **IMC.** Écris `imc(poids: float, taille: float) -> float`, qui renvoie l'indice de masse corporelle (formule sur [Wikipédia](https://fr.wikipedia.org/wiki/Indice_de_masse_corporelle)). Écris ensuite `interpretation_imc(valeur: float) -> str`, qui renvoie l'interprétation donnée par Wikipédia : en dessous de 16,5 « dénutrition », puis « maigreur » jusqu'à 18,5, « poids normal » jusqu'à 25, « surpoids » jusqu'à 30, « obésité modérée » jusqu'à 35, « obésité sévère » jusqu'à 40, et au-delà « obésité morbide ou massive ». Enfin, écris le programme `imc_programme.py`, qui demande le poids et la taille, affiche l'IMC et son interprétation, puis une réserve claire : cette information ne doit pas servir à un autodiagnostic, il faut préférer l'avis d'un médecin.

    ??? tip "Indice léger (IMC)"
        Deux fonctions et un programme, qui ne font pas la même chose. Les fonctions **calculent et renvoient**, elles n'affichent rien et ne demandent rien. Tout ce qui est saisie et affichage se passe dans le programme.

    ??? tip "Indice plus précis (IMC)"
        `imc` renvoie `poids / (taille * taille)`, avec la taille en mètres. `interpretation_imc` enchaîne des `elif` du plus petit seuil au plus grand. Le programme appelle `imc`, range le résultat dans une variable, puis le donne à `interpretation_imc`. Si tu as mis un `print` dans une fonction, relis le piège `return` contre `print`.

    ??? warning "Correction"
        Dans `conditionnelles.py` :

        ```python
        def mention(moyenne: float) -> str:
            """Renvoie la mention au bac correspondant à moyenne.

            Précondition : moyenne est entre 0 et 20.
            """
            assert moyenne >= 0 and moyenne <= 20, "la moyenne doit être entre 0 et 20"
            if moyenne >= 18:
                return "Félicitations"
            elif moyenne >= 16:
                return "Très bien"
            elif moyenne >= 14:
                return "Bien"
            elif moyenne >= 12:
                return "Assez bien"
            elif moyenne >= 10:
                return "Sans mention"
            elif moyenne >= 8:
                return "Rattrapage"
            else:
                return "Recalé"


        def est_bissextile(annee: int) -> bool:
            """Renvoie True si annee est bissextile, False sinon."""
            if annee % 400 == 0:
                return True
            elif annee % 100 == 0:
                return False
            elif annee % 4 == 0:
                return True
            else:
                return False


        def imc(poids: float, taille: float) -> float:
            """Renvoie l'indice de masse corporelle, le poids en kg et la taille en m.

            Précondition : taille est strictement positive.
            """
            assert taille > 0, "la taille doit être strictement positive"
            return poids / (taille * taille)


        def interpretation_imc(valeur: float) -> str:
            """Renvoie l'interprétation de l'IMC valeur, d'après le tableau de Wikipédia."""
            if valeur < 16.5:
                return "dénutrition"
            elif valeur < 18.5:
                return "maigreur"
            elif valeur < 25:
                return "poids normal"
            elif valeur < 30:
                return "surpoids"
            elif valeur < 35:
                return "obésité modérée"
            elif valeur < 40:
                return "obésité sévère"
            else:
                return "obésité morbide ou massive"
        ```

        Dans `conditionnelles_test.py` :

        ```python
        from conditionnelles import mention, est_bissextile, imc, interpretation_imc


        def test_mention() -> None:
            assert mention(7.9) == "Recalé"
            assert mention(8) == "Rattrapage"
            assert mention(10) == "Sans mention"
            assert mention(13.5) == "Assez bien"
            assert mention(14) == "Bien"
            assert mention(17) == "Très bien"
            assert mention(20) == "Félicitations"


        def test_est_bissextile() -> None:
            assert est_bissextile(2021) == False
            assert est_bissextile(2020) == True
            assert est_bissextile(1900) == False
            assert est_bissextile(2000) == True


        def test_imc() -> None:
            assert imc(80, 2) == 20
            assert imc(45, 1.5) == 20


        def test_interpretation_imc() -> None:
            assert interpretation_imc(16) == "dénutrition"
            assert interpretation_imc(18.5) == "poids normal"
            assert interpretation_imc(24.9) == "poids normal"
            assert interpretation_imc(25) == "surpoids"
            assert interpretation_imc(42) == "obésité morbide ou massive"
        ```

        `imc_programme.py` :

        ```python
        from conditionnelles import imc, interpretation_imc

        poids = float(input("Ton poids en kg ? "))
        taille = float(input("Ta taille en m ? "))
        valeur = imc(poids, taille)
        print("Ton IMC vaut", valeur, ":", interpretation_imc(valeur))
        print("Cette information ne remplace pas l'avis d'un médecin, et ne doit pas servir à un autodiagnostic.")
        ```

        Chaque branche de `est_bissextile` renvoie `True` ou `False`. Tu la réécriras en une seule expression dans les exercices booléens, et les mêmes tests vérifieront que rien n'a changé.

## Combiner les conditions : `and`, `or`, `not`

On combine des booléens avec `and` (et), `or` (ou, inclusif) et `not` (non). Les tables de vérité sont dans [Logique booléenne](../logique/logique.md). Ce sont de vraies opérations : elles prennent des booléens et renvoient un booléen.

Cela permet souvent de **remplacer des conditions imbriquées** par une seule, plus claire.

!!! example "Le tarif réduit : de l'imbriqué au booléen"
    Au cinéma, on a droit au tarif réduit si on a moins de 18 ans, ou si on est étudiant.

    Version imbriquée, lourde :
    ```python
    if moins_de_18:
        print("Tarif réduit")
    else:
        if etudiant:
            print("Tarif réduit")
        else:
            print("Plein tarif")
    ```

    Version `elif`, un peu mieux :
    ```python
    if moins_de_18:
        print("Tarif réduit")
    elif etudiant:
        print("Tarif réduit")
    else:
        print("Plein tarif")
    ```

    Version booléenne, la plus claire :
    ```python
    if moins_de_18 or etudiant:
        print("Tarif réduit")
    else:
        print("Plein tarif")
    ```

!!! tip "Tester un encadrement"
    Pour vérifier qu'un nombre `n` est entre 4 et 8 inclus, il faut qu'il soit `>= 4` **et** `<= 8` :
    ```python
    if n >= 4 and n <= 8:
        ...
    ```

!!! question "Prédis avant d'exécuter : l'ordre des termes"
    Avec `x = 0`, que fait chacune de ces deux lignes ? Python affiche-t-il `True`, `False`, ou s'arrête-t-il sur une erreur ?

    ```python
    print(x != 0 and 10 / x > 1)
    print(10 / x > 1 and x != 0)
    ```

    ??? success "Correction"
        La première affiche `False`. `x != 0` est faux, donc le `and` est déjà faux, et Python **n'évalue pas** `10 / x`. C'est l'évaluation séquentielle, vue dans [Les booléens](../Numération/booleens.md#le-caractere-sequentiel-des-operateurs).

        La seconde s'arrête sur `ZeroDivisionError`. Python évalue d'abord `10 / x`, et la division par zéro arrive avant tout test.

        Pour un `x` non nul, les deux lignes affichent la même chose. Pour `x = 0`, l'une répond et l'autre plante : l'ordre des termes d'un `and` ou d'un `or` compte. C'est le même mécanisme que pour les `elif` : Python s'arrête dès que le résultat est connu.

### Nier une condition : les lois de De Morgan

Tu as démontré les lois de De Morgan dans [Logique booléenne](../logique/logique.md), et tu t'en es servi pour câbler des portes. Elles servent aussi ici. Le cas le plus fréquent est la **négation d'une condition composée**, et c'est aussi celui où l'on se trompe le plus.

Reprends l'encadrement ci-dessus. Comment écrire « `n` n'est **pas** entre 4 et 8 » ?

```python
# Correct, mais lourd
if not (n >= 4 and n <= 8):
    print("hors de l'intervalle")

# Le même test, écrit directement
if n < 4 or n > 8:
    print("hors de l'intervalle")
```

Le passage de l'un à l'autre suit une règle, et une seule :

!!! abstract "Les lois de De Morgan"
    **Pour nier une condition composée, on inverse l'opérateur et on nie chaque partie.**

    | En Python | En notation booléenne |
    | --- | --- |
    | `not (a and b)` équivaut à `not a or not b` | $\overline{a.b} = \bar{a} + \bar{b}$ |
    | `not (a or b)` équivaut à `not a and not b` | $\overline{a+b} = \bar{a}.\bar{b}$ |

    Le `and` devient `or`, le `or` devient `and`, et chaque morceau est nié. Si tu as un doute, dresse la table de vérité des deux expressions : elles ont la même colonne de résultat. C'est exactement ce que tu faisais en logique.

!!! danger "Piège : le `or` qui est toujours vrai"
    Tu veux tester que `n` n'est ni 4 ni 8. Beaucoup écrivent :

    ```python
    if n != 4 or n != 8:   # TOUJOURS VRAI
    ```

    Prends `n = 4` : `n != 4` est faux, mais `n != 8` est **vrai**, donc le `or` est vrai. Prends `n = 8` : c'est l'inverse, et le `or` est encore vrai. Prends n'importe quel autre nombre : les deux sont vrais. **Cette condition ne peut jamais être fausse.**

    L'erreur vient de la négation. La phrase de départ est « `n` est 4 **ou** 8 », soit `n == 4 or n == 8`. En la niant, De Morgan transforme le `or` en `and` :

    ```python
    if n != 4 and n != 8:   # correct
    ```

    Retiens la forme : **quand tu nies une liste de possibilités, les `or` deviennent des `and`**.

!!! question "Prédis avant d'exécuter"
    Pour chacune de ces conditions, dis si elle est vraie ou fausse quand `age = 20` et `permis = False`, **avant** de l'essayer.

    ```python
    c1 = not (age >= 18 and permis)
    c2 = not age >= 18 or not permis
    c3 = not (age < 18 or permis)
    c4 = age >= 18 and not permis
    ```

    Que remarques-tu en comparant `c1` et `c2` ? Et `c3` et `c4` ?

    ??? success "Correction"
        `age >= 18` est **vrai**, `permis` est **faux**.

        - `c1` : `not (vrai and faux)` = `not faux` = **True**
        - `c2` : `not vrai or not faux` = `faux or vrai` = **True**
        - `c3` : `not (faux or faux)` = `not faux` = **True**
        - `c4` : `vrai and not faux` = `vrai and vrai` = **True**

        `c1` et `c2` sont les deux formes de la même chose, par De Morgan. `c3` et `c4` aussi. Ce ne sont pas quatre conditions, mais **deux conditions écrites chacune de deux façons**. Vérifie-le en changeant les valeurs de `age` et `permis` : les couples resteront toujours d'accord.

!!! tip "Simplifier au lieu d'empiler"
    L'autre usage de l'algèbre booléenne est la **simplification**. Si tu obtiens une condition comme celle-ci :

    ```python
    if etudiant or (etudiant and moins_de_18):
    ```

    elle se réduit à `if etudiant:`. En effet, si `etudiant` est vrai, le premier morceau suffit. S'il est faux, le second l'est aussi, puisqu'il commence par `etudiant`. C'est la règle $x + x.y = x$, que tu as démontrée par le calcul en logique.

    Une condition simplifiée n'est pas seulement plus courte : elle est plus facile à relire, donc plus facile à corriger.

!!! question "Exercices (booléens)"
    1. **Triangle.** Écris `nature_triangle(a: int, b: int, c: int) -> str`. Si les trois longueurs ne peuvent pas former un triangle (chaque côté doit être inférieur à la somme des deux autres), elle renvoie `"pas un triangle"`. Sinon, elle renvoie `"équilatéral"`, `"isocèle"` ou `"scalène"`.
    2. **Cinéma.** Écris `tarif(age: int, promo: bool) -> int`, qui calcule le prix de la place d'après le diagramme d'activité du début de la page. Précondition : l'âge est positif, vérifié par un `assert` avec un message. Puis écris le programme `cinema.py`, qui demande l'âge et le code promo, affiche « Âge invalide » si l'âge est négatif, et le prix sinon.
    3. **Bissextile, version booléenne.** Réécris le corps de `est_bissextile` en un seul `return`, sans `if`. Relance `uv run pytest` : les tests de l'exercice `elif` doivent passer sans que tu en changes une ligne.
    4. **Même signe.** Écris `meme_signe(a: int, b: int) -> bool`, sans `if`. Elle renvoie `True` si `a` et `b` sont tous les deux positifs, ou tous les deux négatifs. En France, `0` est à la fois positif et négatif. `meme_signe(3, 7)`, `meme_signe(-2, -5)` et `meme_signe(0, 4)` valent `True`, `meme_signe(3, -7)` vaut `False`.

    ??? tip "Indice léger (triangle)"
        Il y a **deux décisions successives**, pas une seule : d'abord « est-ce un triangle ? », et seulement ensuite « lequel ? ».

    ??? tip "Indice plus précis (triangle)"
        La première décision est un `if` dont la condition nie trois comparaisons combinées par `and` : si ce n'est pas un triangle, la fonction renvoie tout de suite. Les `elif` qui suivent ne sont atteints que si c'en est un : combien de côtés sont égaux ? Attention à l'ordre, l'équilatéral est le cas **le plus exigeant**.

    ??? tip "Indice léger (cinéma)"
        Suis le diagramme dans l'ordre où il est dessiné : il te donne déjà la structure. Le premier losange, `age < 0`, reste dans le programme, et la fonction commence au losange `age < 12`. Chaque losange est un test, chaque rectangle une affectation.

    ??? tip "Indice plus précis (cinéma)"
        La fonction se lit en deux temps. Un premier bloc `if / elif / else` fixe le prix selon l'âge, du plus exigeant au moins exigeant. Puis, **après** ce bloc et une seule fois, un second `if` applique la promotion, et la fonction renvoie le prix. Ne recopie pas la promotion dans chaque branche.

    ??? warning "Correction"
        Dans `conditionnelles.py` :

        ```python
        def nature_triangle(a: int, b: int, c: int) -> str:
            """Renvoie "pas un triangle", "équilatéral", "isocèle" ou "scalène"."""
            if not (a < b + c and b < a + c and c < a + b):
                return "pas un triangle"
            elif a == b and b == c:
                return "équilatéral"
            elif a == b or b == c or a == c:
                return "isocèle"
            else:
                return "scalène"


        def tarif(age: int, promo: bool) -> int:
            """Renvoie le prix de la place de cinéma, en euros.

            Précondition : age est positif.
            """
            assert age >= 0, "l'âge ne peut pas être négatif"
            if age < 12:
                prix = 5
            elif age < 18:
                prix = 7
            elif age >= 65:
                prix = 6
            else:
                prix = 10
            if promo:
                prix = prix - 2
            return prix


        def est_bissextile(annee: int) -> bool:
            """Renvoie True si annee est bissextile, False sinon."""
            return (annee % 4 == 0 and annee % 100 != 0) or annee % 400 == 0


        def meme_signe(a: int, b: int) -> bool:
            """Renvoie True si a et b sont tous deux positifs, ou tous deux négatifs."""
            return (a >= 0 and b >= 0) or (a <= 0 and b <= 0)
        ```

        Dans `conditionnelles_test.py`, les tests de `est_bissextile` ne changent pas :

        ```python
        from conditionnelles import nature_triangle, tarif, meme_signe


        def test_nature_triangle() -> None:
            assert nature_triangle(1, 2, 5) == "pas un triangle"
            assert nature_triangle(1, 2, 3) == "pas un triangle"
            assert nature_triangle(4, 4, 4) == "équilatéral"
            assert nature_triangle(4, 4, 6) == "isocèle"
            assert nature_triangle(6, 4, 4) == "isocèle"
            assert nature_triangle(3, 4, 5) == "scalène"


        def test_tarif() -> None:
            assert tarif(8, False) == 5
            assert tarif(12, False) == 7
            assert tarif(18, False) == 10
            assert tarif(65, False) == 6
            assert tarif(40, True) == 8
            assert tarif(8, True) == 3


        def test_meme_signe() -> None:
            assert meme_signe(3, 7) == True
            assert meme_signe(-2, -5) == True
            assert meme_signe(3, -7) == False
            assert meme_signe(0, 4) == True
            assert meme_signe(0, -4) == True
        ```

        `cinema.py` :

        ```python
        from conditionnelles import tarif

        age = int(input("Ton âge ? "))
        reponse = input("As-tu un code promo ? (o/n) ")
        if age < 0:
            print("Âge invalide")
        else:
            print("Ta place coûte", tarif(age, reponse == "o"), "euros")
        ```

        Pour `meme_signe`, positif veut dire `>= 0`, et négatif `<= 0`. Avec `>` et `<`, `meme_signe(0, 4)` vaudrait `False`, alors que `0` et `4` sont tous les deux positifs.

!!! question "Projet : une nuit au lycée"
    Tu vas écrire un petit jeu dont le joueur choisit la suite. Chaque choix est un `input`, et chaque embranchement une conditionnelle.

    **L'histoire.** Le joueur a fait une sieste au fond du CDI. Quand il rouvre les yeux, il est 22 h et le lycée est fermé. Sur le bureau, il y a une **lampe de poche** et un **post-it** où quelqu'un a écrit `4815`. Il doit sortir, et trois chemins s'offrent à lui.

    ```mermaid
    flowchart TD
        A((Début)) --> L{"Prendre la lampe ?"}
        L --> S{"Quel chemin ?"}
        S -- "1" --> F["Fenêtre"]
        F --> F1{"lampe ?"}
        F1 -- Vrai --> G1["Gouttière : gagné"]
        F1 -- Faux --> P1["Trop noir : perdu"]
        S -- "2" --> C["Couloir : le gardien"]
        C --> C1{"L'appeler ?"}
        C1 -- Vrai --> G2["Raccompagné : gagné"]
        C1 -- Faux --> P2["Enfermé : perdu"]
        S -- "3" --> D["Salle info : digicode"]
        D --> D1{"lampe et bon code ?"}
        D1 -- Vrai --> G3["Porte ouverte : gagné"]
        D1 -- Faux --> D2{"pas de lampe ?"}
        D2 -- Vrai --> P3["Touches ratées : perdu"]
        D2 -- Faux --> P4["Mauvais code : perdu"]
    ```

    **Ce que tu dois écrire.**

    1. Dans `conditionnelles.py`, les trois fonctions qui renvoient la fin de chaque chemin : `fin_fenetre(lampe: bool) -> str`, `fin_couloir(appel: bool) -> str` et `fin_salle_info(lampe: bool, code: str) -> str`. Chaque fin contient « Gagné » ou « Perdu ».
    2. Leurs tests. `"Gagné" in fin_fenetre(True)` vaut `True` : c'est l'opérateur `in` des [chaînes de caractères](../prog-bases/caracteres.md).
    3. Le programme `nuit.py`. Il affiche le début de l'histoire, demande au joueur s'il prend la lampe (`o` ou `n`), et range la réponse dans un **booléen** `lampe`. Puis il demande le chemin (`1`, `2` ou `3`), et dans chaque branche affiche ce qui arrive, avec une nouvelle question si le schéma en pose une, puis la fin que renvoie la fonction.

    La lampe est choisie au tout début, et elle ne sert que plus tard, sur deux des trois chemins. C'est pour cela qu'on la range dans une variable.

    Tu peux écrire tes propres textes, mais garde les mêmes chemins. Il y a **sept** fins possibles, et les tests les vérifient toutes sans que tu aies à rejouer l'histoire sept fois.

    ??? tip "Indice"
        Le début du programme :
        ```python
        reponse = input("Prends-tu la lampe ? (o/n) ")
        lampe = reponse == "o"
        ```
        `reponse == "o"` est une condition, donc un booléen : `lampe` vaut `True` ou `False`. Plus loin, `fin_fenetre(lampe)` renvoie une chaîne, que le programme affiche avec `print`.

    ??? tip "Indice plus précis"
        `fin_fenetre` et `fin_couloir` sont chacune un `if ... else`. `fin_salle_info` teste dans l'ordre `lampe and code == "4815"`, puis `not lampe`, puis le reste. L'ordre compte : le `elif not lampe` n'est atteint que si le premier test est faux. Dans le programme, la réponse du couloir se transforme en booléen au moment de l'appel : `fin_couloir(choix == "a")`.

    ??? success "Correction"
        Dans `conditionnelles.py` :

        ```python
        def fin_fenetre(lampe: bool) -> str:
            """Renvoie la fin de l'histoire quand le joueur sort par la fenêtre."""
            if lampe:
                return "Ta lampe éclaire une gouttière solide. Tu descends, et te voilà dehors. Gagné !"
            else:
                return "Il fait trop noir pour voir où poser les pieds. Tu passes la nuit sur un pouf. Perdu."


        def fin_couloir(appel: bool) -> str:
            """Renvoie la fin de l'histoire dans le couloir, selon que le joueur appelle le gardien ou non."""
            if appel:
                return "Il sursaute, puis te raccompagne à la sortie en soupirant. Gagné, mais tes parents seront prévenus."
            else:
                return "Tu te caches derrière un casier. Le gardien ferme le couloir à clé en partant. Perdu."


        def fin_salle_info(lampe: bool, code: str) -> str:
            """Renvoie la fin de l'histoire devant le digicode de la salle info."""
            if lampe and code == "4815":
                return "La porte s'ouvre sur la cour. Gagné !"
            elif not lampe:
                return "Dans le noir, tes doigts ratent les touches. L'alarme se déclenche. Perdu."
            else:
                return "Mauvais code. L'alarme se déclenche. Perdu."
        ```

        Dans `conditionnelles_test.py` :

        ```python
        from conditionnelles import fin_fenetre, fin_couloir, fin_salle_info


        def test_fin_fenetre() -> None:
            assert "Gagné" in fin_fenetre(True)
            assert "Perdu" in fin_fenetre(False)


        def test_fin_couloir() -> None:
            assert "Gagné" in fin_couloir(True)
            assert "Perdu" in fin_couloir(False)


        def test_fin_salle_info() -> None:
            assert "Gagné" in fin_salle_info(True, "4815")
            assert "Perdu" in fin_salle_info(False, "4815")
            assert "Perdu" in fin_salle_info(True, "1234")
            assert fin_salle_info(False, "4815") != fin_salle_info(True, "1234")
        ```

        `nuit.py` :

        ```python
        from conditionnelles import fin_fenetre, fin_couloir, fin_salle_info

        print("Tu as fait une sieste au fond du CDI. Quand tu rouvres les yeux, il est 22 h, et le lycée est fermé.")
        print("Les lumières de secours éclairent faiblement la salle.")
        print("Sur le bureau, il y a une lampe de poche, et un post-it où quelqu'un a écrit : 4815.")

        reponse = input("Prends-tu la lampe ? (o/n) ")
        lampe = reponse == "o"

        print("Trois chemins s'offrent à toi : 1. la fenêtre, 2. le couloir, 3. la salle info.")
        sortie = input("Lequel prends-tu ? (1/2/3) ")

        if sortie == "1":
            print("Le CDI est au premier étage.")
            print(fin_fenetre(lampe))
        elif sortie == "2":
            print("Des pas approchent : c'est le gardien qui fait sa ronde.")
            choix = input("L'appelles-tu, ou te caches-tu ? (a/c) ")
            print(fin_couloir(choix == "a"))
        else:
            print("La porte de secours de la salle info donne sur la cour. Elle est fermée par un digicode.")
            code = input("Quel code tapes-tu ? ")
            print(fin_salle_info(lampe, code))
        ```

    **Pour aller plus loin.** Le post-it est sur le bureau, dans la pénombre : fais en sorte que le joueur ne puisse lire le code **que s'il a pris la lampe**. Puis invente un quatrième chemin.

## Point d'étape : où en es-tu vraiment ?

!!! warning "Vérification individuelle (15 minutes, seul, cours fermé)"
    À faire seul, sans aide et sans IA.

    **1. Lire.** Que s'affiche-t-il ?
    ```python
    x = 7
    y = x
    x = x + 3
    if y > 5 and x > 5:
        print("les deux")
    elif y > 5:
        print("y seul")
    else:
        print("aucun")
    print(x, y)
    ```

    **2. Compléter.** Remplis les trous pour que la fonction renvoie `"cher"` si le prix dépasse 100, `"correct"` entre 50 et 100 inclus, et `"bon marché"` en dessous.
    ```python
    def gamme(prix: int) -> str:
        """Renvoie "cher" si prix dépasse 100, "correct" entre 50 et 100 inclus, "bon marché" en dessous."""
        if ...:
            return "cher"
        elif ...:
            return "correct"
        else:
            return "bon marché"
    ```

    **3. Écrire.** Depuis zéro : la docstring, une fonction `test_dans_carre` avec au moins **trois `assert`**, dont un point sur un bord, puis le code de `dans_carre(x: float, y: float) -> bool`. Elle renvoie `True` si le point de coordonnées $(x, y)$ est dans le carré dont les côtés vont de 0 à 10, bords compris.

    ??? success "Correction"
        **1.** `les deux` puis `10 7`. `y = x` a copié la valeur `7` à cet instant, et `x = x + 3` ne l'a pas suivi.

        **2.** `if prix > 100:` puis `elif prix >= 50:`. L'ordre compte : le `elif` n'est atteint que si le premier test est faux, donc il est inutile d'y réécrire `prix <= 100`.

        **3.** Dans `conditionnelles.py` :

        ```python
        def dans_carre(x: float, y: float) -> bool:
            """Renvoie True si le point (x, y) est dans le carré dont les côtés vont de 0 à 10, bords compris."""
            return x >= 0 and x <= 10 and y >= 0 and y <= 10
        ```

        Dans `conditionnelles_test.py` :

        ```python
        from conditionnelles import dans_carre


        def test_dans_carre() -> None:
            assert dans_carre(5, 5) == True
            assert dans_carre(0, 10) == True
            assert dans_carre(-1, 5) == False
            assert dans_carre(5, 11) == False
        ```

        Le point est dans le carré quand **les quatre** comparaisons sont vraies à la fois, d'où les trois `and`, et la fonction renvoie cette condition sans `if`. Le point sur un bord, $(0, 10)$, vérifie que tu as bien écrit `>=` et `<=`.

!!! abstract "Comment lire ton résultat"
    - Tu réussis les trois : passe à la suite.
    - Tu réussis 1 et 2 mais pas 3 : refais des exercices d'écriture courts.
    - Tu rates la 1 : reprends les exercices « Prédis avant d'exécuter » avant tout le reste.

---

Une conditionnelle combinée à une **boucle** permet de filtrer ou de compter (par exemple : compter les 6 sur 1000 lancers de dé). On y viendra juste après, avec [Les boucles](boucle-for.md).
