# Premières requêtes

Une **base de données**, c'est des tables. Tu en as déjà manipulé en première, avec des
tableaux de dictionnaires : des lignes, des colonnes, et un nom par colonne.

La différence est que tu ne vas plus parcourir la table toi-même. Tu vas **demander** ce que
tu veux, dans un langage qui s'appelle **SQL**, et un programme ira le chercher.

La console SQL est une vraie base de données, qui tourne dans ton navigateur. Elle flotte
au-dessus de la page et te suit quand tu fais défiler : tape dedans, puis clique sur
**Exécuter**.

{{sqlide titre="Console SQL:" init="assets/videos.sql" espace="videos"}}

<div data-sql-flottant="true"></div>

## 1. Tout voir

```sql
SELECT *
FROM chaine;
```

« Montre-moi tout ce qu'il y a dans `chaine` ». L'étoile veut dire **toutes les colonnes**.

Une requête est faite de **clauses**, chacune introduite par son mot-clé. Celle-ci en a
deux : la **clause `SELECT`**, qui dit les colonnes voulues, et la **clause `FROM`**, qui dit
dans quelle table aller les chercher.

On écrit **une clause par ligne**. Rien ne l'impose, SQL accepte toute la requête sur une
seule ligne, mais ainsi présentée elle se relit d'un coup d'œil. C'est la présentation
retenue dans tout ce chapitre.

La base contient trois tables : `chaine`, `video` et `commentaire`.

!!! question "Exercice 1"
    Affiche les trois tables, l'une après l'autre. Pour chacune, note sur ton cahier son
    nombre de lignes et le nom de ses colonnes.

??? warning "Correction de l'exercice 1"
    `chaine` : 4 lignes, colonnes `id_chaine`, `nom`, `abonnes`.

    `video` : 4 lignes, colonnes `id_video`, `titre`, `duree_s`, `vues`, `id_chaine`.

    `commentaire` : 3 lignes, colonnes `id_commentaire`, `texte`, `jour`, `id_video`.

--8<-- "bdd-donnees.md"

## 2. Choisir les colonnes

À la place de l'étoile, on nomme les colonnes qu'on veut, séparées par des virgules.

```sql
SELECT titre, vues
FROM video;
```

!!! question "Exercice 2"
    Écris et lance.

    1. Les titres des vidéos, et rien d'autre.
    2. Le nom et le nombre d'abonnés de chaque chaîne.
    3. Le texte et le jour de chaque commentaire.

??? info "Ce que tu dois obtenir"
    Trois résultats de **4**, **4** et **3** lignes, avec respectivement 1, 2 et 2 colonnes.

??? warning "Correction de l'exercice 2"
    ```sql
    SELECT titre
    FROM video;

    SELECT nom, abonnes
    FROM chaine;

    SELECT texte, jour
    FROM commentaire;
    ```

## 3. Choisir les lignes

La **clause `WHERE`**, suivie d'une condition, ne garde que les lignes qui la remplissent.

```sql
SELECT titre, vues
FROM video
WHERE vues > 50000;
```

| écriture | sens |
|---|---|
| `=` | égal. **Un seul signe égal**, contrairement à Python |
| `<` `>` `<=` `>=` | comparaisons |
| `<>` ou `!=` | différent |
| `AND` `OR` `NOT` | combiner des conditions |

Le texte se met entre apostrophes simples : `WHERE nom = 'Bricologie'`. De chaque côté
d'un comparateur on peut mettre soit une valeur, soit un **nom de colonne** : `WHERE
vues > duree_s` compare deux colonnes de la même ligne.

Quand une condition mélange `AND` et `OR`, le `AND` est évalué d'abord, comme la
multiplication l'est avant l'addition. Des parenthèses rendent le regroupement visible,
et c'est leur seul intérêt quand il est déjà le bon.

!!! question "Exercice 3"
    Écris et lance.

    1. Les titres des vidéos qui durent au moins 300 secondes.
    2. Le nom des chaînes qui ont moins de 10000 abonnés.
    3. Les titres et les vues des vidéos qui ont plus de 10000 vues **et** durent moins de
       600 secondes.
    4. Le texte des commentaires qui ne portent pas sur la vidéo 10.
    5. Le nombre d'abonnés de la chaîne `Nuit du code`.

??? info "Ce que tu dois obtenir"
    Dans l'ordre : **3, 3, 3, 1 et 1 ligne**.

    La 1 garde toutes les vidéos sauf `Pâte à crêpes`, la 2 toutes les chaînes sauf
    `Bricologie`, la 3 toutes les vidéos sauf `Résoudre un labyrinthe`. La 4 rend
    `Beaucoup trop de sucre`, la 5 rend **2100**.

??? warning "Correction de l'exercice 3"
    ```sql
    SELECT titre
    FROM video
    WHERE duree_s >= 300;

    SELECT nom
    FROM chaine
    WHERE abonnes < 10000;

    SELECT titre, vues
    FROM video
    WHERE vues > 10000 AND duree_s < 600;

    SELECT texte
    FROM commentaire
    WHERE id_video <> 10;

    SELECT abonnes
    FROM chaine
    WHERE nom = 'Nuit du code';
    ```

    Attention à la 1 : « au moins 300 » s'écrit `>= 300`, pas `> 300`.

## 4. Ce que fait chaque clause

Tu les as toutes écrites. Elles ne font pas la même chose, et c'est une question de bac.

!!! fondamental "Les trois clauses d'une requête"
    | clause | ce qu'elle choisit | sur l'exemple du 3. |
    |---|---|---|
    | `FROM` | la **table** interrogée | `video` |
    | `WHERE` | les **lignes** gardées | celles de plus de 50000 vues |
    | `SELECT` | les **colonnes** rendues | `titre` et `vues` |

    Elles agissent dans cet ordre, qui n'est pas celui dans lequel on les écrit : d'abord
    la table, puis les lignes, puis les colonnes.

!!! question "Exercice 4"
    Écris ta réponse sur ton cahier : pour chacune de ces requêtes, combien de lignes et
    combien de colonnes dans le résultat ?

    Le nombre de colonnes se lit dans la clause `SELECT`. Le nombre de lignes demande de
    regarder les données : rouvre **Le contenu des trois tables**, au bas de la section 1.

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    SELECT *
    FROM chaine;

    SELECT nom
    FROM chaine;

    SELECT nom, abonnes
    FROM chaine
    WHERE abonnes > 5000;

    SELECT titre
    FROM video
    WHERE duree_s > 300;
    ```

??? warning "Correction de l'exercice 4"
    4 lignes et 3 colonnes. Puis 4 lignes et 1 colonne : sans `WHERE`, aucune ligne n'est
    retirée. Puis 2 lignes et 2 colonnes. Puis 3 lignes et 1 colonne.

## 5. Trier, compter, dédoublonner

Quelques écritures de plus, qui reviennent souvent et s'apprennent en une minute.

```sql
SELECT titre, vues
FROM video
ORDER BY vues DESC;

SELECT COUNT(*)
FROM video
WHERE vues > 10000;

SELECT SUM(vues)
FROM video;

SELECT DISTINCT id_video
FROM commentaire;
```

- La **clause `ORDER BY`** trie. `ASC` pour croissant, qui est la valeur par défaut, `DESC`
  pour décroissant. Elle se place en dernier.
- `COUNT(*)` compte les lignes. Ce n'est pas une clause : cela s'écrit **dans** la clause
  `SELECT`, à la place d'un nom de colonne. Le résultat est une table d'**une ligne et une
  colonne**, c'est un nombre, pas une liste.
- `DISTINCT` retire les doublons. Cela s'écrit aussi dans la clause `SELECT`, juste après le
  mot `SELECT`.

!!! fondamental "Les fonctions d'agrégation"
    `COUNT(*)` est la première d'une famille de cinq. Les quatre autres travaillent sur **une
    colonne**, dont le nom se met entre les parenthèses, et s'écrivent au même endroit, dans
    la clause `SELECT`.

    | écriture | ce qu'elle rend |
    |---|---|
    | `COUNT(*)` | le nombre de lignes |
    | `SUM(vues)` | la somme de la colonne |
    | `MIN(vues)` | la plus petite valeur |
    | `MAX(vues)` | la plus grande valeur |
    | `AVG(vues)` | la moyenne |

    Chacune rend **une seule ligne**, calculée sur toutes les lignes que `WHERE` a gardées.

!!! question "Exercice 5"
    Écris et lance.

    1. Les vidéos triées de la plus longue à la plus courte, avec leur durée.
    2. Le nombre de chaînes de la base.
    3. Les chaînes triées par nombre d'abonnés croissant.
    4. Le nombre de vidéos qui ont plus de 10000 vues.
    5. Le nombre total de vues de toutes les vidéos.
    6. La durée de la vidéo la plus longue.
    7. Le nombre moyen d'abonnés d'une chaîne.
    8. Lance la requête ci-dessous, puis la même avec `DISTINCT`. Combien de lignes
       chacune ? À quelle question répond chacune ?

       ```sql
       SELECT id_video
       FROM commentaire;
       ```

??? info "Ce que tu dois obtenir"
    **4 lignes** pour la 1 et la 3, **une seule** pour la 2, la 4, la 5, la 6 et la 7.

    La 1 commence par `Résoudre un labyrinthe` et ses 900 secondes, la 3 par `Potager urbain`
    et ses 600 abonnés. La 2 rend **4**, la 4 **3**, la 5 **161500**, la 6 **900**, la 7
    **6300**.

    Pour la 8 : **3 lignes** sans `DISTINCT`, **2** avec.

??? warning "Correction de l'exercice 5"
    ```sql
    SELECT titre, duree_s
    FROM video
    ORDER BY duree_s DESC;

    SELECT COUNT(*)
    FROM chaine;

    SELECT nom, abonnes
    FROM chaine
    ORDER BY abonnes ASC;

    SELECT COUNT(*)
    FROM video
    WHERE vues > 10000;

    SELECT SUM(vues)
    FROM video;

    SELECT MAX(duree_s)
    FROM video;

    SELECT AVG(abonnes)
    FROM chaine;
    ```

    Les 2, 4, 5, 6 et 7 rendent chacune une table d'**une ligne et une colonne**, et la 4
    compte les vidéos 10, 11 et 12.

    Pour la 8, la version sans `DISTINCT` répond à « combien de commentaires y a-t-il, et sur
    quelles vidéos », celle avec `DISTINCT` à « quelles vidéos ont reçu au moins un
    commentaire ».

!!! warning "Deux écritures à ne pas confondre"
    - `IS` est réservé à `NULL`, pour tester une valeur absente : `WHERE titre IS NULL`.
      Pour comparer deux valeurs, c'est `=`.
    - Le symbole mathématique de différence n'existe pas en SQL. On écrit `<>` ou `!=`,
      deux caractères dans les deux cas.

## 6. Les exercices

Tu as tout ce qu'il faut pour t'entraîner. Les exercices sont sur une page à part, avec leur
propre console et une vraie table de 195 lignes.

!!! question "Exercice 6 et suivants"
    Page [Les exercices](exercices.md), les trois séries.

!!! info "La suite"
    Tu viens de voir que `video` porte une colonne `id_chaine`, et que `commentaire` porte
    une colonne `id_video`. Ces colonnes ne servent à rien tant qu'on interroge **une seule
    table**. Après les exercices : [la jointure](jointure.md), qui s'en sert pour interroger
    deux tables à la fois.
