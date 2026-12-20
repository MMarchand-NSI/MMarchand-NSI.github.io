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

Une chaîne publie plusieurs vidéos, une vidéo reçoit plusieurs commentaires. Chaque lien
tient à **une colonne présente dans les deux tables** : `id_chaine` numérote les chaînes dans
`chaine`, et dit dans `video` à quelle chaîne la vidéo appartient. Même chose pour `id_video`
entre `video` et `commentaire`.

{{sqlide titre="Console SQL:" init="assets/videos.sql" espace="videos"}}

<div data-sql-flottant="true"></div>

## 1. Ce que tu ne sais pas encore faire

« Donne le nom des chaînes et le titre de leurs vidéos de plus de 50000 vues. »

!!! question "Exercice 1"
    Essaie d'y répondre avec ce que tu sais déjà, puis lance ta requête.

    **Pourquoi** n'y arrives-tu pas ? Regarde le schéma ci-dessus avant de répondre.

??? warning "Correction de l'exercice 1"
    Parce que tu ne sais interroger qu'**une table à la fois**, et que la réponse en demande
    deux : le nom est dans `chaine`, le titre est dans `video`. La clause `FROM` ne nomme
    qu'une table, donc la clause `SELECT` ne peut piocher que dans celle-là. Si tu as essayé
    `SELECT nom, titre FROM video;`, tu as obtenu `no such column: nom`.

    Le schéma dit aussi par où la réponse va passer : les deux tables partagent la colonne
    `id_chaine`.

--8<-- "bdd-donnees.md"

## 2. Les quatre étapes, et il faut les produire soi-même

Une requête sur deux tables se construit en quatre temps. **Remplis le tableau avant de
lancer quoi que ce soit** : c'est en comptant toi-même que le mécanisme s'installe.

!!! question "Exercice 2"
    Recopie ce tableau sur ton cahier et complète les deux dernières colonnes. Rappel :
    `chaine` a 3 lignes et 3 colonnes, `video` a 4 lignes et 5 colonnes.

    | étape | ce qu'on écrit | ce que cela fait | lignes | colonnes |
    |---|---|---|:-:|:-:|
    | 1 | `FROM chaine, video` | toutes les **paires** possibles, une ligne de `chaine` avec une ligne de `video` | ? | ? |
    | 2 | `JOIN video ON chaine.id_chaine = video.id_chaine` | garde les paires **qui se correspondent** | ? | ? |
    | 3 | `WHERE video.vues > 50000` | garde les **lignes** qui remplissent la condition | ? | ? |
    | 4 | `SELECT chaine.nom, video.titre` | garde les **colonnes** demandées | ? | ? |

    Vérifie ensuite avec les quatre requêtes suivantes, lancées dans l'ordre.

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    SELECT *
    FROM chaine, video;

    SELECT *
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine;

    SELECT *
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.vues > 50000;

    SELECT chaine.nom, video.titre
    FROM chaine
    JOIN video ON chaine.id_chaine = video.id_chaine
    WHERE video.vues > 50000;
    ```

??? warning "Correction de l'exercice 2"
    | étape | lignes | colonnes |
    |---|:-:|:-:|
    | 1 | **12** | 8 |
    | 2 | **4** | 8 |
    | 3 | **2** | 8 |
    | 4 | 2 | **2** |

    12, c'est 3 fois 4 : chaque chaîne est accolée à chaque vidéo, y compris à celles qui ne
    sont pas les siennes. 8 colonnes, c'est 3 plus 5.

    Résultat final :

    | nom | titre |
    |---|---|
    | Bricologie | Réparer un robinet |
    | Cuisine du dimanche | Pâte à crêpes |

**Trois choses à retenir de ce tableau, et elles valent pour toutes les jointures.**

1. **L'unité de travail est la ligne, pas la table.** Les étapes 1 et 2 manipulent des
   **paires de lignes**, l'étape 3 des **lignes**. La seule étape qui parle de colonnes est
   la dernière. Une jointure n'est pas un collage de deux tableaux côte à côte.
2. **Le `JOIN` filtre, il n'assemble pas.** Il part des 12 paires et en jette 8. C'est une
   sélection, pas une fusion.
3. **`ON` et `WHERE` ne travaillent pas au même moment.** `ON` dit quelles paires se
   correspondent, `WHERE` dit quelles lignes on garde ensuite.

## 3. L'écriture à retenir

```sql
SELECT chaine.nom, video.titre
FROM chaine
JOIN video ON chaine.id_chaine = video.id_chaine
WHERE video.vues > 50000;
```

C'est **la** forme à employer, et c'est celle que les sujets de bac impriment. Trois règles
d'écriture.

- Après `JOIN`, la seconde table, puis `ON` et l'égalité des deux colonnes qui se
  correspondent.
- Quand un nom de colonne existe dans les deux tables, il faut le préfixer par sa table,
  comme `chaine.id_chaine`.
- L'égalité du `ON` relie **la colonne partagée**, celle qui est dans les deux tables, jamais
  deux colonnes choisies au hasard.

!!! warning "La forme avec une virgule"
    `FROM chaine, video WHERE chaine.id_chaine = video.id_chaine` donne le même résultat.
    Elle sert ici à **montrer les 12 paires** de l'étape 1, et c'est tout. Dans les 72
    requêtes imprimées par les sujets de bac depuis 2024, elle n'apparaît **jamais**. Écris
    `JOIN ... ON`.

## 4. La méthode, en trois temps

Face à une question qui mélange deux tables.

1. **Repère les tables concernées.** « Le nom de la chaîne » et « le titre de la vidéo »
   donnent `chaine` et `video`.
2. **Trouve la colonne partagée**, celle qui est dans les deux. C'est ce qui s'écrit après
   `ON`.
3. **Écris les clauses dans l'ordre où elles agissent** : `FROM`, `JOIN ... ON`, `WHERE`,
   puis `SELECT` en dernier, même si tu l'écris en premier sur ta feuille.

## 5. Une requête acceptée n'est pas une requête juste

!!! question "Exercice 3"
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

??? warning "Correction de l'exercice 3"
    1. **Non.** Elle est acceptée sans le moindre message.
    2. **12 lignes**, c'est-à-dire toutes les paires de l'étape 1.
    3. **Non, et c'est tout le problème.** Chaque ligne a l'air correcte : un nom de chaîne,
       un titre de vidéo. Rien ne signale que `Nuit du code` est présentée comme l'autrice de
       `Pâte à crêpes`.

    Une jointure sans `ON` ne provoque **aucune erreur**. Elle rend un tableau plausible et
    faux, et aucun message ne te préviendra. Le seul moyen de la repérer est de **compter les
    lignes attendues avant de lancer la requête**.

## 6. Écrire des jointures

!!! question "Exercice 4"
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

??? warning "Correction de l'exercice 4"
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

## 7. Trois requêtes à juger

Voici trois requêtes censées répondre à la question : **« Donne le titre des vidéos de la
chaîne Bricologie. »**

!!! question "Exercice 5"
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

??? warning "Correction de l'exercice 5"
    - **A : refusée.** `no such column: chaine.nom`. La table `chaine` n'est pas dans le
      `FROM`, donc ses colonnes n'existent pas pour cette requête. Celle-là se repère **à la
      lecture seule**, sans la lancer.
    - **B : elle répond.** 2 lignes, `Réparer un robinet` et `Poser une étagère`.
    - **C : acceptée, et fausse.** 4 lignes : les 4 titres de la base, parce que la condition
      filtre les chaînes mais que rien ne relie les deux tables. Le résultat a l'air d'une
      réponse, il contient deux titres de trop.

    C est le cas qu'aucun message ne signale : requête acceptée, tableau plausible, mauvaise
    question. Le seul moyen de le repérer est d'avoir compté les lignes attendues avant de
    lancer.

## 8. Pour aller plus loin : trois tables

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
