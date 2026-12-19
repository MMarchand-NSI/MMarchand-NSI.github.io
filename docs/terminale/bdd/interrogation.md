# Interroger une table

Interroger, c'est aller chercher des lignes **sans rien modifier**. Une requête
d'interrogation commence toujours par `SELECT`.

{{sqlide titre="Console SQL:" init="assets/videos.sql" espace="videos"}}

## 1. Les trois composants d'une requête

```sql
SELECT titre, vues FROM video WHERE vues > 50000;
```

Le programme demande de savoir **identifier les composants** d'une requête. Il y en a trois,
et ils ne font pas la même chose.

| clause | ce qu'elle choisit | sur l'exemple |
|---|---|---|
| `FROM` | la **relation** interrogée | `video` |
| `WHERE` | les **lignes** gardées | celles de plus de 50000 vues |
| `SELECT` | les **colonnes** rendues | `titre` et `vues` |

Retiens l'ordre dans lequel elles agissent, parce qu'il n'est pas celui dans lequel on les
écrit : d'abord la table, puis les lignes, puis les colonnes.

`SELECT *` garde **toutes** les colonnes. Pratique pour regarder une table, à éviter dans une
réponse de bac quand l'énoncé demande des colonnes précises.

!!! question "Exercice 1"
    Écris ta réponse sur ton cahier, puis vérifie dans la console.

    Pour chacune de ces requêtes, donne le nombre de lignes et le nombre de colonnes du
    résultat.

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    SELECT * FROM chaine;
    SELECT nom FROM chaine;
    SELECT nom, abonnes FROM chaine WHERE abonnes > 5000;
    SELECT titre FROM video WHERE duree_s > 300;
    ```

??? warning "Correction de l'exercice 1"
    - `SELECT * FROM chaine;` : **3 lignes, 3 colonnes**.
    - `SELECT nom FROM chaine;` : **3 lignes, 1 colonne**. Le `WHERE` absent ne retire
      aucune ligne.
    - `SELECT nom, abonnes FROM chaine WHERE abonnes > 5000;` : **2 lignes, 2 colonnes**.
      Nuit du code et ses 2100 abonnés sortent.
    - `SELECT titre FROM video WHERE duree_s > 300;` : **3 lignes, 1 colonne**. Seule
      `Pâte à crêpes`, qui dure 180 secondes, est écartée.

## 2. Écrire la condition

Dans le `WHERE`, on compare un attribut à une valeur.

| écriture | sens |
|---|---|
| `=` | égal. **Un seul signe égal**, contrairement à Python |
| `<` `>` `<=` `>=` | comparaisons |
| `<>` ou `!=` | différent |
| `AND` `OR` `NOT` | combiner des conditions |

```sql
SELECT titre FROM video WHERE vues > 10000 AND duree_s < 600;
```

!!! warning "Trois écritures à ne pas confondre"
    - `IS` est réservé à `NULL`, pour tester une valeur absente : `WHERE titre IS NULL`.
      Pour comparer deux valeurs, c'est `=`. SQLite accepte `WHERE vues IS 91000` et rend
      le bon résultat, mais ce n'est pas l'écriture attendue au bac, et elle ne marche pas
      partout.
    - Le symbole mathématique de différence n'existe pas en SQL. On écrit `<>` ou `!=`.
    - `INSERT` sans `INTO`, `DELETE` sans `FROM` : ces petits mots font partie de la clause.
      On les oublie parce qu'en français ils ne portent pas le sens. Essaie
      `DELETE commentaire WHERE id_commentaire = 102;` dans la console : tu obtiens
      `near "commentaire": syntax error`.

!!! question "Exercice 2"
    Écris les requêtes, puis vérifie-les dans la console.

    1. Les titres des vidéos qui durent au moins 300 secondes.
    2. Le nom des chaînes qui ont strictement moins de 10000 abonnés.
    3. Les titres et les vues des vidéos qui ont plus de 10000 vues et durent moins de
       600 secondes.
    4. Le texte des commentaires qui ne portent pas sur la vidéo 10.

??? warning "Correction de l'exercice 2"
    ```sql
    SELECT titre FROM video WHERE duree_s >= 300;
    SELECT nom FROM chaine WHERE abonnes < 10000;
    SELECT titre, vues FROM video WHERE vues > 10000 AND duree_s < 600;
    SELECT texte FROM commentaire WHERE id_video <> 10;
    ```

    Elles rendent respectivement 3, 2, 3 et 1 ligne.

    Attention au 1 : « au moins 300 » s'écrit `>= 300`, pas `> 300`. La vidéo 11 dure
    exactement 320 secondes, elle est dans les deux cas, mais la différence entre les deux
    écritures est exactement le genre de détail qu'un sujet choisit.

## 3. Trier, compter, dédoublonner

Trois mots-clés de plus, qui s'apprennent en cinq minutes chacun et qui reviennent souvent.

### `ORDER BY` : trier le résultat

```sql
SELECT titre, vues FROM video ORDER BY vues DESC;
```

`ASC` pour croissant, qui est la valeur par défaut, `DESC` pour décroissant. Le tri se fait
**après** le reste, sur les lignes déjà choisies.

### `COUNT` : compter les lignes

```sql
SELECT COUNT(*) FROM video WHERE vues > 10000;
```

Le résultat est une table d'**une ligne et une colonne**. C'est un décompte, pas une liste.

### `DISTINCT` : retirer les doublons

```sql
SELECT DISTINCT id_video FROM commentaire;
```

La table `commentaire` porte trois lignes, mais seulement **deux** vidéos distinctes y sont
commentées, la 10 l'étant deux fois.

!!! question "Exercice 3"
    Écris ta réponse sur ton cahier avant de lancer quoi que ce soit.

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    SELECT id_video FROM commentaire;
    SELECT DISTINCT id_video FROM commentaire;
    SELECT COUNT(*) FROM commentaire;
    ```

    1. Combien de lignes rend chacune des trois ?
    2. Les deux dernières répondent-elles à la même question ? Si non, à laquelle chacune
       répond-elle ?

??? warning "Correction de l'exercice 3"
    1. **3 lignes**, puis **2 lignes**, puis **1 ligne**.
    2. Non. `SELECT DISTINCT id_video` répond à « quelles vidéos ont reçu au moins un
       commentaire », et `COUNT(*)` à « combien de commentaires y a-t-il en tout ». La
       première rend une liste, la seconde un nombre.

!!! question "Exercice 4"
    Dans la console.

    1. Les vidéos triées de la plus longue à la plus courte, avec leur durée.
    2. Le nombre de chaînes de la base.
    3. Les chaînes triées par nombre d'abonnés croissant.
    4. Le nombre de vidéos qui ont plus de 10000 vues.

??? warning "Correction de l'exercice 4"
    ```sql
    SELECT titre, duree_s FROM video ORDER BY duree_s DESC;
    SELECT COUNT(*) FROM chaine;
    SELECT nom, abonnes FROM chaine ORDER BY abonnes ASC;
    SELECT COUNT(*) FROM video WHERE vues > 10000;
    ```

    La 1 rend 4 lignes, la plus longue étant `Résoudre un labyrinthe` avec 900 secondes.
    La 2 rend 3. La 4 rend 3 également : les vidéos 10, 11 et 12.

!!! info "La suite"
    Pour l'instant, chaque requête n'interroge **qu'une seule table**. Le nom d'une chaîne et
    le titre de ses vidéos ne sont pas dans la même relation, donc tu ne sais pas encore les
    demander ensemble. C'est l'objet de la page suivante :
    [la jointure](jointure.md).
