---
title: "Prédire le mot suivant : le modèle n-gramme"
---

# Prédire le mot suivant

## De quoi il s'agit

Ton téléphone te propose le mot suivant quand tu tapes un message. Un programme
qui écrit du texte fait la même chose, un mot après l'autre. Cette tâche porte un
nom, **prédire le jeton suivant**, et elle tient tout entière dans une question :
vu ce qui précède, qu'est-ce qui vient maintenant ?

Tu vas écrire un programme qui répond à cette question, de bout en bout, en
partant de textes bruts. La méthode que tu emploieras est la plus ancienne et la
plus simple de toutes, **compter** : lire beaucoup de texte, noter ce qui suit
quoi et combien de fois, puis proposer ce qu'on a vu le plus souvent. Un modèle
construit ainsi s'appelle un **modèle n-gramme**.

Les programmes qui écrivent du texte aujourd'hui ne comptent pas, ils procèdent
tout autrement. Mais la tâche qu'ils résolvent est exactement celle-ci, et trois
des questions que tu vas rencontrer sont encore les leurs : comment découper un
texte en jetons, combien de passé garder, et ce qu'un modèle fait d'un début de
phrase qui ne ressemble à rien de ce qu'il a lu.

## Les deux temps, et pourquoi ils commandent tout

Ton programme fera deux choses bien distinctes, et les garder distinctes est ce
qui donne sa forme au projet.

**Construire le modèle.** Un répertoire de textes entre, un modèle sort. Ce
modèle est une structure de données, et il ne contient plus les textes : il ne
garde que le compte de ce qui suit quoi. C'est long à calculer, et on ne le fait
qu'une fois.

**Se servir du modèle.** Le modèle et un début de phrase entrent, un jeton sort.
C'est immédiat, et on le fait des milliers de fois.

Tout le reste découle de ce déséquilibre. Puisqu'on construit une fois et qu'on
interroge souvent, c'est le coût de l'**interrogation** qui décide de la façon de
ranger le modèle, et tu le mesureras toi-même. Et puisque construire est long, on
enregistre le modèle dans un fichier pour ne pas tout recommencer à chaque
lancement.

## Le parcours

Le même mécanisme est écrit deux fois, à deux échelles.

| | partie A | partie B |
|---|---|---|
| un jeton est | une lettre | un mot |
| le début de phrase retenu | la lettre d'avant | les 1, 2, 3 ou 4 mots d'avant |
| le corpus | Candide seul | quatre corpus au choix |
| le modèle fait | quelques dizaines d'entrées | des dizaines de milliers |

La partie A est petite exprès : tu peux afficher le modèle en entier et vérifier
à l'œil qu'il dit vrai. La partie B reprend ton code de la partie A et le
généralise, et le modèle devient alors trop gros pour être lu, donc il faut
l'interroger.

Une même question traverse les deux parties : plus un modèle retient de passé,
mieux il devrait prédire. Tu le vérifieras en mesurant, et tu diras ce que le
modèle perd en chemin.

## Mise en place

Tout va dans le répertoire `python/` de ton dépôt, comme d'habitude. Depuis la
racine du dépôt :

```bash
cd python
curl -O https://mmarchand-nsi.github.io/assets/ngrammes.zip
unzip ngrammes.zip
rm ngrammes.zip
cd ..
```

Tu obtiens un répertoire `python/ngrammes/` qui contient :

| fichier | ce que c'est |
|---|---|
| `fourni.py` | les outils, à utiliser sans les modifier |
| `bigramme.py`, `bigramme_test.py` | partie A, à compléter |
| `ngramme.py`, `ngramme_test.py` | partie B, à compléter |
| `mesure_cout.py` | un programme de mesure, à lancer sans le modifier |
| `corpus/` | quatre répertoires de textes : `candide`, `verne`, `fables`, `descartes` |
| `__init__.py` | déjà là : c'est ce qui fait du répertoire un paquet |

Les fichiers s'importent donc les uns les autres par leur nom complet, par
exemple `from ngrammes.fourni import lire_corpus`. C'est déjà écrit partout, tu
n'as rien à y changer, et c'est aussi comme cela que tu importeras ces fonctions
dans les programmes que tu écriras toi-même.

Tes tests tournent dans VS Code, onglet *Testing*, comme d'habitude. En ligne de
commande, **depuis la racine de ton dépôt** :

```bash
uv run pytest
```

Il y a treize tests, et un seul passe au départ. Les douze autres attendent le
code et les assertions que tu vas écrire.

Les programmes se lancent eux aussi depuis la racine du dépôt :

```bash
uv run python python/ngrammes/mesure_cout.py corpus/verne
```

Tes réponses aux questions de lecture s'écrivent dans un fichier `reponses.md`
que tu crées à côté des autres, une section par question.

!!! info "Ce que fait `fourni.py`"
    `lire_corpus(repertoire)` rend le texte de tous les fichiers d'un
    répertoire. Un chemin comme `"corpus/verne"` est cherché **à côté de
    `fourni.py`**, pas dans le répertoire d'où tu lances la commande : tu
    obtiens donc le même corpus où que tu te places.
    `jetons_caracteres(texte)` et `jetons_mots(texte)` le découpent en
    **jetons**, caractère par caractère ou mot par mot. `tirer_au_sort` et
    `recoller` servent en partie B. Ouvre le fichier et lis les docstrings.
---

# Partie A : prédire la lettre suivante

On commence petit : le jeton est **un caractère**, et le corpus est Candide
seul. Le modèle tiendra en quelques dizaines de lignes, donc tu pourras le lire
en entier.

## Exercice 1 : lire un dictionnaire de dictionnaires

*Obligatoire.*

Tu sais déjà compter les apparitions de chaque jeton d'une liste, et
`compter_jetons`, dans `bigramme.py`, le fait : la valeur associée à une clé y
est un **nombre**.

Pour prédire, il ne suffit pas de savoir combien de fois chaque jeton apparaît,
il faut savoir **lesquels le suivent**. La valeur associée à une clé devient
alors un dictionnaire. Voici celui de `"abracadabra"`, déjà construit.

```python
modele = {
    "a": {"b": 2, "c": 1, "d": 1},
    "b": {"r": 2},
    "r": {"a": 2},
    "c": {"a": 1},
    "d": {"a": 1},
}
```

!!! question "Exercice 1"
    Écris dans `reponses.md` :

    - les valeurs de `len(modele)` et de `len(modele["a"])`
    - la valeur de `modele["b"]["r"]`, et ce que ce nombre dit de
      `"abracadabra"`
    - la somme de tous les comptes du modèle, et son lien avec la longueur de
      `"abracadabra"`
    - ce que fait `modele["z"]`.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? warning "Correction de l'exercice 1"
    - `len(modele)` vaut **5** et `len(modele["a"])` vaut **3**. Le premier
      compte les lettres qui ont une suite, le second les suites différentes de
      `"a"`. Ce ne sont pas les mêmes objets, et c'est tout l'intérêt de
      l'imbrication.
    - `modele["b"]["r"]` vaut **2** : `"b"` est suivi de `"r"` deux fois, et en
      effet `"br"` apparaît deux fois dans `"abracadabra"`.
    - La somme vaut **10**, soit un de moins que les onze lettres du mot. Chaque
      lettre sauf la dernière ouvre un couple, donc il y a toujours un couple de
      moins que de jetons.
    - `modele["z"]` lève `KeyError: 'z'`, puisque `"z"` n'apparaît pas. Retiens-le
      pour l'exercice 3 : prédire après un jeton inconnu ne peut pas se faire en
      allant chercher directement dans le dictionnaire.

## Exercice 2 : compter les suites

*Obligatoire.*

Compter les jetons ne suffit pas à prédire : il faut savoir, **pour chaque
jeton**, lesquels le suivent et combien de fois. La valeur associée à une clé
n'est donc plus un nombre, c'est un dictionnaire.

!!! question "Exercice 2"
    Écris le corps de `construire_bigramme` dans `bigramme.py`, puis complète
    les quatre assertions manquantes de `test_construire_bigramme` et de
    `test_construire_bigramme_sur_un_corpus_minuscule`.

??? tip "Indice 1"
    La structure est celle de `compter_jetons`, avec une case de plus à créer :
    avant de pouvoir incrémenter `modele[contexte][suivant]`, il faut que
    `modele[contexte]` existe, **et** que `modele[contexte][suivant]` existe.

??? tip "Indice 2"
    Tu as besoin de deux jetons à la fois, celui d'indice `i` et celui d'indice
    `i + 1`. Une boucle `for jeton in jetons` ne te donne pas l'indice : utilise
    `for i in range(0, len(jetons) - 1)`, et demande-toi pourquoi `- 1`.

??? question "Avant d'ouvrir la correction de l'exercice 2"
    Qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** code ?
    Écris-le en une phrase dans `reponses.md` avant de lire la correction.

??? warning "Correction de l'exercice 2"
    ```python
    modele: ModeleBigramme = {}
    for i in range(0, len(jetons) - 1):
        contexte = jetons[i]
        suivant = jetons[i + 1]
        if contexte not in modele:
            modele[contexte] = {}
        if suivant not in modele[contexte]:
            modele[contexte][suivant] = 0
        modele[contexte][suivant] = modele[contexte][suivant] + 1
    return modele
    ```

    Le `- 1` évite de lire `jetons[i + 1]` au-delà du dernier jeton. Les
    assertions manquantes : `modele["a"] == {"b": 2, "c": 1, "d": 1}`,
    `len(modele) == 5`, et `construire_bigramme(["a"]) == {}`.

## Exercice 3 : prédire

*Obligatoire.*

!!! question "Exercice 3"
    Écris le corps de `predire` dans `bigramme.py`, puis complète les deux
    assertions manquantes de `test_predire` et de
    `test_predire_departage_les_egalites`.

    Lance ensuite ton programme sur Candide et note dans `reponses.md` ce que
    ton modèle prédit après `"q"`, après `"e"` et après `" "`.

??? tip "Indice"
    Pour trouver le plus fréquent, parcours les jetons et garde celui dont le
    compte est le plus élevé. Pour que les égalités se départagent toujours de
    la même façon, parcours-les dans l'ordre avec `sorted(suites)`.

??? warning "Correction de l'exercice 3"
    ```python
    if contexte not in modele:
        return None
    suites = modele[contexte]
    meilleur = None
    for jeton in sorted(suites):
        if meilleur is None or suites[jeton] > suites[meilleur]:
            meilleur = jeton
    return meilleur
    ```

    Sur Candide : après `"q"` vient `"u"`, après `"e"` vient l'espace, après
    l'espace vient `"d"`. Le modèle compte **43** contextes et **683** couples.
    Le premier résultat est presque une règle de la langue, les deux autres sont
    des régularités du texte.

## Exercice 4 : donner son nom à une fonction

*Obligatoire, court.*

Voici une fonction mal nommée.

```python linenums="1"
def mystere(modele: ModeleBigramme) -> int:
    compte = 0
    for contexte in modele:
        if len(modele[contexte]) == 1:
            compte = compte + 1
    return compte
```

!!! question "Exercice 4"
    Dans `reponses.md` :

    - écris ce que la fonction rend sur le modèle de `"abracadabra"`
    - propose un nom qui dise **ce qu'elle calcule**, pas comment
    - dis ce qu'un résultat proche du nombre total de contextes signifierait
      pour les prédictions du modèle.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? warning "Correction de l'exercice 4"
    Sur `"abracadabra"`, le modèle est
    `{"a": {...3 suites...}, "b": {"r": 2}, "r": {"a": 2}, "c": {"a": 1}, "d": {"a": 1}}` :
    quatre contextes sur cinq n'ont qu'une suite, la fonction rend **4**.

    Un nom acceptable : `nombre_de_contextes_a_suite_unique`. `compter_suites`
    serait faux, `parcourir_modele` dirait comment et non quoi.

    Si presque tous les contextes n'ont qu'une suite, le modèle ne **choisit**
    plus rien : il redonne ce qu'il a lu. Tu mesureras cela en partie B.

---

# Partie B : prédire le mot suivant

Même mécanisme, trois changements : le jeton devient **un mot**, le contexte
peut compter **plusieurs** jetons, et le modèle devient trop gros pour être lu,
donc il faut l'**interroger** et l'enregistrer dans un fichier.

## Exercice 5 : du bigramme au n-gramme

*Obligatoire.*

Avec un contexte de plusieurs jetons, la clé du dictionnaire ne peut plus être
une chaîne. Avant d'écrire, prédis ce que fait ce code.

```python linenums="1"
modele = {}
contexte = ["le", "chat"]
modele[contexte] = {"dort": 1}
```

!!! question "Exercice 5"
    Dans `reponses.md`, écris ce qu'affiche la ligne 3, puis lance et compare.

    Écris ensuite le corps de `construire` et de `predire` dans `ngramme.py`, et
    complète les assertions manquantes des trois premiers tests.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice"
    `construire` reprend ta fonction de la partie A. Deux lignes changent : le
    contexte devient `tuple(jetons[i:i + n - 1])`, et la boucle va jusqu'à
    `len(jetons) - n + 1`. Vérifie sur `n = 2` que tu retrouves la partie A.

??? warning "Correction de l'exercice 5"
    `TypeError: unhashable type: 'list'`. Une clé de dictionnaire doit être
    **non modifiable**, parce que Python la range d'après son contenu : si le
    contenu changeait, la clé ne serait plus là où on l'a mise. Une liste est
    modifiable, un tuple non. `modele[("le", "chat")]` fonctionne.

    ```python
    modele: Modele = {}
    for i in range(0, len(jetons) - n + 1):
        contexte = tuple(jetons[i:i + n - 1])
        suivant = jetons[i + n - 1]
        if contexte not in modele:
            modele[contexte] = {}
        if suivant not in modele[contexte]:
            modele[contexte][suivant] = 0
        modele[contexte][suivant] = modele[contexte][suivant] + 1
    return modele
    ```

    Sur la phrase des tests, le modèle a **6** contextes à l'ordre 2 et **8** à
    l'ordre 3. Monter l'ordre augmente le nombre de contextes, et c'est attendu :
    il y a plus de paires de mots distinctes que de mots distincts.

## Exercice 6 : la même information, rangée autrement

*Obligatoire.*

Un dictionnaire de dictionnaires n'est pas la seule façon de ranger ce modèle.
On peut aussi en faire une **liste de triplets** `(contexte, suivant, compte)`.
La même information, exactement.

!!! question "Exercice 6"
    Écris le corps de `en_couples` et de `suites_par_liste` dans `ngramme.py`,
    et complète les deux assertions manquantes.

    Avant de lancer `mesure_cout.py`, écris dans `reponses.md` combien de
    triplets `suites_par_liste` doit examiner, au pire, pour un modèle qui en
    compte 98 811, et combien `modele[contexte]` en examine.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice"
    `suites_par_liste` ne peut pas savoir où est le contexte cherché : la liste
    n'est pas rangée. Elle doit donc les regarder tous. Un dictionnaire, lui,
    calcule l'emplacement de sa clé.

??? warning "Correction de l'exercice 6"
    Par la liste : **98 811**, tous, puisque rien ne dit où s'arrêter. Par le
    dictionnaire : un seul emplacement, calculé à partir de la clé, quel que
    soit le nombre de couples.

    Mesure sur `corpus/verne`, 50 recherches : **0,000009 s** par le
    dictionnaire, **0,107 s** par la liste, soit un rapport d'environ
    **12 000**. L'ordre de grandeur compte, pas le chiffre exact, qui dépend de
    la machine.

## Exercice 7 : choisir le rangement

*Obligatoire.*

!!! question "Exercice 7"
    Pour chacune de ces quatre tâches, dis dans `reponses.md` lequel des deux
    rangements tu choisis, **et justifie par le coût** : quelle opération
    revient le plus souvent, et ce qu'elle coûte dans chaque rangement.

    1. Prédire la suite de milliers de contextes, l'un après l'autre.
    2. Compter le nombre total de couples du modèle.
    3. Afficher les dix couples les plus fréquents du corpus.
    4. Savoir si le mot `"nemo"` apparaît dans le corpus.

??? warning "Correction de l'exercice 7"
    1. **Dictionnaire.** L'opération fréquente est la recherche par contexte,
       et c'est exactement ce qu'il fait d'un coup.
    2. **Les deux se valent.** Il faut tout parcourir dans les deux cas, donc le
       rangement ne change rien.
    3. **Liste.** Il faut encore tout parcourir, puis trier, et une liste se
       trie. Le dictionnaire n'apporte rien ici, et il faudrait commencer par le
       mettre à plat.
    4. **Dictionnaire**, à l'ordre 2 : les contextes sont les mots du corpus, et
       tester `("nemo",) in modele` ne coûte qu'un emplacement.

    Ce qui se transporte d'une tâche à l'autre n'est pas la réponse, c'est la
    question : **quelle opération est la plus fréquente, et ce qu'elle coûte**.

## Exercice 8 : engendrer, et comparer deux corpus

*Obligatoire.*

!!! question "Exercice 8"
    Écris le corps de `engendrer` dans `ngramme.py`, puis fais-lui produire
    vingt mots à partir de `("il",)`, d'abord sur `corpus/verne`, ensuite sur
    `corpus/fables`.

    Dans `reponses.md`, note les deux textes obtenus et une phrase sur ce qui
    les distingue.

??? tip "Indice"
    Garde les jetons produits dans une liste. À chaque tour, le contexte est
    formé des derniers jetons de cette liste, autant qu'en comptait `debut` :
    `tuple(produits[len(produits) - taille:len(produits)])`.

??? warning "Correction de l'exercice 8"
    ```python
    taille = len(debut)
    produits = list(debut)
    for _ in range(0, combien):
        contexte = tuple(produits[len(produits) - taille:len(produits)])
        if contexte not in modele:
            return recoller(produits, jeton)
        produits.append(tirer_au_sort(modele[contexte]))
    return recoller(produits, jeton)
    ```

    Deux sorties réelles. Verne : « *il semblait refléter de grand nombre de
    revenir en glissa sur un l' autre où n' avait une épaisse rétrécissait l'* ».
    Les fables : « *il sembloit s' en dit il faut qu' il la nue une langue, que
    les deux taureaux et rapporte à* ».

    **Ta sortie ne sera pas celle-ci, et c'est normal** : chaque jeton est tiré
    au sort, donc deux exécutions du même modèle donnent deux textes. Ce qui se
    compare d'un corpus à l'autre est le vocabulaire et le ton, pas le texte
    exact. Dans les deux cas l'enchaînement est correct d'un mot au suivant et
    faux dès qu'on lit une phrase entière : le modèle ne connaît que le mot
    précédent.

## Exercice 9 : jusqu'où monter n

*Obligatoire.*

!!! question "Exercice 9"
    Sur `corpus/verne` découpé en mots, construis le modèle pour n = 2, 3, 4 et
    5, et pour chacun calcule le pourcentage de contextes qui n'ont **qu'une
    seule suite**, avec la fonction de l'exercice 4.

    Dans `reponses.md` : les quatre pourcentages, puis une phrase qui dit ce
    qu'il reste du modèle quand ce pourcentage approche 100.

??? warning "Correction de l'exercice 9"
    49,7 % à n = 2, puis **76,0 %**, **89,6 %** et **95,9 %**.

    À n = 5, dix-neuf contextes sur vingt n'ont qu'une suite possible : le
    modèle ne choisit plus, il restitue le texte qu'il a lu. Fais-le engendrer à
    partir de `("le", "capitaine", "nemo", "me")` et compare avec le roman.
    C'est la limite du procédé : plus on lui demande de tenir compte du passé,
    moins il invente, jusqu'à ne plus faire que recopier.

---

## Pour aller plus loin

*Bonus, à ne faire qu'une fois le reste terminé.*

!!! question "Bonus"
    Les modèles de langue qui écrivent du texte aujourd'hui ne découpent ni en
    lettres ni en mots. Installe `tiktoken`, découpe une phrase avec
    `cl100k_base`, et note dans `reponses.md` ce que tu observes sur
    `"anticonstitutionnellement"`.

    ```bash
    uv run --with tiktoken python
    ```

    ```python
    import tiktoken
    enc = tiktoken.get_encoding("cl100k_base")
    ids = enc.encode("Le capitaine Nemo refermait la porte.")
    for i in ids:
        print(repr(enc.decode([i])))
    ```

??? warning "Correction du bonus"
    La phrase donne onze jetons, dont `'Le'`, `' capit'`, `'aine'`, `' N'`,
    `'emo'`. Un jeton n'est donc ni une lettre ni un mot : c'est un **morceau**
    de mot, et l'espace qui précède en fait partie.
    `"anticonstitutionnellement"` se découpe en cinq morceaux,
    `'ant'`, `'icon'`, `'stitution'`, `'nel'`, `'lement'`, qui ne sont pas des
    syllabes. Le découpage vient des textes sur lesquels le modèle a été
    entraîné, pas d'une règle de la langue.

---

## Les textes du corpus

Les cinq textes viennent de [Project Gutenberg](https://www.gutenberg.org/) :
*Candide* de Voltaire, le *Discours de la méthode* de Descartes, les *Fables* de
La Fontaine, *Vingt mille lieues sous les mers* et *Le Tour du monde en
quatre-vingts jours* de Jules Verne. Ils sont dans le domaine public, leurs
auteurs étant morts entre 1650 et 1905. Seul l'habillage du site a été retiré, et
le texte des auteurs n'est pas touché.
