# La jointure

Jusqu'ici chaque requête n'interrogeait qu'**une** table : la clause `FROM` n'en nommait
qu'une seule. Cette page apprend à en interroger deux à la fois, ce que les sujets de bac
demandent dans presque tous leurs exercices.

Voici d'abord la base en entier, avec ses trois tables et ce qui les relie.

```mermaid
classDiagram
  direction LR
  class chaine {
    id_chaine : int
    nom : text
    abonnes : int
  }
  class video {
    id_video : int
    titre : text
    duree_s : int
    vues : int
    id_chaine : int
  }
  class commentaire {
    id_commentaire : int
    texte : text
    jour : text
    id_video : int
  }
  chaine --> video : publie
  video --> commentaire : reçoit
```

{{sqlide titre="Console SQL:" init="assets/videos.sql" espace="videos"}}

<div data-sql-flottant="true"></div>

## 1. Ce qui relie deux tables : les clés

Regarde la table `chaine`. Sa colonne `id_chaine` donne à chaque chaîne un numéro qui
n'appartient qu'à elle, et deux chaînes ne peuvent pas porter le même. Une colonne qui
désigne **une ligne et une seule** s'appelle la **clé primaire** de la table.

Regarde maintenant `video`. Elle a sa propre clé primaire, `id_video`. Mais elle porte en
plus une colonne `id_chaine`, qui n'est pas son numéro à elle : c'est le numéro **d'une
ligne de `chaine`**. Une colonne qui contient la clé primaire d'une autre table s'appelle
une **clé étrangère**.

C'est tout ce qui relie deux tables : une même valeur écrite des deux côtés. La vidéo
`Réparer un robinet` porte `id_chaine = 1`, et la chaîne numéro 1 est `Bricologie`. Rien
d'autre, dans toute la base, ne dit que cette vidéo appartient à cette chaîne.

Les sujets de bac écrivent le schéma d'une base de cette façon, la clé primaire
**soulignée** et la clé étrangère précédée d'un `#` :

<pre>
chaine(<u>id_chaine</u>, nom, abonnes)
video(<u>id_video</u>, titre, duree_s, vues, #id_chaine)
commentaire(<u>id_commentaire</u>, texte, jour, #id_video)
</pre>

!!! question "Exercice 1"
    Sur ton cahier, à partir du schéma seul.

    1. Quelle est la clé primaire de `commentaire` ? Quelle est sa clé étrangère ?
    2. Vers quelle table cette clé étrangère renvoie-t-elle ?
    3. La table `chaine` a-t-elle une clé étrangère ?
    4. Pour savoir **qui** a publié `Pâte à crêpes`, dans quelles tables faut-il regarder ?

??? warning "Correction de l'exercice 1"
    1. Clé primaire `id_commentaire`, clé étrangère `id_video`.
    2. Vers `video`, dont `id_video` est la clé primaire.
    3. **Non.** Elle ne renvoie à aucune autre table. Ce sont `video` et `commentaire` qui
       renvoient vers elle, de proche en proche.
    4. Dans les **deux** : `video` donne le numéro de la chaîne, et `chaine` donne le nom qui
       va avec ce numéro.

## 2. Ce que tu ne sais pas encore faire

« Donne le nom des chaînes et le titre de leurs vidéos de plus de 50000 vues. »

!!! question "Exercice 2"
    **Pourquoi** ne peux-tu pas répondre à cette question avec ce que tu connais ?

??? warning "Correction de l'exercice 2"
    Le nom est dans `chaine`, le titre est dans `video`. Les deux informations sont donc
    dans **deux tables différentes**, alors que la clause `FROM` ne nomme qu'une table : la
    clause `SELECT` ne peut piocher que dans celle-là.

--8<-- "bdd-donnees.md"

## 3. Le produit cartésien

Avant le SQL, une notion d'ensembles. Le **produit cartésien** de deux ensembles $A$ et $B$,
noté $A \times B$, est l'ensemble de tous les couples $(a, b)$ où $a$ est un élément de $A$
et $b$ un élément de $B$. On les forme **tous**, sans exception.

Avec $A = \{1, 2\}$ et $B = \{x, y, z\}$ :

$$A \times B = \{(1, x), (1, y), (1, z), (2, x), (2, y), (2, z)\}$$

Six couples, c'est-à-dire $2 \times 3$. D'où le nom de produit.

!!! question "Exercice 3"
    Sur ton cahier, avec $A = \{x, y, z\}$ et $B = \{\alpha, \beta\}$.

    1. Écris $A \times B$.
    2. Écris $A \times A$, aussi noté $A^2$.
    3. Combien d'éléments compte $B \times B \times B$, aussi noté $B^3$ ? Écris-les.

??? warning "Correction de l'exercice 3"
    1. $A \times B = \{(x, \alpha), (x, \beta), (y, \alpha), (y, \beta), (z, \alpha), (z, \beta)\}$, soit 6 couples.
    2. $A^2 = \{(x, x), (x, y), (x, z), (y, x), (y, y), (y, z), (z, x), (z, y), (z, z)\}$, soit 9 couples.
    3. $2 \times 2 \times 2 = 8$ triplets : $(\alpha, \alpha, \alpha)$, $(\alpha, \alpha, \beta)$, $(\alpha, \beta, \alpha)$, $(\alpha, \beta, \beta)$, $(\beta, \alpha, \alpha)$, $(\beta, \alpha, \beta)$, $(\beta, \beta, \alpha)$, $(\beta, \beta, \beta)$.

**SQL sait faire cela sur deux tables.** Il suffit d'en nommer deux dans le `FROM`, séparées
par une virgule. Chaque ligne du résultat est un couple, une ligne de `chaine` accolée à une
ligne de `video`.

```sql
SELECT *
FROM chaine, video;
```

!!! question "Exercice 4"
    Avant de lancer la requête, écris ta réponse. `chaine` a 3 lignes et 3 colonnes, `video`
    a 4 lignes et 5 colonnes.

    1. Combien de **lignes** ce produit cartésien rend-il ?
    2. Combien de **colonnes** ?

    Lance ensuite la requête pour vérifier.

??? warning "Correction de l'exercice 4"
    1. **12 lignes**, soit $3 \times 4$ : chaque chaîne est accolée à **chacune** des quatre
       vidéos.
    2. **8 colonnes**, soit $3 + 5$ : les colonnes des deux tables sont mises bout à bout.
       Le produit porte sur les lignes, jamais sur les colonnes.

Regarde ces 12 lignes. On y lit que `Nuit du code` a publié `Pâte à crêpes`, et aussi
`Réparer un robinet`, et aussi les deux autres vidéos. Sur les 12 couples, **8 sont faux** :
ils accolent une chaîne à une vidéo qui n'est pas la sienne.

Il n'y en a que 4 qui ont un sens, et la base dit lesquels. C'est exactement ce que porte la
clé étrangère : `video.id_chaine` annonce à quelle ligne de `chaine` la vidéo appartient. Les
bons couples sont donc ceux où cette **clé étrangère est égale à la clé primaire** qu'elle
désigne.

## 4. Une jointure est un sous-ensemble du produit cartésien

Voilà la définition, et il n'y en a pas d'autre. Joindre deux tables, c'est former tous les
couples, puis **ne garder que ceux qui vérifient l'égalité des clés**.

```sql
SELECT *
FROM chaine, video
WHERE chaine.id_chaine = video.id_chaine;
```

Douze couples en entrée, quatre en sortie, un par vidéo. Une jointure n'est donc pas un
collage de deux tableaux côte à côte : c'est un **filtre sur les couples**.

!!! fondamental "L'écriture attendue au bac"
    La même jointure s'écrit avec le mot `JOIN`, et le résultat est **strictement
    identique** :

    ```sql
    SELECT *
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine;
    ```

    C'est cette forme que les sujets de bac impriment, et c'est celle que tu dois écrire. Son
    avantage est qu'elle **sépare les deux rôles** : après `ON`, la condition qui relie les
    tables, et dans le `WHERE`, la condition qui filtre les lignes. Avec la virgule, les deux
    se mélangent dans le même `WHERE`.

    Trois règles d'écriture.

    - Après `JOIN`, la seconde table, puis `ON` et l'égalité des deux clés.
    - Quand un nom de colonne existe dans les deux tables, il faut le préfixer par sa table,
      comme `chaine.id_chaine`.
    - L'égalité du `ON` relie **la clé étrangère à la clé primaire qu'elle désigne**, jamais
      deux colonnes choisies au hasard.

Il reste alors à filtrer les lignes voulues, puis à choisir les colonnes à afficher.

!!! question "Exercice 5"
    Avant de les lancer, écris combien de lignes et combien de colonnes rend chacune de ces
    deux requêtes.

    ```sql
    SELECT *
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.vues > 50000;

    SELECT chaine.nom, video.titre
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.vues > 50000;
    ```

??? warning "Correction de l'exercice 5"
    La première rend **2 lignes et 8 colonnes**, la seconde **2 lignes et 2 colonnes**.

    Le `WHERE` fait passer de 4 couples à 2. Le `SELECT` ne change pas le nombre de lignes,
    il change le nombre de colonnes.

    | nom | titre |
    |---|---|
    | Bricologie | Réparer un robinet |
    | Cuisine du dimanche | Pâte à crêpes |

    C'est la réponse à la question de la section 2.

**Trois choses à retenir, et elles valent pour toutes les jointures.**

1. **L'unité de travail est la ligne, pas la table.** Le produit cartésien et le `JOIN`
   manipulent des **couples de lignes**, le `WHERE` des lignes. La seule clause qui parle de
   colonnes est le `SELECT`.
2. **Le `JOIN` filtre, il n'assemble pas.** Il part des 12 couples et en jette 8.
3. **`ON` et `WHERE` ne travaillent pas au même moment.** `ON` dit quels couples ont un sens,
   `WHERE` dit quelles lignes on garde ensuite.

??? note "La même chose en Python"
    Si les deux tables étaient des listes de dictionnaires, tu saurais déjà écrire cette
    jointure.

    ```python
    chaines: list[dict] = [
        {"id_chaine": 1, "nom": "Bricologie",          "abonnes": 14200},
        {"id_chaine": 2, "nom": "Cuisine du dimanche", "abonnes":  8300},
        {"id_chaine": 3, "nom": "Nuit du code",        "abonnes":  2100},
    ]

    videos: list[dict] = [
        {"id_video": 10, "titre": "Réparer un robinet",     "id_chaine": 1},
        {"id_video": 11, "titre": "Poser une étagère",      "id_chaine": 1},
        {"id_video": 12, "titre": "Pâte à crêpes",          "id_chaine": 2},
        {"id_video": 13, "titre": "Résoudre un labyrinthe", "id_chaine": 3},
    ]

    jointure: list[dict] = [{"nom": c["nom"], "titre": v["titre"]}
                            for c in chaines
                            for v in videos
                            if c["id_chaine"] == v["id_chaine"]]
    ```

    Les **deux `for`** forment le produit cartésien, c'est-à-dire les 12 couples. Le **`if`**
    est la jointure : il n'en garde que 4.

    Ce que SQL apporte n'est pas le calcul, que tu sais écrire. C'est que tu dis **ce que tu
    veux** sans dire comment le chercher, et que le système choisit lui-même la façon la plus
    rapide de le faire.

## 5. La méthode, en trois temps

Face à une question qui mélange deux tables.

1. **Repère les tables concernées.** « Le nom de la chaîne » et « le titre de la vidéo »
   donnent `chaine` et `video`.
2. **Sur le schéma, trace le chemin entre elles.** Une ligne `JOIN ... ON` par flèche
   traversée, et l'égalité s'écrit entre la clé étrangère et la clé primaire qu'elle désigne.
3. **Écris les clauses dans l'ordre où elles agissent** : `FROM`, `JOIN ... ON`, `WHERE`,
   puis `SELECT` en dernier, même si tu l'écris en premier sur ta feuille.

Le schéma est l'outil le plus utile de tout l'exercice. S'il ne t'est pas donné, dessine-le
au brouillon avant d'écrire la moindre requête.

## 6. Une requête acceptée n'est pas une requête juste

!!! question "Exercice 6"
    Écris ta réponse sur ton cahier.

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    SELECT chaine.nom, video.titre
    FROM chaine
    JOIN video;
    ```

    1. Cette requête est-elle refusée ?
    2. Combien de lignes rend-elle ?
    3. Le résultat a-t-il l'air faux quand on le regarde ?

??? warning "Correction de l'exercice 6"
    1. **Non.** Elle est acceptée sans le moindre message.
    2. **12 lignes**, c'est-à-dire le produit cartésien tout entier.
    3. **Non, et c'est tout le problème.** Chaque ligne a l'air correcte : un nom de chaîne,
       un titre de vidéo. Rien ne signale que `Nuit du code` est présentée comme l'autrice de
       `Pâte à crêpes`.

    Sans `ON`, aucune paire n'est écartée : il n'y a pas de jointure, seulement le produit
    cartésien. Et cela ne provoque **aucune erreur**. Le seul moyen de le repérer est de
    **compter les lignes attendues avant de lancer la requête**.

## 7. Écrire des jointures

!!! question "Exercice 7"
    Écris chaque requête, puis vérifie dans la console. Donne aussi, avant de lancer, le
    nombre de lignes que tu attends.

    1. Les titres des vidéos de la chaîne `Bricologie`.
    2. Le nom de la chaîne qui a publié `Pâte à crêpes`.
    3. Le texte des commentaires reçus par la vidéo `Réparer un robinet`.
    4. Le nom des chaînes qui ont au moins une vidéo de plus de 50000 vues.
    5. Les titres des vidéos qui ont reçu au moins un commentaire, sans doublon.

??? tip "Indice pour les questions 3 et 5"
    Ces deux-là ne joignent pas `chaine` et `video`, mais `video` et `commentaire`. Cherche
    la colonne qui est dans ces deux tables.

??? warning "Correction de l'exercice 7"
    ```sql
    SELECT video.titre
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE chaine.nom = 'Bricologie';

    SELECT chaine.nom
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.titre = 'Pâte à crêpes';

    SELECT commentaire.texte
    FROM video
    JOIN commentaire ON video.id_video = commentaire.id_video
    WHERE video.titre = 'Réparer un robinet';

    SELECT chaine.nom
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.vues > 50000;

    SELECT DISTINCT video.titre
    FROM video
    JOIN commentaire ON video.id_video = commentaire.id_video;
    ```

    Elles rendent 2, 1, 2, 2 et 2 lignes.

    La 5 est la seule qui a besoin de `DISTINCT` : sans lui elle rend **3** lignes, parce que
    `Réparer un robinet` porte deux commentaires et ressort donc deux fois.

## 8. Trois requêtes à juger

Voici trois requêtes censées répondre à la question : **« Donne le titre des vidéos de la
chaîne Bricologie. »**

!!! question "Exercice 8"
    Pour chacune, dis dans laquelle des trois situations elle se trouve, et justifie en une
    phrase.

    - elle répond à la question,
    - elle est refusée,
    - elle est acceptée, mais elle ne répond pas à la question posée.

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    -- Requête A
    SELECT video.titre
    FROM video
    WHERE chaine.nom = 'Bricologie';

    -- Requête B
    SELECT video.titre
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE chaine.nom = 'Bricologie';

    -- Requête C
    SELECT video.titre
    FROM chaine, video
    WHERE chaine.nom = 'Bricologie';
    ```

??? warning "Correction de l'exercice 8"
    - **A : refusée.** `no such column: chaine.nom`. La table `chaine` n'est pas dans le
      `FROM`, donc ses colonnes n'existent pas pour cette requête. Celle-là se repère **à la
      lecture seule**, sans la lancer.
    - **B : elle répond.** 2 lignes, `Réparer un robinet` et `Poser une étagère`.
    - **C : acceptée, et fausse.** 4 lignes : les 4 titres de la base. La condition filtre
      bien les chaînes, mais aucune égalité de clés ne vient réduire le produit cartésien.
      Le résultat a l'air d'une réponse, il contient deux titres de trop.

    C est le cas qu'aucun message ne signale : requête acceptée, tableau plausible, mauvaise
    question. Le seul moyen de le repérer est d'avoir compté les lignes attendues avant de
    lancer.

## 9. Pour aller plus loin : trois tables

Une jointure se chaîne. Pour remonter de `commentaire` jusqu'à `chaine`, il faut passer par
`video`, parce qu'aucune colonne n'est partagée directement entre les deux.

```sql
SELECT chaine.nom, video.titre, commentaire.texte
FROM chaine
JOIN video ON chaine.id_chaine = video.id_chaine
JOIN commentaire ON video.id_video = commentaire.id_video;
```

Elle rend 3 lignes, une par commentaire.

!!! info "Ce qui est attendu au bac"
    Une jointure entre **deux** tables, sur un schéma qui t'est donné. La requête ci-dessus
    est là pour que tu voies que `JOIN` se chaîne, et tu n'auras pas à en écrire de ce type.

!!! info "Ce qui n'est pas au programme"
    `GROUP BY`, `HAVING` et les requêtes imbriquées, c'est-à-dire les requêtes qui en
    contiennent une autre. Tu peux en croiser dans les anciennes pages du chapitre : elles ne
    sont pas exigibles.

!!! info "La suite"
    Tu sais lire la base. La page suivante t'apprend à la
    [remplir et à la modifier](alimentation.md).
