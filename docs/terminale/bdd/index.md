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
SELECT * FROM chaine;
```

« Montre-moi tout ce qu'il y a dans `chaine` ». L'étoile veut dire **toutes les colonnes**.

La base contient trois tables : `chaine`, `video` et `commentaire`.

!!! question "Exercice 1"
    Affiche les trois tables, l'une après l'autre. Pour chacune, note sur ton cahier son
    nombre de lignes et le nom de ses colonnes.

??? warning "Correction de l'exercice 1"
    `chaine` : 3 lignes, colonnes `id_chaine`, `nom`, `abonnes`.

    `video` : 4 lignes, colonnes `id_video`, `titre`, `duree_s`, `vues`, `id_chaine`.

    `commentaire` : 3 lignes, colonnes `id_commentaire`, `texte`, `jour`, `id_video`.

## 2. Choisir les colonnes

À la place de l'étoile, on nomme les colonnes qu'on veut, séparées par des virgules.

```sql
SELECT titre, vues FROM video;
```

!!! question "Exercice 2"
    Écris et lance.

    1. Les titres des vidéos, et rien d'autre.
    2. Le nom et le nombre d'abonnés de chaque chaîne.
    3. Le texte et le jour de chaque commentaire.

??? warning "Correction de l'exercice 2"
    ```sql
    SELECT titre FROM video;
    SELECT nom, abonnes FROM chaine;
    SELECT texte, jour FROM commentaire;
    ```

## 3. Choisir les lignes

`WHERE` suivi d'une condition ne garde que les lignes qui la remplissent.

```sql
SELECT titre, vues FROM video WHERE vues > 50000;
```

| écriture | sens |
|---|---|
| `=` | égal. **Un seul signe égal**, contrairement à Python |
| `<` `>` `<=` `>=` | comparaisons |
| `<>` ou `!=` | différent |
| `AND` `OR` `NOT` | combiner des conditions |

Le texte se met entre apostrophes simples : `WHERE nom = 'Bricologie'`.

!!! question "Exercice 3"
    Écris et lance.

    1. Les titres des vidéos qui durent au moins 300 secondes.
    2. Le nom des chaînes qui ont moins de 10000 abonnés.
    3. Les titres et les vues des vidéos qui ont plus de 10000 vues **et** durent moins de
       600 secondes.
    4. Le texte des commentaires qui ne portent pas sur la vidéo 10.
    5. Le nombre d'abonnés de la chaîne `Nuit du code`.

??? warning "Correction de l'exercice 3"
    ```sql
    SELECT titre FROM video WHERE duree_s >= 300;
    SELECT nom FROM chaine WHERE abonnes < 10000;
    SELECT titre, vues FROM video WHERE vues > 10000 AND duree_s < 600;
    SELECT texte FROM commentaire WHERE id_video <> 10;
    SELECT abonnes FROM chaine WHERE nom = 'Nuit du code';
    ```

    Elles rendent 3, 2, 3, 1 et 1 ligne.

    Attention à la 1 : « au moins 300 » s'écrit `>= 300`, pas `> 300`.

## 4. Les trois morceaux d'une requête

Tu les as tous écrits. Ils ne font pas la même chose, et c'est une question de bac.

| clause | ce qu'elle choisit | sur l'exemple du 3. |
|---|---|---|
| `FROM` | la **table** interrogée | `video` |
| `WHERE` | les **lignes** gardées | celles de plus de 50000 vues |
| `SELECT` | les **colonnes** rendues | `titre` et `vues` |

Ils agissent dans cet ordre, qui n'est pas celui dans lequel on les écrit : d'abord la table,
puis les lignes, puis les colonnes.

!!! question "Exercice 4"
    Écris ta réponse sur ton cahier : pour chacune de ces requêtes, combien de lignes et
    combien de colonnes dans le résultat ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    SELECT * FROM chaine;
    SELECT nom FROM chaine;
    SELECT nom, abonnes FROM chaine WHERE abonnes > 5000;
    SELECT titre FROM video WHERE duree_s > 300;
    ```

??? warning "Correction de l'exercice 4"
    3 lignes et 3 colonnes. Puis 3 lignes et 1 colonne : sans `WHERE`, aucune ligne n'est
    retirée. Puis 2 lignes et 2 colonnes. Puis 3 lignes et 1 colonne.

## 5. Trier, compter, dédoublonner

Trois mots-clés de plus, qui reviennent souvent et s'écrivent en une minute.

```sql
SELECT titre, vues FROM video ORDER BY vues DESC;
SELECT COUNT(*) FROM video WHERE vues > 10000;
SELECT DISTINCT id_video FROM commentaire;
```

- `ORDER BY` trie. `ASC` pour croissant, qui est la valeur par défaut, `DESC` pour
  décroissant.
- `COUNT(*)` compte les lignes. Le résultat est une table d'**une ligne et une colonne**,
  c'est un nombre, pas une liste.
- `DISTINCT` retire les doublons.

!!! question "Exercice 5"
    Écris et lance.

    1. Les vidéos triées de la plus longue à la plus courte, avec leur durée.
    2. Le nombre de chaînes de la base.
    3. Les chaînes triées par nombre d'abonnés croissant.
    4. Le nombre de vidéos qui ont plus de 10000 vues.
    5. Lance `SELECT id_video FROM commentaire;` puis la même avec `DISTINCT`. Combien de
       lignes chacune ? À quelle question répond chacune ?

??? warning "Correction de l'exercice 5"
    ```sql
    SELECT titre, duree_s FROM video ORDER BY duree_s DESC;
    SELECT COUNT(*) FROM chaine;
    SELECT nom, abonnes FROM chaine ORDER BY abonnes ASC;
    SELECT COUNT(*) FROM video WHERE vues > 10000;
    ```

    La 1 rend 4 lignes, en tête `Résoudre un labyrinthe` et ses 900 secondes. La 2 rend une
    seule ligne contenant **3**. La 4 de même, contenant **3** : les vidéos 10, 11 et 12.

    Pour la 5 : **3 lignes** sans `DISTINCT`, **2** avec. La première répond à « combien de
    commentaires y a-t-il, et sur quelles vidéos », la seconde à « quelles vidéos ont reçu au
    moins un commentaire ».

!!! warning "Deux écritures à ne pas confondre"
    - `IS` est réservé à `NULL`, pour tester une valeur absente : `WHERE titre IS NULL`.
      Pour comparer deux valeurs, c'est `=`.
    - Le symbole mathématique de différence n'existe pas en SQL. On écrit `<>` ou `!=`,
      deux caractères dans les deux cas.

!!! info "La suite"
    Tu viens de voir que `video` porte une colonne `id_chaine`, et que `commentaire` porte
    une colonne `id_video`. Ces colonnes ne servent à rien tant qu'on interroge **une seule
    table**. Page suivante : [la jointure](jointure.md), qui s'en sert pour interroger deux
    tables à la fois.
