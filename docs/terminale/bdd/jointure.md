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

??? success "Correction de l'exercice 1"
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

??? success "Correction de l'exercice 2"
    Le nom est dans `chaine`, le titre est dans `video`. Les deux informations sont donc
    dans **deux tables différentes**. Or toutes les requêtes que tu as écrites jusqu'ici ne
    nommaient qu'une seule table dans le `FROM`, et la clause `SELECT` ne peut piocher que
    dans ce que le `FROM` nomme.

--8<-- "bdd-donnees.md"

## 3. Le produit cartésien

Avant le SQL, une notion d'ensembles. Le **produit cartésien** de deux ensembles $A$ et $B$,
noté $A \times B$, est l'ensemble de tous les couples $(a, b)$ où $a$ est un élément de $A$
et $b$ un élément de $B$. On les forme **tous**, sans exception.

Avec $A = \{1, 2\}$ et $B = \{x, y, z\}$ :

$$A \times B = \{(1, x), (1, y), (1, z), (2, x), (2, y), (2, z)\}$$

Six couples, c'est-à-dire $2 \times 3$. D'où le nom de produit.

**SQL sait faire cela sur deux tables.** Il suffit d'en nommer deux dans le `FROM`, séparées
par une virgule. Chaque ligne du résultat est un couple, une ligne de `chaine` accolée à une
ligne de `video`.

```sql
SELECT *
FROM chaine, video;
```

!!! question "Exercice 3"
    Sur ton cahier, **avant** de lancer la requête.

    1. Écris tous les couples (nom, titre) que ce produit cartésien forme pour la seule
       chaîne `Nuit du code`. Combien y en a-t-il ?
    2. Combien de couples le produit cartésien compte-t-il **en tout** ? Combien de colonnes ?
    3. Parmi les couples de la question 1, combien correspondent à une vidéo réellement
       publiée par `Nuit du code` ?
    4. Et sur les couples du produit entier, combien ont un sens ? Pourquoi ce nombre-là ?

    Lance ensuite la requête pour vérifier tes comptes.

??? warning "Correction de l'exercice 3"
    1. **Quatre couples**, cette chaîne étant accolée à chacune des quatre vidéos :
       (Nuit du code, Réparer un robinet), (Nuit du code, Poser une étagère),
       (Nuit du code, Pâte à crêpes), (Nuit du code, Résoudre un labyrinthe).
    2. **16 couples**, soit $4 \times 4$, et **8 colonnes**, soit $3 + 5$. Les colonnes des
       deux tables sont mises bout à bout : le produit porte sur les lignes, jamais sur les
       colonnes.
    3. **Un seul**, `Résoudre un labyrinthe`. Les trois autres accolent cette chaîne à des
       vidéos qui ne sont pas les siennes.
    4. **Quatre**, un par vidéo. Chaque vidéo appartient à exactement une chaîne, donc chaque
       ligne de `video` donne exactement un couple qui a un sens. Retiens-le pour prédire le
       résultat d'une jointure : **le nombre de couples utiles est le nombre de lignes de la
       table qui porte la clé étrangère.**

Ce que tu viens de compter à la main, la base sait le faire seule, et c'est la **clé
étrangère** qui le lui dit : `video.id_chaine` annonce à quelle ligne de `chaine` chaque
vidéo appartient. Les bons couples sont donc ceux où cette **clé étrangère est égale à la
clé primaire** qu'elle désigne.

## 4. Une jointure est un sous-ensemble du produit cartésien

Voilà la définition, et il n'y en a pas d'autre. Joindre deux tables, c'est former tous les
couples, puis **ne garder que ceux qui vérifient l'égalité des clés**.

```sql
SELECT *
FROM chaine, video
WHERE chaine.id_chaine = video.id_chaine;
```

Seize couples en entrée, quatre en sortie, un par vidéo. Une jointure n'est donc pas un
collage de deux tableaux côte à côte : c'est un **filtre sur les couples**.

Regarde aussi qui n'est plus là. La chaîne `Potager urbain` n'a publié aucune vidéo, donc
aucun couple la concernant ne vérifie l'égalité des clés, et elle ne survit à aucune
jointure. **Une jointure fait disparaître les lignes qui n'ont pas de partenaire dans
l'autre table.** Les quatre chaînes sont toujours dans la base, c'est le résultat de la
requête qui n'en montre que trois.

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
    - Quand un nom de colonne existe dans les deux tables, il **faut** le préfixer par sa
      table, comme `chaine.id_chaine`. Préfixer est toujours autorisé, même quand ce n'est
      pas obligatoire, et c'est ce que fait toute cette page : tu n'as alors pas à te
      demander si le nom est ambigu, et la requête dit d'où vient chaque colonne.
    - L'égalité du `ON` relie **la clé étrangère à la clé primaire qu'elle désigne**, jamais
      deux colonnes choisies au hasard.

Il reste alors à filtrer les lignes voulues, puis à choisir les colonnes à afficher.

!!! question "Exercice 4"
    1. Avant de les lancer, écris combien de lignes et combien de colonnes rend chacune de
       ces deux requêtes.
    2. Combien de chaînes différentes apparaissent dans le résultat de la jointure de cette
       section, celle sans `WHERE` ? Et combien la table `chaine` en compte-t-elle ?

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

??? warning "Correction de l'exercice 4"
    1. La première rend **2 lignes et 8 colonnes**, la seconde **2 lignes et 2 colonnes**.

        Le `WHERE` fait passer de 4 couples à 2. Le `SELECT` ne change pas le nombre de
        lignes, il change le nombre de colonnes.

        | nom | titre |
        |---|---|
        | Bricologie | Réparer un robinet |
        | Cuisine du dimanche | Pâte à crêpes |

        C'est la réponse à la question de la section 2.

    2. **Trois** chaînes apparaissent, sur **quatre** dans la table. `Potager urbain` manque,
       faute d'avoir publié quoi que ce soit. Une jointure ne garde que ce qui a un
       partenaire, et une question comme « combien ai-je de chaînes » ne se répond donc
       jamais sur le résultat d'une jointure.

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
    veux** sans dire **comment** le chercher : c'est le système qui décide par où passer. Sur
    quatre vidéos, la double boucle Python suffit. Sur quelques millions, le système dispose
    de chemins qu'elle n'a pas, et c'est tout l'intérêt de ne pas lui avoir imposé le sien.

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

## 6. Écrire des jointures

!!! question "Exercice 5"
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

??? info "Ce que tu dois obtenir"
    Dans l'ordre : **2, 1, 2, 2 et 2 lignes**.

    La 1 rend `Réparer un robinet` et `Poser une étagère`, la 2 `Cuisine du dimanche`, la 4
    `Bricologie` et `Cuisine du dimanche`, la 5 `Réparer un robinet` et `Pâte à crêpes`.

    Si la 5 t'en rend 3, il manque `DISTINCT`.

??? warning "Correction de l'exercice 5"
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

    SELECT DISTINCT chaine.nom
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.vues > 50000;

    SELECT DISTINCT video.titre
    FROM video
    JOIN commentaire ON video.id_video = commentaire.id_video;
    ```

    **Les deux dernières demandent `DISTINCT`, et pour la même raison.** Dès qu'une question
    dit « au moins un », une même ligne peut être trouvée plusieurs fois, une fois par
    partenaire qui la fait entrer. La 5 le montre tout de suite : sans `DISTINCT` elle rend
    **3** lignes, `Réparer un robinet` portant deux commentaires.

    La 4 est plus traître, parce que **sur ces données elle donne le bon résultat sans
    `DISTINCT`** : il se trouve qu'aucune chaîne n'a deux vidéos au-dessus de 50000 vues.
    Change le seuil pour 10000 et lance les deux versions : sans `DISTINCT`, `Bricologie`
    sort **deux fois**. Une requête juste sur un jeu de données ne l'est pas sur un autre.

## 7. Un schéma que tu n'as jamais vu

Au bac, le schéma t'est donné et tu ne l'as jamais manipulé. Il ne ressemble pas forcément
au nôtre : rien n'oblige une clé primaire à s'appeler `id_quelque_chose`, ni une clé
étrangère à porter le même nom que la clé primaire qu'elle désigne.

<pre>
auteur(<u>id_auteur</u>, nom, pays)
livre(<u>isbn</u>, titre, annee, #ecrit_par)
</pre>

!!! question "Exercice 6"
    Sur ton cahier, sans console, comme au bac.

    1. Quelle est la clé primaire de `livre` ? Quelle est sa clé étrangère, et quelle clé
       primaire désigne-t-elle ?
    2. Écris la requête qui donne le titre de chaque livre et le nom de son auteur.
    3. Écris la requête qui donne les titres des livres dont l'auteur est français, c'est-à-dire
       dont le `pays` vaut `'France'`.
    4. Un élève écrit `JOIN auteur ON livre.id_auteur = auteur.id_auteur`. Que répond la
       machine, et pourquoi ?

??? success "Correction de l'exercice 6"
    1. Clé primaire `isbn`, qui n'est pas un numéro inventé pour la table mais le numéro
       international du livre. Clé étrangère `ecrit_par`, qui désigne `auteur.id_auteur`.

    2. Le titre de chaque livre et le nom de son auteur.

        ```sql
        SELECT livre.titre, auteur.nom
        FROM livre
        JOIN auteur ON livre.ecrit_par = auteur.id_auteur;
        ```

    3. Les mêmes tables, plus une condition sur l'auteur.

        ```sql
        SELECT livre.titre
        FROM livre
        JOIN auteur ON livre.ecrit_par = auteur.id_auteur
        WHERE auteur.pays = 'France';
        ```

    4. Elle répond `no such column: livre.id_auteur`. Cette colonne n'existe pas, la clé
       étrangère s'appelant ici `ecrit_par`. Égaliser deux colonnes **parce qu'elles portent
       le même nom** est une habitude prise sur un seul schéma, et elle ne survit pas au
       premier autre. Ce que le schéma te dit, c'est quelle colonne **en désigne** une autre,
       et c'est cela qui s'écrit après `ON`.

## 8. Trois requêtes à juger

Voici trois requêtes censées répondre à la question : **« Donne le titre des vidéos de la
chaîne Bricologie. »**

!!! question "Exercice 7"
    **Ne lance rien tant que tu n'as pas écrit tes réponses.**

    1. Commence par là : combien de lignes la bonne réponse doit-elle compter ?
    2. Pour chacune des trois requêtes, dis dans laquelle des trois situations elle se
       trouve, et justifie en une phrase.

        - elle répond à la question,
        - elle est refusée,
        - elle est acceptée, mais elle ne répond pas à la question posée.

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
    FROM chaine
    JOIN video
    WHERE chaine.nom = 'Bricologie';
    ```

??? warning "Correction de l'exercice 7"
    1. **Deux**, `Bricologie` ayant deux vidéos.
    2. Les trois cas y sont, un par requête.

        - **A : refusée.** `no such column: chaine.nom`. La table `chaine` n'est pas dans le
          `FROM`, donc ses colonnes n'existent pas pour cette requête. Celle-là se repère
          **à la lecture seule**, sans la lancer.
        - **B : elle répond.** 2 lignes, `Réparer un robinet` et `Poser une étagère`.
        - **C : acceptée, et fausse.** 4 lignes, c'est-à-dire les 4 titres de la base. Il
          manque le `ON`, donc aucun couple n'est écarté : il n'y a pas de jointure, mais le
          produit cartésien, que le `WHERE` réduit aux 4 couples de `Bricologie`.

    **C est le cas qu'aucun message ne signale**, et c'est le plus coûteux. La requête est
    acceptée, le tableau est plausible, chaque ligne portant un titre de vidéo. Rien dans son
    aspect ne trahit la faute : **c'est le compte des lignes**, deux attendues et quatre
    obtenues. D'où la question 1, qui n'est pas un préliminaire mais l'outil de détection.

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
