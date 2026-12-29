# Alimenter la base

Jusqu'ici tu as travaillé dans la console du navigateur. Elle t'a rendu service, et elle t'a
caché trois choses.

- **Il n'y avait pas de serveur.** Le moteur tournait dans ton onglet, et nulle part ailleurs.
- **Rien n'était conservé.** La base renaissait identique à chaque rechargement de la page, et
  tout ce que tu avais écrit disparaissait avec l'ancienne.
- **Personne ne se connectait.** Pas de compte, pas de mot de passe, rien à nommer.

Un vrai système de gestion de bases de données est l'inverse sur ces trois points. Il tourne
en permanence sur une machine, il garde ce qu'on lui écrit, et il faut s'y connecter pour lui
parler. C'est ici que tu passes à un vrai, et c'est le dernier SQL que tu écriras dans ce
chapitre : tu vas installer **PostgreSQL**, créer ta base, et la remplir toi-même.

Trois ordres suffisent, et le bac en demande au moins un dans presque tous ses exercices.

| ordre | ce qu'il fait |
|---|---|
| `INSERT INTO` | ajoute une ligne |
| `UPDATE` | modifie des lignes qui existent déjà |
| `DELETE FROM` | supprime des lignes |

## 1. Installer PostgreSQL et créer ta base

Une seule commande installe le serveur et le démarre :

```bash
nsi install postgresql
```

Pour lui parler, tu lances `psql`, le client en ligne de commande. Il te demande un mot de
passe, une fois par connexion :

```bash
psql -h localhost -U postgres
```

Le mot de passe est `postgres`. L'invite change et devient `postgres=#` : tu es connecté.
`-U postgres` dit sous quel nom, et `postgres` est le compte administrateur, celui qui a tous
les droits. `-h localhost` dit sur quelle machine, ici la tienne.

Tu es entré dans une base nommée `postgres`, qui sert à l'administration du serveur et où tu
n'as rien à faire. Crée la tienne, puis entre dedans :

```sql
CREATE DATABASE videos;
\c videos
```

L'invite devient `videos=#`. Les lignes qui commencent par `\` ne sont pas du SQL : ce sont
des commandes de `psql` lui-même. `\c` change de base, `\q` quitte, `\dt` liste les tables,
`\d chaine` décrit une table.

Lance `\dt` tout de suite : le serveur répond `Did not find any relations.` Ta base existe et
elle est **vide**, car créer une base ne crée aucune table. C'est la différence entre l'armoire
et ce qu'on range dedans.

## 2. Où tu écris tes requêtes

Tu peux taper une requête directement après l'invite, et c'est pratique pour une ligne. Mais
une requête tapée ne se relit pas, ne se corrige pas et ne se rend pas.

Dans VS Code, crée un répertoire `sgbd` à la racine de ton dépôt. Tes requêtes y vivront dans
des fichiers `.sql`, que tu pourras relire, corriger et rendre. Pour exécuter un fichier :

```sql
\i sgbd/mon_fichier.sql
```

Le chemin part du répertoire où tu as lancé `psql`, donc de la racine de ton dépôt.

!!! fondamental "Ce que le fichier t'apporte, et que la console du navigateur ne pouvait pas"
    Quand une requête d'un fichier échoue, `psql` te dit **dans quel fichier et à quelle
    ligne** :

    ```
    psql:sgbd/essai.sql:2: ERROR:  duplicate key value violates unique constraint "chaine_pkey"
    DETAIL:  Key (id_chaine)=(2) already exists.
    ```

    Et il **continue** : les requêtes suivantes s'exécutent quand même. Une erreur n'arrête
    pas le fichier, elle te signale une ligne.

### Charger les trois tables

Crée le fichier `sgbd/videos.sql` et copie ce qui suit dedans, puis lance `\i sgbd/videos.sql`.

??? note "Le contenu de `sgbd/videos.sql`"
    ```sql
    CREATE TABLE chaine (
        id_chaine INTEGER PRIMARY KEY,
        nom       TEXT    NOT NULL,
        abonnes   INTEGER NOT NULL
    );

    CREATE TABLE video (
        id_video  INTEGER PRIMARY KEY,
        titre     TEXT    NOT NULL,
        duree_s   INTEGER NOT NULL,
        vues      INTEGER NOT NULL,
        id_chaine INTEGER NOT NULL,
        FOREIGN KEY (id_chaine) REFERENCES chaine(id_chaine)
    );

    CREATE TABLE commentaire (
        id_commentaire INTEGER PRIMARY KEY,
        texte          TEXT    NOT NULL,
        jour           TEXT    NOT NULL,
        id_video       INTEGER NOT NULL,
        FOREIGN KEY (id_video) REFERENCES video(id_video)
    );

    INSERT INTO chaine (id_chaine, nom, abonnes) VALUES
        (1, 'Bricologie',          14200),
        (2, 'Cuisine du dimanche',  8300),
        (3, 'Nuit du code',         2100),
        (4, 'Potager urbain',        600);

    INSERT INTO video (id_video, titre, duree_s, vues, id_chaine) VALUES
        (10, 'Réparer un robinet',     540, 91000, 1),
        (11, 'Poser une étagère',      320, 12400, 1),
        (12, 'Pâte à crêpes',          180, 55000, 2),
        (13, 'Résoudre un labyrinthe', 900,  3100, 3);

    INSERT INTO commentaire (id_commentaire, texte, jour, id_video) VALUES
        (100, 'Merci, ça a marché du premier coup', '2027-03-02', 10),
        (101, 'Quelle clé de 12 faut-il ?',         '2027-03-03', 10),
        (102, 'Beaucoup trop de sucre',             '2027-03-05', 12);
    ```

Le serveur répond `CREATE TABLE` trois fois, puis `INSERT 0 4`, `INSERT 0 4` et `INSERT 0 3`.
Dans `INSERT 0 3`, c'est le **second** nombre qui compte, le 3 : c'est le nombre de lignes
ajoutées. Le premier vaut toujours 0 et ne te servira jamais. Retiens surtout ceci :
PostgreSQL te dit **toujours** combien de lignes une requête a touchées, ce que la console du
navigateur ne faisait pas.

Lance maintenant `\d chaine`. Il affiche les colonnes, mais aussi deux lignes que tu reverras :

```
Indexes:
    "chaine_pkey" PRIMARY KEY, btree (id_chaine)
Referenced by:
    TABLE "video" CONSTRAINT "video_id_chaine_fkey" FOREIGN KEY (id_chaine) REFERENCES chaine(id_chaine)
```

`chaine_pkey` et `video_id_chaine_fkey` sont les **noms** que le serveur a donnés tout seul à
la clé primaire et à la clé étrangère. Retiens-les : ce sont ces noms-là qu'il te renverra
quand tu feras une faute.

!!! warning "Repartir d'une base intacte"
    Tu vas casser des choses, et c'est le but. Prépare donc un second fichier,
    `sgbd/neuf.sql`, qui tient en deux lignes :

    ```sql
    DROP TABLE IF EXISTS commentaire, video, chaine;
    \i sgbd/videos.sql
    ```

    Un `\i sgbd/neuf.sql` te rend alors une base intacte. Les trois tables sont nommées dans
    une **seule** instruction, et c'est ce qui permet de ne pas se soucier de leur ordre.
    Supprimées une par une, il faudrait commencer par `commentaire`, pour la raison qui fait
    tout l'objet de la section 7.

--8<-- "bdd-donnees.md"

## 3. Ajouter une ligne

```sql
INSERT INTO chaine (id_chaine, nom, abonnes)
VALUES (7, 'Atelier vidéo', 0);
```

On nomme la table, puis les colonnes entre parenthèses, puis les valeurs dans le **même
ordre**. Le texte entre apostrophes simples, les nombres sans.

!!! question "Exercice 1"
    Lance la requête ci-dessus, puis `SELECT * FROM chaine;` pour vérifier que la ligne est
    là. Combien la table compte-t-elle de lignes ?

    Ajoute ensuite une vidéo de ton choix publiée par cette nouvelle chaîne, avec le numéro
    20.

??? info "Ce que tu dois obtenir"
    La table `chaine` compte **5** lignes. Le serveur répond `INSERT 0 1` à chacun de tes
    deux ajouts.

??? warning "Correction de l'exercice 1"
    ```sql
    INSERT INTO video (id_video, titre, duree_s, vues, id_chaine)
    VALUES (20, 'Premier montage', 250, 0, 7);
    ```

    Le dernier nombre est **7** : il dit que la vidéo appartient à la chaîne 7.

Les sujets de bac écrivent aussi la forme courte, sans la liste des colonnes :

```sql
INSERT INTO chaine
VALUES (9, 'Atelier son', 0);
```

Elle marche, mais elle oblige à donner **toutes** les valeurs, dans l'ordre exact de la
table. Préfère la première forme, qui dit ce qu'elle fait.

## 4. Trois refus

La base ne se laisse pas écrire n'importe comment. Pour chacun des trois cas qui suivent,
**écris d'abord sur ton cahier** ce que tu crois qu'il va se passer, et pourquoi. Puis lance.

### Refus 1

!!! question "Exercice 2"
    Cette requête passe-t-elle ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    INSERT INTO chaine (id_chaine, nom, abonnes)
    VALUES (2, 'Autre chaine', 10);
    ```

??? warning "Correction de l'exercice 2"
    Elle échoue :

    ```
    ERROR:  duplicate key value violates unique constraint "chaine_pkey"
    DETAIL:  Key (id_chaine)=(2) already exists.
    ```

    La chaîne 2 existe déjà. Le numéro `id_chaine` sert à **désigner une chaîne et une
    seule**, donc deux lignes ne peuvent pas porter le 2.

    Lis le message en entier. Il nomme la contrainte violée, `chaine_pkey`, qui est le nom que
    PostgreSQL a donné tout seul à la clé primaire de `chaine`. Et il nomme la valeur fautive,
    `(id_chaine)=(2)`. Tu n'as pas à deviner quelle ligne pose problème, il te la donne.

### Refus 2, le plus instructif

Une nouvelle chaîne publie sa première vidéo. Quelqu'un écrit les deux requêtes dans cet
ordre.

!!! question "Exercice 3"
    Laquelle des deux échoue, et pourquoi ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    INSERT INTO video (id_video, titre, duree_s, vues, id_chaine)
    VALUES (14, 'Premier montage', 250, 0, 5);

    INSERT INTO chaine (id_chaine, nom, abonnes)
    VALUES (5, 'Studio du soir', 0);
    ```

    Puis recommence en les lançant **dans l'autre ordre**, avec les numéros 15 et 6. Que se
    passe-t-il ?

??? warning "Correction de l'exercice 3"
    Dans cet ordre, la **première** échoue :

    ```
    ERROR:  insert or update on table "video" violates foreign key constraint "video_id_chaine_fkey"
    DETAIL:  Key (id_chaine)=(5) is not present in table "chaine".
    ```

    La vidéo 14 dit appartenir à la chaîne 5, qui n'existe pas encore, et la seconde ligne du
    message le dit mot pour mot : la clé 5 n'est pas présente dans `chaine`. La seconde
    requête, elle, passe sans problème et le serveur répond `INSERT 0 1`.

    Dans l'autre ordre, **les deux passent**. Rien n'a changé que l'ordre, et c'est tout le
    propos : une base refuse de désigner ce qui n'existe pas.

### Refus 3

!!! question "Exercice 4"
    Que fait cette requête ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    DELETE FROM chaine
    WHERE id_chaine = 1;
    ```

??? warning "Correction de l'exercice 4"
    Elle échoue :

    ```
    ERROR:  update or delete on table "chaine" violates foreign key constraint "video_id_chaine_fkey" on table "video"
    DETAIL:  Key (id_chaine)=(1) is still referenced from table "video".
    ```

    La chaîne 1 a deux vidéos, les numéros 10 et 11. Les supprimer de `chaine` laisserait ces
    deux vidéos rattachées à une chaîne absente, donc la base refuse. Le message nomme les
    **deux** tables, celle qu'on touche et celle qui proteste, et le mot `referenced` dit dans
    quel sens va la dépendance.

    **Ce refus n'est pas un bogue.** C'est exactement ce qu'on lui a demandé de garantir. La
    réparation est au 7.

## 5. Modifier des lignes

```sql
UPDATE video
SET vues = 91500
WHERE id_video = 10;
```

Trois morceaux, et chacun compte.

- `UPDATE video` : la table touchée.
- `SET vues = 91500` : la colonne et sa nouvelle valeur.
- `WHERE id_video = 10` : **quelles lignes** sont touchées.

!!! warning "Le `WHERE` n'est pas facultatif"
    `UPDATE video SET vues = 0;` modifie **toutes** les lignes de la table, sans prévenir et
    sans possibilité de revenir en arrière. Le `WHERE` est ce qui choisit les lignes. Prends
    l'habitude de l'écrire avant même le `SET`.

On peut modifier plusieurs colonnes en une fois, séparées par des virgules :

```sql
UPDATE video
SET titre = 'Réparer un robinet qui fuit', duree_s = 560
WHERE id_video = 10;
```

!!! question "Exercice 5"
    Dans cet ordre.

    1. La chaîne `Nuit du code` vient de gagner 400 abonnés. Mets son nombre d'abonnés à jour
       sans écrire 2500 à la main : utilise `abonnes = abonnes + 400`.
    2. La vidéo 13 a été renommée en `Sortir du labyrinthe`. Applique le changement.
    3. Toutes les vidéos de moins de 200 secondes passent à 0 vue. Écris la requête, **prédis
       combien de lignes elle touche**, puis vérifie sur la réponse du serveur.

??? info "Ce que tu dois obtenir"
    Chacune des trois touche **une seule** ligne, donc le serveur répond trois fois
    `UPDATE 1`. `Nuit du code` passe à **2500** abonnés.

??? warning "Correction de l'exercice 5"
    ```sql
    UPDATE chaine
    SET abonnes = abonnes + 400
    WHERE nom = 'Nuit du code';

    UPDATE video
    SET titre = 'Sortir du labyrinthe'
    WHERE id_video = 13;

    UPDATE video
    SET vues = 0
    WHERE duree_s < 200;
    ```

    La troisième ne touche que la vidéo 12, la seule qui dure moins de 200 secondes.

    Sur la première : `abonnes = abonnes + 400` se lit « la nouvelle valeur est l'ancienne
    plus 400 ». C'est la même idée que `a = a + 1` en Python.

## 6. Supprimer des lignes

```sql
DELETE FROM commentaire
WHERE id_commentaire = 102;
```

Même remarque que pour `UPDATE`, en pire : `DELETE FROM commentaire;` vide la table entière.

!!! question "Exercice 6"
    Écris la requête qui supprime tous les commentaires de la vidéo 10. Combien de lignes
    sont supprimées ?

??? info "Ce que tu dois obtenir"
    **Deux** lignes, et le serveur répond `DELETE 2`.

??? warning "Correction de l'exercice 6"
    ```sql
    DELETE FROM commentaire
    WHERE id_video = 10;
    ```

    Ce sont les commentaires 100 et 101, les deux seuls que porte la vidéo 10.

## 7. Supprimer dans le bon ordre

Repars d'une base intacte (`\i sgbd/neuf.sql`), car l'exercice précédent a déjà vidé les
commentaires de la vidéo 10. Reprends ensuite le refus 3 : on veut vraiment supprimer la
chaîne 1, avec tout ce qui en dépend.

Puisqu'une ligne ne peut pas être supprimée tant que quelque chose la désigne, il faut
commencer par ce qui désigne et finir par ce qui est désigné.

```sql
DELETE FROM commentaire
WHERE id_video = 10;

DELETE FROM commentaire
WHERE id_video = 11;

DELETE FROM video
WHERE id_chaine = 1;

DELETE FROM chaine
WHERE id_chaine = 1;
```

Les commentaires des vidéos de la chaîne, puis les vidéos de la chaîne, puis la chaîne. Le
serveur répond :

```
DELETE 2
DELETE 0
DELETE 2
DELETE 1
```

Tu n'as pas à croire ces nombres sur parole, c'est le serveur qui les donne. Le `DELETE 0` est
le plus instructif : la vidéo 11 n'a aucun commentaire, donc la requête ne supprime rien, et
**ne supprimer rien n'est pas une erreur**.

!!! question "Exercice 7"
    Repars d'une base intacte, puis réponds sur ton cahier avant de lancer quoi que ce soit.
    Les décomptes ci-dessous n'ont de sens que sur une base neuve.

    1. On veut supprimer la chaîne 2. Écris la suite complète de requêtes, dans l'ordre.
    2. Combien de lignes chacune supprime-t-elle ?
    3. Que se passerait-il si on lançait ta dernière requête en premier ?

??? warning "Correction de l'exercice 7"
    ```sql
    DELETE FROM commentaire
    WHERE id_video = 12;

    DELETE FROM video
    WHERE id_chaine = 2;

    DELETE FROM chaine
    WHERE id_chaine = 2;
    ```

    1 ligne, puis 1 ligne, puis 1 ligne. La chaîne 2 n'a qu'une vidéo, la 12, qui porte un
    seul commentaire, le 102.

    Lancée en premier, la dernière échouerait, et le message nommerait la coupable :

    ```
    ERROR:  update or delete on table "chaine" violates foreign key constraint "video_id_chaine_fkey" on table "video"
    DETAIL:  Key (id_chaine)=(2) is still referenced from table "video".
    ```

!!! info "La suite"
    Tu sais maintenant lire, joindre et modifier. La page suivante met des **mots** sur tout
    ce que tu as manipulé, parce que le bac les emploie :
    [le modèle relationnel](modele.md).
