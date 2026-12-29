---
title: "Cinq scrutins, cinq vainqueurs"
---

# Cinq scrutins, cinq vainqueurs

## De quoi il s'agit

Dix mille électeurs, cinq candidats. Chaque électeur a classé les cinq
candidats du premier au dernier, et son bulletin est une ligne d'un fichier.
Personne ne change d'avis, personne ne se trompe, et aucun dépouillement ne
tombe sur une égalité. On ne traite donc jamais les cas d'égalité. Ne cherche
pas, il n'y en a pas.

Tu vas programmer **cinq façons de dépouiller ces mêmes bulletins**. Elles sont
toutes employées quelque part dans le monde, et elles paraissent toutes
raisonnables. Tu obtiendras **cinq vainqueurs différents**.

Ce n'est pas un bogue, et ce n'est pas un jeu de données truqué pour l'occasion.
C'est le résultat central d'un domaine des mathématiques et de l'économie, la
**théorie du choix social**, et tu vas le produire toi-même plutôt que le lire.

Ensuite tu programmeras une sixième méthode, plus récente, qui ne demande pas
un classement mais une appréciation par candidat, et tu diras ce qu'elle change.

## Ce que tu vas écrire

| | partie A | partie B |
|---|---|---|
| un bulletin dit | un **classement** des cinq candidats | une **mention** par candidat |
| les préférences sont | strictes, pas d'ex aequo | non strictes, les ex aequo sont permis |
| ce que tu écris | cinq scrutins et leurs outils | le jugement majoritaire |
| fonctions à compléter | 15 | 4 |

Entre les deux, une section sur le **coût** : tes cinq scrutins ne lisent pas le
même nombre de bulletins, et l'écart ne se devine pas.

## Mise en place

Tout va dans le répertoire `python/` de ton dépôt, comme d'habitude. Depuis la
racine du dépôt :

```bash
cd python
curl -O https://mmarchand-nsi.github.io/assets/choix-social.zip
unzip choix-social.zip
rm choix-social.zip
cd ..
```

Tu obtiens un répertoire `python/choix_social/` qui contient :

| fichier | ce que c'est |
|---|---|
| `fourni.py` | les outils, à utiliser sans les modifier |
| `scrutins.py`, `scrutins_test.py` | partie A, à compléter |
| `jugement.py`, `jugement_test.py` | partie B, à compléter |
| `resultats.py` | lance un scrutin sur les vrais bulletins, à ne pas modifier |
| `mesure_cout.py` | un programme de mesure, à lancer sans le modifier |
| `graphique.py` | un dessin, pour le bonus |
| `data/` | `votes.csv` et `jugement.csv`, les deux fois 10 000 bulletins |
| `__init__.py` | déjà là : c'est ce qui fait du répertoire un paquet |

Les fichiers s'importent donc les uns les autres par leur nom complet, par
exemple `from choix_social.fourni import candidats`. C'est déjà écrit partout,
tu n'as rien à y changer.

Tes tests tournent dans VS Code, onglet *Testing*, comme d'habitude. En ligne de
commande, **depuis la racine de ton dépôt** :

```bash
uv run pytest
```

Il y a vingt-quatre tests, et **aucun ne passe au départ** : chacun attend soit du
code, soit une assertion que tu dois écrire.

Pour voir un scrutin tourner sur les vrais bulletins, toujours depuis la racine
du dépôt :

```bash
uv run python python/choix_social/resultats.py 1tour
```

Les autres noms acceptés sont `2tours`, `elimination`, `points`, `condorcet`,
`profils`, `tous`, `mentions` et `jugement`. Chacun n'appelle que les fonctions
de son exercice : tu peux lancer celui que tu viens d'écrire sans attendre
d'avoir écrit les autres.

Tes réponses aux questions de lecture s'écrivent dans un fichier `reponses.md`
que tu crées à côté des autres, une section par question.

!!! info "Ce que fait `fourni.py`"
    `charger_votes()` et `charger_jugement()` rendent la liste des 10 000
    bulletins de chaque fichier, déjà convertis en entiers.
    `candidats(bulletins)` rend la liste des cinq noms. `MENTIONS` est le tuple
    des sept mentions de la partie B, rangées de la meilleure à la pire. Ouvre
    le fichier et lis les docstrings.

---

# Partie A : les préférences strictes

Un bulletin de la partie A associe à chaque candidat **son rang**, de 1 pour le
préféré à 5 pour le dernier.

## Exercice 1 : lire un bulletin

*Obligatoire.*

Voici le premier bulletin du fichier.

```python linenums="1"
bulletin = {"Shaneze": 5, "Sachiko": 2, "Oscar": 1, "Piotr": 4, "Rydian": 3}
```

!!! question "Exercice 1"
    Écris dans `reponses.md` :

    - le candidat que cet électeur préfère, et celui qu'il met en dernier
    - la valeur de `bulletin["Piotr"]`, et ce que ce nombre veut dire
    - combien d'entrées du dictionnaire il faut regarder pour trouver le
      préféré, et combien pour connaître le rang de Piotr
    - une phrase sur ce que le dictionnaire fait gagner ici, et sur ce qu'il ne
      fait pas gagner.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? warning "Correction de l'exercice 1"
    Oscar est préféré, il a le rang 1. Shaneze est en dernier, rang 5.

    `bulletin["Piotr"]` vaut **4** : Piotr est le quatrième choix de cet
    électeur.

    Pour le rang de Piotr, **une seule** entrée : on donne la clé, le
    dictionnaire va directement à la bonne case. Pour le préféré, il faut les
    regarder **toutes les cinq**, parce qu'on ne connaît pas la clé, on cherche
    celle dont la **valeur** vaut 1.

    C'est la distinction qui compte dans tout ce projet : un dictionnaire rend
    la recherche **par clé** immédiate, et ne change rien à la recherche **par
    valeur**. Le même bulletin rangé autrement, en liste des candidats du
    premier au dernier, dirait l'inverse : le préféré serait à l'indice 0, et
    le rang de Piotr demanderait un parcours.

## Exercice 2 : le candidat préféré, et les voix

*Obligatoire.*

!!! question "Exercice 2"
    Écris le corps de `prefere` et de `compter_voix` dans `scrutins.py`, puis
    complète les assertions manquantes de `test_compter_voix` et de
    `test_compter_voix_donne_zero_a_qui_personne_ne_met_en_tete`.

??? tip "Indice"
    `prefere` cherche le candidat dont le rang est le plus petit. `min` sait
    faire cela si on lui dit sur quoi comparer :
    `min(bulletin, key=lambda nom: bulletin[nom])`. Si cette écriture ne te dit
    rien, relis [Compléments sur le tri, min et max](../../terminale/langages/complements_python.md).

??? tip "Indice sur le second test"
    `compter_voix` doit donner une entrée à **tous** les candidats, même à
    celui que personne ne met en tête. Si tu pars d'un dictionnaire vide et que
    tu ajoutes au fil des bulletins, ce candidat n'apparaîtra jamais, et le
    scrutin par élimination de l'exercice 7 plantera sans que tu saches
    pourquoi. Pars de `candidats(bulletins)`.

??? warning "Correction de l'exercice 2"
    ```python
    def prefere(bulletin: Bulletin) -> str:
        return min(bulletin, key=lambda nom: bulletin[nom])


    def compter_voix(bulletins: Bulletins) -> Scores:
        voix: Scores = {nom: 0 for nom in candidats(bulletins)}
        for bulletin in bulletins:
            tete = prefere(bulletin)
            voix[tete] = voix[tete] + 1
        return voix
    ```

    Les assertions : `compter_voix(NEUF) == {"A": 4, "B": 3, "C": 2}` et
    `compter_voix(groupe(5, ["A", "B"])) == {"A": 5, "B": 0}`.

## Exercice 3 : classer, et le scrutin à un tour

*Obligatoire.*

Le premier scrutin est celui que tu connais le mieux : **chacun nomme un seul
candidat, celui qui en a le plus gagne**. C'est le scrutin des élections
législatives britanniques, et celui du premier tour chez nous.

!!! question "Exercice 3"
    Écris le corps de `classer` et de `scrutin_1tour`, puis complète
    l'assertion manquante de `test_classer`.

    Lance ensuite, depuis la racine du dépôt,
    `uv run python python/choix_social/resultats.py 1tour`, et note le
    vainqueur dans `reponses.md`.

??? tip "Indice"
    `sorted` trie du plus petit au plus grand, et `reverse=True` renverse cet
    ordre. La clé dit sur quoi comparer, et tu l'as déjà écrite à l'exercice 2 :
    ici c'est le score qu'on compare, pas le rang.

??? info "Ce que tu dois obtenir"
    ```text
    Voix au premier tour :
      Shaneze      3273
      Sachiko      2182
      Oscar        1818
      Piotr        1636
      Rydian       1091

    Scrutin à 1 tour      : Shaneze
    ```

??? warning "Correction de l'exercice 3"
    ```python
    def classer(scores: Scores) -> list[str]:
        return sorted(scores, key=lambda nom: scores[nom], reverse=True)


    def scrutin_1tour(bulletins: Bulletins) -> str:
        return classer(compter_voix(bulletins))[0]
    ```

    L'assertion : `classer({"A": 1, "C": 9, "B": 5}) == ["C", "B", "A"]`.

## Exercice 4 : retirer des candidats d'un bulletin

*Obligatoire.*

Les trois scrutins suivants font tous la même chose : ils **reprennent les mêmes
bulletins en n'y gardant qu'une partie des candidats**. Deux fonctions suffisent.

!!! question "Exercice 4"
    Écris le corps de `avec_candidats` et de `sans_candidat`, puis complète les
    assertions manquantes de `test_avec_candidats_et_sans_candidat` et de
    `test_avec_candidats_ne_modifie_pas_le_bulletin_recu`.

??? tip "Indice"
    Les deux renvoient un **nouveau** dictionnaire, elles ne vident pas celui
    qu'on leur donne. Une compréhension de dictionnaire avec un `if` fait les
    deux en une ligne chacune.

??? question "Avant d'ouvrir la correction de l'exercice 4"
    Ton `sans_candidat` passe-t-il le second test ? En une phrase dans
    `reponses.md` : qu'est-ce que l'indice t'a appris sur ce que ta version
    faisait du bulletin qu'on lui donne ?

??? warning "Correction de l'exercice 4"
    ```python
    def avec_candidats(bulletin: Bulletin, gardes: list[str]) -> Bulletin:
        return {nom: rang for nom, rang in bulletin.items() if nom in gardes}


    def sans_candidat(bulletin: Bulletin, retire: str) -> Bulletin:
        return {nom: rang for nom, rang in bulletin.items() if nom != retire}
    ```

    Les assertions : `sans_candidat(bulletin, "A") == {"B": 2, "C": 3}` et
    `bulletin == {"A": 1, "B": 2, "C": 3}` après les deux appels.

    Une version destructive s'écrirait `del bulletin[retire]`. Elle marcherait,
    une fois. Au tour suivant du scrutin par élimination, les bulletins
    d'origine auraient déjà perdu un candidat, et tu ne pourrais plus jamais
    relancer un autre scrutin sur eux. Les cinq scrutins de ce projet partagent
    la **même** liste de bulletins.

## Exercice 5 : le scrutin à deux tours

*Obligatoire.*

C'est le scrutin de l'élection présidentielle française. Le premier tour garde
les **deux premiers**, le second tour les oppose.

!!! question "Exercice 5"
    Avant d'écrire : d'après les voix de l'exercice 3, qui sont les deux
    finalistes, et lequel des deux gagnera, d'après toi ? Écris ta prédiction
    dans `reponses.md`.

    Écris ensuite le corps de `scrutin_2tours` et complète l'assertion de
    `test_scrutin_2tours`.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice"
    Tu as déjà tout. Les deux finalistes sont les deux premiers du classement,
    donc `classer(compter_voix(bulletins))[0:2]`. Le second tour est un
    `scrutin_1tour` sur des bulletins réduits à ces deux-là.

??? info "Ce que tu dois obtenir"
    ```text
    Finalistes            : Shaneze et Sachiko
    Scrutin à 2 tours     : Sachiko
    ```

??? warning "Correction de l'exercice 5"
    ```python
    def scrutin_2tours(bulletins: Bulletins) -> str:
        finalistes = classer(compter_voix(bulletins))[0:2]
        second_tour = [avec_candidats(bulletin, finalistes)
                       for bulletin in bulletins]
        return scrutin_1tour(second_tour)
    ```

    L'assertion : `scrutin_2tours(NEUF) == "B"`.

    Shaneze arrive en tête du premier tour avec 3273 voix, et perd le second
    6727 contre 3273. Les 6727 autres électeurs ne se sont pas ralliés à
    Sachiko : ils avaient tous déjà Shaneze **en dernier** sur leur bulletin.

## Exercice 6 : le scrutin par élimination

*Obligatoire.*

Au lieu de garder les deux premiers d'un coup, on retire le dernier et on
recommence. À chaque tour, les voix de l'éliminé vont au candidat suivant sur
son bulletin. C'est le *vote alternatif* employé en Australie et en Irlande.

!!! question "Exercice 6"
    Avant tout : déroule l'élimination **à la main** sur les neuf bulletins de
    `NEUF` (quatre `A > B > C`, trois `B > C > A`, deux `C > B > A`). Écris
    dans `reponses.md`, pour chaque tour, les voix de chacun et qui part.

    Prédis ensuite le vainqueur sur les vrais bulletins, puis écris le corps de
    `scrutin_elimination` et complète l'assertion de `test_scrutin_elimination`.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice 1"
    Tant que `len(restants[0]) > 1`, il reste plus d'un candidat. Le dernier du
    classement est `classement[len(classement) - 1]`.

??? tip "Indice 2"
    Tu ne touches jamais aux bulletins d'origine : à chaque tour tu construis
    une **nouvelle** liste de bulletins, avec `sans_candidat`. La variable qui
    porte cette liste change de valeur à chaque tour.

??? question "Avant d'ouvrir la correction de l'exercice 6"
    Qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** code ?
    Écris-le en une phrase dans `reponses.md` avant de lire la correction.

??? info "Ce que tu dois obtenir"
    ```text
      en lice : 5, éliminé : Rydian
      en lice : 4, éliminé : Piotr
      en lice : 3, éliminé : Sachiko
      en lice : 2, éliminé : Shaneze

    Scrutin par élimination : Oscar
    ```

??? warning "Correction de l'exercice 6"
    ```python
    def scrutin_elimination(bulletins: Bulletins) -> str:
        restants = bulletins
        while len(restants[0]) > 1:
            classement = classer(compter_voix(restants))
            elimine = classement[len(classement) - 1]
            restants = [sans_candidat(bulletin, elimine)
                        for bulletin in restants]
        return prefere(restants[0])
    ```

    L'assertion : `scrutin_elimination(NEUF) == "B"`.

    Sur `NEUF`, deux tours suffisent. Premier tour, les voix sont `A` 4, `B` 3,
    `C` 2 : **`C` part**, et ses deux bulletins donnent leur voix à `B`, qui
    était leur deuxième choix. Second tour, les voix sont `A` 4 et `B` 5 :
    **`A` part**. Il ne reste que `B`. Remarque que `B` n'a jamais été premier
    au départ, et gagne.

    Regarde l'ordre des éliminations. **Rydian part le premier**, et c'est lui
    qui gagnera à l'exercice 9. Un candidat que peu d'électeurs placent en tête
    peut être celui que presque personne ne rejette : le scrutin par
    élimination ne le voit jamais, parce qu'il ne regarde que les premières
    places.

## Exercice 7 : le scrutin par points

*Obligatoire.*

Celui-ci lit le bulletin **en entier**. Dans un bulletin de cinq candidats, le
dernier reçoit 1 point, l'avant-dernier 2, et le préféré 5. On additionne. C'est
la **méthode de Borda**, proposée en 1770.

!!! question "Exercice 7"
    Prédis le vainqueur dans `reponses.md`, puis écris le corps de
    `compter_points` et de `scrutin_points`, et complète l'assertion de
    `test_compter_points`.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice"
    Un candidat de rang $r$ parmi $n$ reçoit $n + 1 - r$ points. Vérifie sur
    les bords : le rang 1 doit donner $n$ points, le rang $n$ doit en donner 1.

??? info "Ce que tu dois obtenir"
    ```text
    Points :
      Piotr       34727
      Rydian      34364
      Oscar       29454
      Sachiko     28363
      Shaneze     23092

    Scrutin par points    : Piotr
    ```

??? warning "Correction de l'exercice 7"
    ```python
    def compter_points(bulletins: Bulletins) -> Scores:
        noms = candidats(bulletins)
        n = len(noms)
        points: Scores = {nom: 0 for nom in noms}
        for bulletin in bulletins:
            for nom, rang in bulletin.items():
                points[nom] = points[nom] + n + 1 - rang
        return points


    def scrutin_points(bulletins: Bulletins) -> str:
        return classer(compter_points(bulletins))[0]
    ```

    L'assertion : `compter_points(NEUF) == {"A": 17, "B": 21, "C": 16}`.

    Shaneze, vainqueur du premier scrutin, est **dernière** ici. Elle est la
    seule méthode à lire les cinq rangs de chaque bulletin, et Shaneze est en
    dernière position sur 6727 d'entre eux.

## Exercice 8 : la méthode de Condorcet

*Obligatoire.*

Pour chaque **paire** de candidats, on compte combien d'électeurs préfèrent l'un
à l'autre. Celui qui gagne tous ses duels est le **vainqueur de Condorcet**.
L'idée date de 1785.

Il n'en existe pas toujours : les duels peuvent former un cycle, A bat B, B bat
C et C bat A. C'est le **paradoxe de Condorcet**, et le test
`test_scrutin_condorcet_sans_vainqueur` porte exactement sur ce cas.

!!! question "Exercice 8"
    Prédis le vainqueur dans `reponses.md`, puis écris le corps de `duel` et de
    `scrutin_condorcet`, et complète les assertions manquantes de `test_duel`
    et de `test_scrutin_condorcet_sans_vainqueur`.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice 1"
    `duel` n'est rien d'autre qu'un `scrutin_1tour` sur des bulletins réduits à
    deux candidats. Tu l'écris en deux lignes avec ce que tu as déjà.

??? tip "Indice 2"
    Pour prendre chaque paire une seule fois, deux boucles imbriquées sur les
    **indices**, la seconde partant d'un cran plus loin que la première :
    `for i in range(0, len(noms))` puis `for j in range(i + 1, len(noms))`.

??? question "Avant d'ouvrir la correction de l'exercice 8"
    Qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** code ?
    Écris-le en une phrase dans `reponses.md` avant de lire la correction.

??? info "Ce que tu dois obtenir"
    ```text
      Shaneze    contre Sachiko    -> Sachiko
      Shaneze    contre Oscar      -> Oscar
      Shaneze    contre Piotr      -> Piotr
      Shaneze    contre Rydian     -> Rydian
      Sachiko    contre Oscar      -> Oscar
      Sachiko    contre Piotr      -> Piotr
      Sachiko    contre Rydian     -> Rydian
      Oscar      contre Piotr      -> Piotr
      Oscar      contre Rydian     -> Rydian
      Piotr      contre Rydian     -> Rydian

    Vainqueur de Condorcet : Rydian
    ```

??? warning "Correction de l'exercice 8"
    ```python
    def duel(premier: str, second: str, bulletins: Bulletins) -> str:
        face_a_face = [avec_candidats(bulletin, [premier, second])
                       for bulletin in bulletins]
        return scrutin_1tour(face_a_face)


    def scrutin_condorcet(bulletins: Bulletins) -> str | None:
        noms = candidats(bulletins)
        victoires: Scores = {nom: 0 for nom in noms}
        for i in range(0, len(noms)):
            for j in range(i + 1, len(noms)):
                vainqueur = duel(noms[i], noms[j], bulletins)
                victoires[vainqueur] = victoires[vainqueur] + 1
        for nom in noms:
            if victoires[nom] == len(noms) - 1:
                return nom
        return None
    ```

    Les assertions : `duel("A", "C", NEUF) == "C"`, `duel("B", "C", NEUF) == "B"`,
    et `scrutin_condorcet(CYCLE) is None`.

    Lis le tableau des dix duels de haut en bas : Rydian gagne ses quatre
    duels, Piotr trois, Oscar deux, Sachiko un, Shaneze aucun. **C'est
    exactement l'ordre inverse du classement du premier tour.** Le candidat que
    le plus d'électeurs mettent en tête est aussi celui que tous les autres
    battent en face-à-face.

## Exercice 9 : les cinq vainqueurs

*Obligatoire, court.*

!!! question "Exercice 9"
    Lance `uv run python python/choix_social/resultats.py tous` et recopie le
    résultat dans `reponses.md`. Puis réponds en quelques lignes :

    - combien de candidats sur cinq ont gagné au moins un scrutin
    - ce qu'il faudrait changer pour que Shaneze gagne, et ce qu'il faudrait
      changer pour que Rydian gagne
    - si, en voyant ces cinq résultats, tu peux dire lequel est le « vrai »
      vainqueur, et pourquoi.

??? info "Ce que tu dois obtenir"
    ```text
    1 tour        : Shaneze
    2 tours       : Sachiko
    élimination   : Oscar
    points        : Piotr
    Condorcet     : Rydian
    ```

??? warning "Correction de l'exercice 9"
    **Les cinq.** Chaque candidat gagne une méthode et une seule.

    Pour que Shaneze gagne, il n'y a rien à changer dans les bulletins : il
    suffit de choisir le scrutin à un tour. Pour que Rydian gagne, il suffit de
    choisir Condorcet. **Les bulletins sont les mêmes dans les cinq cas**, et
    personne n'a menti. Ce qui décide du vainqueur, c'est la règle de
    dépouillement, choisie avant le vote par ceux qui écrivent la loi.

    Et non, tu ne peux pas désigner le « vrai » vainqueur, parce qu'il n'y a pas
    de fait caché derrière les bulletins qu'une méthode trouverait mieux qu'une
    autre. Chacune applique une idée défendable de ce que veut dire « le choix
    du groupe », et ces idées ne sont pas compatibles entre elles. Ce n'est pas
    un défaut de ces cinq méthodes en particulier : la section
    [D'où ça vient](#dou-ca-vient) en dit plus.

---

# Le coût

Tes cinq fonctions rendent toutes un nom en moins d'une seconde, et tu pourrais
croire qu'elles se valent. Elles ne lisent pas du tout le même nombre de
bulletins.

## Exercice 10 : compter avant de mesurer

*Obligatoire.*

!!! question "Exercice 10"
    Sans rien lancer, écris dans `reponses.md`, pour $B$ bulletins et $C$
    candidats :

    - combien de bulletins `scrutin_1tour` lit en tout
    - combien de duels `scrutin_condorcet` calcule, et combien de bulletins il
      lit en tout
    - les deux nombres pour $B = 10\,000$ et $C = 5$
    - les deux nombres pour $C = 12$, le nombre de candidats du premier tour de
      l'élection présidentielle française de 2022, à $B$ inchangé.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice"
    Un duel oppose deux candidats pris parmi $C$, et l'ordre des deux noms ne
    compte pas. Compte-les à la main sur trois candidats, puis sur quatre, et
    cherche la formule.

??? warning "Correction de l'exercice 10"
    `scrutin_1tour` lit **$B$** bulletins, une fois chacun.

    `scrutin_condorcet` calcule $\frac{C(C-1)}{2}$ duels, et chaque duel relit
    **tous** les bulletins : $\frac{C(C-1)}{2} \times B$ en tout.

    À $B = 10\,000$ et $C = 5$ : **10 000** d'un côté, 10 duels et **100 000**
    de l'autre. À $C = 12$ : toujours 10 000 d'un côté, 66 duels et
    **660 000** de l'autre.

    Retiens la forme plutôt que les nombres. Le coût du premier tour est
    proportionnel au nombre de bulletins. Celui de Condorcet l'est aussi, mais
    il est en plus proportionnel au **carré** du nombre de candidats : doubler
    les candidats quadruple le travail, alors que doubler les électeurs ne fait
    que le doubler.

## Exercice 11 : la même information, rangée autrement

*Obligatoire.*

Dix mille bulletins, cinq candidats, et chaque bulletin est un classement des
cinq. Il n'y a que 120 classements possibles de cinq candidats.

!!! question "Exercice 11"
    Avant d'écrire, deux réponses dans `reponses.md` :

    - combien de bulletins **distincts** penses-tu trouver parmi les dix mille
    - tu vas ranger chaque profil avec son nombre d'électeurs : dans **quelle
      structure**, et qu'est-ce qui sert de **clé** ? Justifie par l'opération
      que `profils` répète dix mille fois.

    Écris ensuite le corps de `ordre`, de `profils` et de `duel_sur_profils`,
    et complète l'assertion de `test_profils`. Lance `resultats.py profils`,
    puis `mesure_cout.py`, et note les deux durées et leur rapport.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice 1"
    Une liste ne peut pas être une clé de dictionnaire, parce qu'elle peut
    changer après avoir été rangée. `ordre` rend donc les candidats du bulletin
    triés par leur rang, sous une forme qui, elle, ne peut plus changer.

??? tip "Indice 2"
    Dans `duel_sur_profils`, tu n'as plus un dictionnaire qui donne le rang,
    mais un tuple où les candidats sont dans l'ordre. Pour savoir lequel des
    deux vient en premier, `profil.index(premier) < profil.index(second)`.
    Chaque profil apporte alors non pas une voix, mais son **nombre
    d'électeurs**.

??? question "Avant d'ouvrir la correction de l'exercice 11"
    Qu'est-ce que l'indice t'a appris sur ce qui n'allait pas dans **ton** code ?
    Écris-le en une phrase dans `reponses.md` avant de lire la correction.

??? info "Ce que tu dois obtenir"
    ```text
    Bulletins distincts : 6

       3273  Shaneze > Piotr > Rydian > Oscar > Sachiko
       2182  Sachiko > Rydian > Piotr > Oscar > Shaneze
       1818  Oscar > Sachiko > Rydian > Piotr > Shaneze
       1636  Piotr > Oscar > Rydian > Sachiko > Shaneze
        727  Rydian > Sachiko > Piotr > Oscar > Shaneze
        364  Rydian > Oscar > Piotr > Sachiko > Shaneze
    ```

    ```text
    bulletins          : 10000
    profils distincts  : 6
    duels à calculer   : 10

    bulletins lus en tout, par les bulletins : 100000
    profils lus en tout, par les profils     : 60
    ```

    Les deux durées qui suivent dépendent de ta machine et ne seront pas les
    miennes. C'est leur **rapport** qu'il faut regarder, et il se compte en
    milliers.

??? warning "Correction de l'exercice 11"
    ```python
    def ordre(bulletin: Bulletin) -> tuple[str, ...]:
        return tuple(sorted(bulletin, key=lambda nom: bulletin[nom]))


    def profils(bulletins: Bulletins) -> Profils:
        comptes: Profils = {}
        for bulletin in bulletins:
            cle = ordre(bulletin)
            if cle not in comptes:
                comptes[cle] = 0
            comptes[cle] = comptes[cle] + 1
        return comptes


    def duel_sur_profils(premier: str, second: str, comptes: Profils) -> str:
        voix: Scores = {premier: 0, second: 0}
        for profil, combien in comptes.items():
            if profil.index(premier) < profil.index(second):
                voix[premier] = voix[premier] + combien
            else:
                voix[second] = voix[second] + combien
        return classer(voix)[0]
    ```

    L'assertion : `profils(NEUF) == {("A", "B", "C"): 4, ("B", "C", "A"): 3, ("C", "B", "A"): 2}`.

    **Un dictionnaire, dont la clé est le profil et la valeur le nombre
    d'électeurs.** L'opération que `profils` répète dix mille fois est « ce
    profil, je l'ai déjà vu ou non ? », et c'est une recherche **par clé** :
    immédiate dans un dictionnaire, un parcours dans une liste de couples. La
    clé doit donc être un **tuple**, une liste ne pouvant pas servir de clé.

    **Six.** Dix mille électeurs, et six opinions. Les dix duels passent de
    100 000 bulletins lus à 60 profils lus, et la mesure donne un rapport de
    l'ordre de **1500**. Ce nombre dépend de la machine, l'ordre de grandeur
    non.

    Remarque ce que le nouveau rangement **perd** : dans un bulletin, le rang
    d'un candidat se lit d'un coup, et dans un profil il faut le chercher avec
    `index`. Chaque profil coûte donc plus cher qu'un bulletin. Il y en a
    simplement 1667 fois moins, et c'est ce qui décide.

    C'est la question à se poser devant deux rangements possibles de la même
    information : non pas lequel est le plus joli, mais **quelle opération
    revient le plus souvent, et ce qu'elle coûte dans chacun**.

---

# Partie B : le jugement majoritaire

Les cinq scrutins de la partie A partent tous de la même chose, un **classement
strict** : il faut décider si l'on préfère le septième candidat au huitième,
même quand on ne connaît ni l'un ni l'autre, et on n'a aucun moyen de dire qu'on
les trouve tous les deux très bons, ou tous les deux inacceptables.

Le **jugement majoritaire** demande autre chose. Il a été proposé en 2007 par
deux chercheurs du CNRS, Michel Balinski et Rida Laraki.

![Michel Balinski et Rida Laraki](balinski-laraki.png)

## Comment on vote

L'électeur attribue une **mention** à **chaque** candidat, indépendamment des
autres. Il y en a sept :

| 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|
| Excellent | Très bien | Bien | Assez bien | Passable | Insuffisant | À rejeter |

Sur le papier, cela donne une ligne par candidat et une croix par ligne :

![Un bulletin de jugement majoritaire : une ligne par candidat, une colonne par mention, une croix à cocher par ligne](bulletin-jugement-majoritaire.png)

Les mentions y sont imprimées de la pire à la meilleure, dans l'autre sens que
le tableau ci-dessus. Ce qui compte est la mention reçue, pas sa place sur le
papier.

Rien n'empêche de donner la même mention à deux candidats. Le fichier
`data/jugement.csv` porte ce vote-là, sur la **même population** de 10 000
électeurs et les mêmes cinq candidats. Son premier bulletin est :

```python linenums="1"
bulletin = {"Shaneze": 6, "Sachiko": 1, "Oscar": 1, "Piotr": 4, "Rydian": 3}
```

Cet électeur trouve Sachiko et Oscar également excellents, et la partie A
l'obligeait à les classer quand même.

## Comment on calcule le vainqueur

Pour chaque candidat, on range ses dix mille mentions de la meilleure à la pire
et on regarde celle du **bulletin du milieu**. C'est sa **mention majoritaire**.
Le vainqueur est celui dont la mention majoritaire est la meilleure.

Autrement dit : on cumule les mentions depuis « Excellent », et la mention
majoritaire est celle où le cumul atteint la moitié des bulletins.

![Les mentions reçues par un candidat, rangées de la pire à la meilleure, avec une flèche qui désigne le bulletin du milieu et la mention « Bien »](mention-majoritaire.png)

## Exercice 12 : compter les mentions

*Obligatoire.*

!!! question "Exercice 12"
    Écris le corps de `compter_mentions` dans `jugement.py`, puis complète les
    assertions de `test_compter_mentions_rend_toujours_sept_nombres`.

    Lance `uv run python python/choix_social/resultats.py mentions` et recopie
    le tableau dans `reponses.md`.

??? tip "Indice"
    La liste rendue a toujours **sept** cases, même si une mention n'a reçu
    aucun bulletin. Pars de `[0] * len(MENTIONS)`. La mention codée par
    l'entier `m` se range à l'indice `m - 1`.

??? info "Ce que tu dois obtenir"
    ```text
                    Shaneze   Sachiko     Oscar     Piotr    Rydian
    Excellent          1144       914       719       732       530
    Très bien          1058      1039       888      1003       757
    Bien               1105      1127       983      1327      1096
    Assez bien           91       580       593       987      1026
    Passable            321       740       943      1280      1492
    Insuffisant        1092      1403      1687      1731      2039
    À rejeter          5189      4197      4187      2940      3060
    ```

??? warning "Correction de l'exercice 12"
    ```python
    def compter_mentions(candidat: str, bulletins: Bulletins) -> list[int]:
        comptes = [0] * len(MENTIONS)
        for bulletin in bulletins:
            mention = bulletin[candidat]
            comptes[mention - 1] = comptes[mention - 1] + 1
        return comptes
    ```

    Les assertions : `len(comptes) == 7` et `sum(comptes) == len(CINQ)`.

    Lis la dernière ligne du tableau. **5189 électeurs sur 10 000 rejettent
    Shaneze**, qui gagne le scrutin à un tour et va au second tour du scrutin à
    deux tours. Ce nombre n'existait nulle part dans la partie A : un
    classement ne dit jamais qu'on juge un candidat inacceptable, seulement
    qu'on le préfère à un autre.

## Exercice 13 : la mention majoritaire

*Obligatoire.*

!!! question "Exercice 13"
    Écris le corps de `mention_majoritaire`, puis complète les assertions de
    `test_mention_majoritaire`.

    Vérifie ensuite à la main, sur la colonne de Shaneze du tableau de
    l'exercice 12, que ta fonction dit vrai : écris dans `reponses.md` les
    cumuls successifs et la mention où le cumul atteint 5000.

??? tip "Indice"
    Un seul parcours suffit. Tu cumules les comptes depuis l'indice 0, et dès
    que le cumul atteint la moitié des bulletins, tu renvoies `MENTIONS[i]`.

??? warning "Correction de l'exercice 13"
    ```python
    def mention_majoritaire(candidat: str, bulletins: Bulletins) -> str:
        comptes = compter_mentions(candidat, bulletins)
        moitie = len(bulletins) / 2
        cumul = 0
        for i in range(0, len(MENTIONS)):
            cumul = cumul + comptes[i]
            if cumul >= moitie:
                return MENTIONS[i]
        raise ValueError("aucun bulletin pour ce candidat")
    ```

    Les assertions : `mention_majoritaire("Ada", CINQ) == "Très bien"` et
    `mention_majoritaire("Bo", CINQ) == "Assez bien"`.

    Pour Shaneze, les cumuls sont 1144, 2202, 3307, 3398, 3719, 4811, puis
    10 000. Les six premières mentions réunies ne font que **4811** bulletins,
    donc le bulletin du milieu tombe dans la septième : sa mention majoritaire
    est **À rejeter**.

## Exercice 14 : le vainqueur du jugement majoritaire

*Obligatoire.*

!!! question "Exercice 14"
    Prédis le vainqueur à partir du tableau de l'exercice 12, et écris ta
    prédiction dans `reponses.md`.

    Écris ensuite le corps de `mentions_majoritaires` et de
    `vainqueur_jugement`, et complète l'assertion de
    `test_mentions_majoritaires`.

    **Ne lance pas le programme tant que tu n'as pas écrit ta réponse.**

??? tip "Indice"
    `MENTIONS` est rangé de la meilleure à la pire, donc la meilleure mention
    est celle dont l'**indice** est le plus petit. `MENTIONS.index(mention)`
    rend cet indice, et `min` avec une clé fait le reste.

??? info "Ce que tu dois obtenir"
    ```text
      Shaneze    À rejeter
      Sachiko    Insuffisant
      Oscar      Insuffisant
      Piotr      Passable
      Rydian     Insuffisant

    Jugement majoritaire : Piotr
    ```

??? warning "Correction de l'exercice 14"
    ```python
    def mentions_majoritaires(bulletins: Bulletins) -> dict[str, str]:
        return {nom: mention_majoritaire(nom, bulletins)
                for nom in candidats(bulletins)}


    def vainqueur_jugement(bulletins: Bulletins) -> str:
        majoritaires = mentions_majoritaires(bulletins)
        return min(majoritaires,
                   key=lambda nom: MENTIONS.index(majoritaires[nom]))
    ```

    L'assertion :
    `mentions_majoritaires(CINQ) == {"Ada": "Très bien", "Bo": "Assez bien"}`.

    Piotr est le seul à atteindre « Passable », les trois autres restent à
    « Insuffisant » et Shaneze à « À rejeter ». Le vainqueur est donc seul en
    tête, comme partout ailleurs dans cette activité.

## Exercice 15 : confronter les deux parties

*Obligatoire.*

!!! question "Exercice 15"
    Dans `reponses.md` :

    - construis le tableau des **six** méthodes et de leur vainqueur
    - le jugement majoritaire désigne-t-il le vainqueur de Condorcet ?
    - Shaneze gagne le scrutin à un tour. Qu'est-ce que la partie B dit d'elle
      que la partie A ne pouvait pas dire ?
    - une phrase pour dire ce que le jugement majoritaire demande de plus à
      l'électeur, et ce que ce surplus d'information permet.

??? warning "Correction de l'exercice 15"
    | méthode | vainqueur |
    |---|---|
    | 1 tour | Shaneze |
    | 2 tours | Sachiko |
    | élimination | Oscar |
    | points | Piotr |
    | Condorcet | Rydian |
    | jugement majoritaire | Piotr |

    **Non.** Le vainqueur de Condorcet est Rydian, celui du jugement
    majoritaire est Piotr. Le jugement majoritaire ne garantit donc pas de
    désigner le candidat qui bat tous les autres en face-à-face, et ce jeu de
    bulletins le montre.

    De Shaneze, la partie A dit seulement qu'elle est la plus souvent première
    et la plus souvent dernière. La partie B dit en plus **combien** d'électeurs
    la jugent inacceptable, 5189 sur 10 000, information qu'aucun classement ne
    porte : classer quelqu'un dernier sur cinq ne dit pas si on le trouve
    acceptable.

    Le jugement majoritaire demande à l'électeur une appréciation sur
    **chaque** candidat, donc davantage de travail et une échelle de mentions
    que tout le monde doit comprendre de la même façon. En échange, il recueille
    une intensité, et non plus seulement un ordre.

---

# Pour aller plus loin

## Bonus 1 : mentir paie-t-il ?

*Bonus, à ne faire qu'une fois le reste terminé.*

Dans le scrutin à deux tours, Sachiko l'emporte. Regarde le groupe des 1636
électeurs dont le bulletin est `Piotr > Oscar > Rydian > Sachiko > Shaneze` :
ils voient arriver leur **quatrième** choix.

!!! question "Bonus 1"
    Écris un programme qui construit une **nouvelle** liste de bulletins, où
    ces 1636 électeurs placent Rydian en tête, les autres candidats gardant
    leur ordre relatif. Les 8364 autres bulletins ne changent pas.

    Relance `scrutin_2tours` sur cette nouvelle liste. Dans `reponses.md` :
    le nouveau vainqueur, et si ces 1636 électeurs ont eu intérêt à mentir.

??? tip "Indice"
    Tu peux repérer ce groupe avec `ordre(bulletin)`, qui rend justement le
    tuple des candidats dans l'ordre. Ne modifie jamais un bulletin existant,
    construis-en un nouveau.

??? warning "Correction du bonus 1"
    Le nouveau vainqueur est **Rydian**.

    Au premier tour, Piotr tombe à 0 voix et Rydian monte à 2727, ce qui le
    place devant Sachiko et ses 2182 voix. Les finalistes deviennent Shaneze et
    Rydian, et Rydian l'emporte 6727 contre 3273.

    Ces 1636 électeurs ont donc **intérêt à mentir** : en renonçant à leur
    favori, ils font élire leur troisième choix au lieu de leur quatrième. Tu
    viens de produire un cas de ce qu'on appelle le **vote utile**, et ce n'est
    pas un accident du scrutin à deux tours : voir la section suivante.

## Bonus 2 : le tableau des mentions en image

*Bonus.*

```bash
uv run --with matplotlib python python/choix_social/graphique.py
```

Le script écrit `mentions.png` dans `python/choix_social/`, à côté de lui.
Chaque barre est un candidat, et empile ses sept mentions, la meilleure en bas.
La ligne rouge marque la moitié des bulletins.

!!! question "Bonus 2"
    Dans `reponses.md` : explique comment on **lit la mention majoritaire d'un
    candidat sur ce dessin**, sans calcul. Puis dis ce que la barre de Shaneze
    montre d'un coup d'œil.

??? info "Ce que tu dois obtenir"
    ![Diagramme en barres empilées des sept mentions pour les cinq candidats, avec une ligne rouge à la moitié des bulletins](mentions-attendu.png)

??? warning "Correction du bonus 2"
    La mention majoritaire d'un candidat est **la couleur que la ligne rouge
    traverse** dans sa barre : la ligne est à la moitié des bulletins, et la
    mention majoritaire est celle qui contient le bulletin du milieu.

    La barre de Shaneze est la plus polarisée des cinq : c'est elle qui a le
    plus de « Excellent », et c'est elle qui a, de loin, le plus de « À
    rejeter ». La ligne rouge tombe dans le rose, qui occupe plus de la moitié
    de la barre.

---

# D'où ça vient

Ce que tu as produit aux exercices 9 et 15 n'est pas une curiosité de ce jeu de
bulletins. C'est un résultat démontré, et il y en a deux.

![Kenneth Arrow](kenneth-arrow.png)

**Kenneth Arrow, 1950.** Dès qu'il y a au moins trois candidats, aucune méthode
fondée sur des **classements** ne peut satisfaire en même temps ces trois
exigences, pourtant modestes :

- si tous les électeurs préfèrent A à B, alors le résultat classe A devant B,
- la place relative de A et B dans le résultat ne dépend que de la façon dont
  les électeurs classent A par rapport à B,
- aucun électeur ne décide à lui seul du résultat.

Le théorème ne dit pas que telle méthode est mauvaise, il dit qu'**aucune ne
peut exister** qui tienne les trois à la fois.

**Allan Gibbard, 1973.** Dès qu'il y a au moins trois résultats possibles,
toute méthode de vote non dictatoriale est **manipulable** : il existe des
situations où un électeur obtient un meilleur résultat en mentant. C'est ce que
tu as construit au bonus 1, et ce théorème interdit d'espérer une méthode qui
en serait exempte. La question utile n'est donc pas « quelle méthode est
inattaquable », mais « sur quelle méthode le mensonge est-il le plus difficile à
calculer et le moins payant ».

**Michel Balinski et Rida Laraki, 2007.** Le jugement majoritaire échappe au
théorème d'Arrow pour une raison précise et un peu décevante : ce théorème
porte sur les méthodes qui partent de **classements**, et le jugement majoritaire
part de **mentions**, donc il n'entre pas dans son champ. Il n'échappe pas pour
autant à celui de Gibbard, et ton exercice 15 montre qu'il ne désigne pas le
vainqueur de Condorcet.

L'association [Mieux Voter](https://mieuxvoter.fr/) milite pour son adoption en
France. Son nom est bien choisi : elle ne prétend pas avoir trouvé la méthode
parfaite, puisque les deux théorèmes ci-dessus disent qu'il n'y en a pas.

!!! note "Les trois articles"
    Arrow, K. J. (1950). A Difficulty in the Concept of Social Welfare.
    *Journal of Political Economy*, 58(4), 328-346.
    [DOI 10.1086/256963](https://doi.org/10.1086/256963)

    Gibbard, A. (1973). Manipulation of Voting Schemes: A General Result.
    *Econometrica*, 41(4), 587-601.
    [DOI 10.2307/1914083](https://doi.org/10.2307/1914083)

    Balinski, M., & Laraki, R. (2007). A theory of measuring, electing, and
    ranking. *Proceedings of the National Academy of Sciences*, 104(21),
    8720-8725.
    [DOI 10.1073/pnas.0702634104](https://doi.org/10.1073/pnas.0702634104)
